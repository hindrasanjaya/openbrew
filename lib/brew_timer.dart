import 'dart:async';

import 'package:clock/clock.dart' as time;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'brew.dart';
import 'palette.dart';

class BrewFrame {
  BrewFrame(this.recipe, this.grams, int seconds)
    : elapsed = seconds.clamp(0, recipe.steps.last.$1);

  final Recipe recipe;
  final int grams, elapsed;
  late final int index = recipe.steps.lastIndexWhere((s) => s.$1 <= elapsed);
  int get total => recipe.steps.last.$1;
  bool get done => elapsed == total;
  int get remaining => done ? 0 : recipe.steps[index + 1].$1 - elapsed;
  int get target => recipe.targetAt(index, grams);
  int get add => target - recipe.targetAt(index - 1, grams);

  Valve? get valve {
    for (var i = index; i >= 0; i--) {
      final state = recipe.valveChanges[i];
      if (state != null) return state;
    }
    return null;
  }
}

class BrewTimer extends StatefulWidget {
  const BrewTimer({
    super.key,
    required this.recipe,
    required this.grams,
    required this.storage,
  });

  final Recipe recipe;
  final int grams;
  final SharedPreferences storage;

  @override
  State<BrewTimer> createState() => _BrewTimerState();
}

class _BrewTimerState extends State<BrewTimer> with WidgetsBindingObserver {
  static const device = MethodChannel('brewcadence/timer');
  final watch = time.clock.stopwatch();
  Timer? ticker;
  late BrewFrame frame = BrewFrame(widget.recipe, widget.grams, 0);
  late bool sound = widget.storage.getBool('timerSound') ?? true;
  late bool haptics = widget.storage.getBool('timerHaptics') ?? true;
  bool visible = true;
  bool ready = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  Future<void> _send(String method, [bool? value]) async {
    try {
      await device.invokeMethod<void>(method, value);
    } on MissingPluginException {
      // Widget tests and unsupported hosts still run the visual timer.
    } on PlatformException catch (error) {
      debugPrint('Timer device feature unavailable: ${error.code}');
    }
  }

  void _sync() {
    ticker?.cancel();
    final active = visible && watch.isRunning;
    unawaited(_send('awake', active));
    if (active) {
      ticker = Timer.periodic(
        const Duration(milliseconds: 100),
        (_) => _tick(),
      );
    }
  }

  void _tick({bool notify = true}) {
    final seconds = watch.elapsed.inSeconds;
    if (seconds == frame.elapsed) return;
    final next = BrewFrame(widget.recipe, widget.grams, seconds);
    if (notify && next.index != frame.index) {
      if (sound) unawaited(_send('cue'));
      if (haptics) unawaited(HapticFeedback.mediumImpact());
    }
    if (next.done) {
      watch.stop();
      _sync();
    }
    setState(() => frame = next);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    visible = state == AppLifecycleState.resumed;
    if (visible && watch.isRunning) _tick(notify: false);
    _sync();
  }

  void _reset() {
    watch
      ..stop()
      ..reset();
    _sync();
    setState(() {
      ready = true;
      frame = BrewFrame(widget.recipe, widget.grams, 0);
    });
  }

  void _toggle() {
    if (watch.isRunning) {
      _tick();
      if (frame.done) return;
      watch.stop();
    } else {
      ready = false;
      watch.start();
    }
    _sync();
    setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    ticker?.cancel();
    watch.stop();
    unawaited(_send('awake', false));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme;
    final recipe = widget.recipe;
    final valve = frame.valve;
    final running = watch.isRunning;
    return Scaffold(
      appBar: AppBar(
        title: Text(recipe.brewer, style: text.titleMedium),
        actions: [
          IconButton(
            tooltip: sound ? 'Mute sound' : 'Enable sound',
            icon: Icon(
              sound ? Icons.volume_up_outlined : Icons.volume_off_outlined,
            ),
            onPressed: () {
              setState(() => sound = !sound);
              unawaited(widget.storage.setBool('timerSound', sound));
            },
          ),
          IconButton(
            tooltip: haptics ? 'Disable vibration' : 'Enable vibration',
            icon: Icon(haptics ? Icons.vibration : Icons.mobile_off),
            onPressed: () {
              setState(() => haptics = !haptics);
              unawaited(widget.storage.setBool('timerHaptics', haptics));
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    children: [
                      Text(
                        recipe.name,
                        style: text.headlineMedium?.copyWith(fontSize: 24),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 26),
                      Center(
                        child: SizedBox.square(
                          dimension: 224,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              CircularProgressIndicator(
                                value: frame.elapsed / frame.total,
                                strokeWidth: 9,
                                color: colors.primary,
                                strokeCap: StrokeCap.round,
                                backgroundColor: colors.surfaceContainerHighest,
                              ),
                              Center(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Padding(
                                    padding: const EdgeInsets.all(22),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          frame.done
                                              ? 'Complete'
                                              : running
                                              ? 'Next step in'
                                              : ready
                                              ? 'Ready'
                                              : 'Paused',
                                        ),
                                        Text(
                                          ready
                                              ? '00:00'
                                              : clock(frame.remaining),
                                          style: text.displayMedium?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: -1.5,
                                          ),
                                        ),
                                        Text(
                                          '${clock(frame.elapsed)} / ${clock(frame.total)}',
                                          style: text.labelMedium,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 26),
                      BrewSurface(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 12,
                              runSpacing: 8,
                              children: [
                                Text(
                                  'Step ${frame.index + 1} of ${recipe.steps.length}',
                                  style: text.labelLarge?.copyWith(
                                    color: colors.primary,
                                  ),
                                ),
                                if (valve != null)
                                  DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: colors.primaryContainer,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 5,
                                      ),
                                      child: Text(
                                        valve == Valve.open
                                            ? 'Switch open'
                                            : 'Switch closed',
                                        style: text.labelMedium?.copyWith(
                                          color: colors.primary,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                recipe.instruction(frame.index, widget.grams),
                                style: text.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (frame.add > 0) ...[
                              const Divider(height: 26),
                              Text(
                                'Add ${frame.add} g  ·  Target ${frame.target} g',
                                style: text.titleMedium,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (!frame.done)
                        BrewSurface(
                          child: ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            title: Text(
                              'Next at ${clock(recipe.steps[frame.index + 1].$1)}',
                              style: text.labelMedium,
                            ),
                            subtitle: Text(
                              recipe.instruction(frame.index + 1, widget.grams),
                              style: text.titleMedium,
                            ),
                            leading: const Icon(Icons.arrow_forward_rounded),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      TextButton(
                        onPressed: ready ? null : _reset,
                        child: const Text('Reset'),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: frame.done
                              ? () => Navigator.pop(context)
                              : _toggle,
                          icon: Icon(
                            frame.done
                                ? Icons.check
                                : running
                                ? Icons.pause
                                : Icons.play_arrow,
                          ),
                          label: Text(
                            frame.done
                                ? 'Done'
                                : running
                                ? 'Pause'
                                : ready
                                ? 'Start timer'
                                : 'Resume',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'brew.dart';
import 'dial_control.dart';
import 'palette.dart';
import 'selection.dart';

class OpenBrew extends StatefulWidget {
  const OpenBrew(this.storage, {super.key});
  final SharedPreferences storage;

  @override
  State<OpenBrew> createState() => _OpenBrewState();
}

class _OpenBrewState extends State<OpenBrew> {
  static final light = brewTheme(Brightness.light);
  static final dark = brewTheme(Brightness.dark);
  late ThemeMode mode = ThemeMode.values.firstWhere(
    (value) => value.name == widget.storage.getString('appearance'),
    orElse: () => ThemeMode.system,
  );

  Future<void> changeMode(ThemeMode value) async {
    setState(() => mode = value);
    await widget.storage.setString('appearance', value.name);
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'OpenBrew',
    theme: light,
    darkTheme: dark,
    themeMode: mode,
    builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
      value: Theme.of(context).brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: child!,
    ),
    home: Home(widget.storage, mode, changeMode),
  );
}

class Home extends StatefulWidget {
  const Home(this.storage, this.mode, this.onModeChanged, {super.key});
  final SharedPreferences storage;
  final ThemeMode mode;
  final ValueChanged<ThemeMode> onModeChanged;
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  late final stars = (widget.storage.getStringList('stars') ?? []).toSet();
  int page = 0, clicks = 45;
  Grinder source = Grinder.q2, target = Grinder.xPro;
  late Grinder grinder = Grinder.values.firstWhere(
    (g) => stars.contains(g.name),
    orElse: () => Grinder.q2,
  );
  Recipe recipe = recipes.first;
  late int grams = recipe.dose;
  final watch = Stopwatch();
  Timer? ticker;
  int elapsed = 0;

  void reset() {
    ticker?.cancel();
    watch.stop();
    watch.reset();
    elapsed = 0;
  }

  void toggle() {
    setState(() {
      if (watch.isRunning) {
        watch.stop();
        ticker?.cancel();
      } else {
        watch.start();
        ticker = Timer.periodic(const Duration(milliseconds: 200), (_) {
          final next = watch.elapsed.inSeconds;
          if (elapsed == next) return;
          setState(() {
            elapsed = next.clamp(0, recipe.steps.last.$1);
            if (elapsed == recipe.steps.last.$1) {
              watch.stop();
              ticker?.cancel();
            }
          });
        });
      }
    });
  }

  @override
  void dispose() {
    ticker?.cancel();
    super.dispose();
  }

  Widget picker(String label, Grinder value, ValueChanged<Grinder> change) =>
      SelectionField<Grinder>(
        label: label,
        searchNoun: 'grinder',
        contextLabel: label == 'Grinder' ? 'Choose grinder' : '$label grinder',
        icon: Icons.settings_outlined,
        current: value,
        options: [
          for (final starred in [true, false])
            for (final g in Grinder.values)
              if (stars.contains(g.name) == starred) g,
        ],
        title: (g) => '${stars.contains(g.name) ? "★ " : ""}${g.label}',
        detail: (g) => g.specification,
        onChanged: (g) => setState(() => change(g)),
      );

  Widget adjust(
    String unit,
    int value,
    int min,
    int max,
    ValueChanged<int> change,
  ) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      IconButton.outlined(
        tooltip: 'Decrease $unit',
        onPressed: value > min ? () => setState(() => change(value - 1)) : null,
        icon: const Icon(Icons.remove),
      ),
      Flexible(
        child: Text(
          '$value $unit',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      IconButton.outlined(
        tooltip: 'Increase $unit',
        onPressed: value < max ? () => setState(() => change(value + 1)) : null,
        icon: const Icon(Icons.add),
      ),
    ],
  );

  Widget panel(String title, String detail) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.inverseSurface,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            letterSpacing: -0.7,
            fontSize: 27,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onInverseSurface,
          ),
        ),
        const SizedBox(height: 8),
        Text(detail, style: TextStyle(color: Theme.of(context).colorScheme.inversePrimary, fontSize: 16)),
      ],
    ),
  );

  List<Widget> converter() => [
    picker('From', source, (g) {
      source = g;
      clicks = clicks.clamp(2, source.inputLimit);
    }),
    if (source.dial case final dial?)
      DialControl(
        dial: dial,
        limit: source.inputLimit,
        clicks: clicks,
        onChanged: (v) => setState(() => clicks = v),
      )
    else
      adjust(
        '${source.unit}s',
        clicks,
        2,
        source.inputLimit,
        (v) => clicks = v,
      ),
    Slider(
      min: 2,
      divisions: source.inputLimit - 2,
      max: source.inputLimit.toDouble(),
      value: clicks.toDouble(),
      onChanged: (v) => setState(() => clicks = v.round()),
    ),
    picker('To', target, (g) => target = g),
    panel(
      target.setting(source.convert(clicks, target)),
      target.label,
    ),
    const Text(
      'Count from calibrated zero. Use whole divisions for Kinu. '
      'These estimates compare adjustment distance. Check the physical limits of your grinder.',
    ),
  ];

  static final byBrewer = <String, List<Recipe>>{
    for (final brewer in recipes.map((r) => r.brewer).toSet())
      brewer: recipes.where((r) => r.brewer == brewer).toList(),
  };

  void selectRecipe(Recipe selected) {
    setState(() {
      recipe = selected;
      grams = selected.dose;
    });
  }

  List<Widget> brew() {
    final active = recipe.steps.lastIndexWhere((s) => s.$1 <= elapsed);
    final done = active == recipe.steps.length - 1;
    final locked = watch.isRunning || watch.elapsedMicroseconds > 0;
    return [
      if (!locked) ...[
        SelectionField<String>(
          label: 'Brewer',
          icon: Icons.coffee_outlined,
          current: recipe.brewer,
          options: byBrewer.keys.toList(),
          title: (brewer) => brewer,
          detail: (brewer) => '${byBrewer[brewer]!.length} recipes',
          onChanged: (brewer) => selectRecipe(byBrewer[brewer]!.first),
        ),
        SelectionField<Recipe>(
          label: 'Recipe',
          contextLabel: '${recipe.brewer} recipes',
          icon: Icons.menu_book_outlined,
          current: recipe,
          options: byBrewer[recipe.brewer]!,
          title: (r) => r.name,
          detail: (r) =>
              '${r.dose} g   •   1:${r.ratioLabel}   •   ${clock(r.steps.last.$1)}',
          onChanged: selectRecipe,
        ),
        panel(
          '${recipe.water(grams)} g water',
          '1:${recipe.ratioLabel}   •   ${recipe.temperature}°C',
        ),
        adjust(
          'g coffee',
          grams,
          8,
          recipe.brewer == 'AeroPress' ? 16 : 20,
          (v) => grams = v,
        ),
        picker('Grinder', grinder, (g) => grinder = g),
        Text(
          '${grinder.setting(recipe.reference.convert(recipe.clicks, grinder))} from zero • starting estimate',
        ),
        if (recipe.source != null)
          ExpansionTile(
            key: ValueKey(recipe.name),
            title: const Text('Recipe notes & source'),
            children: [
              Text(recipe.notes!),
              SelectableText(recipe.source!),
            ],
          ),
      ] else
        panel(clock(elapsed), recipe.instruction(active, grams)),
      Row(
        children: [
          Expanded(
            child: FilledButton.icon(
              onPressed: done ? null : toggle,
              icon: Icon(watch.isRunning ? Icons.pause : Icons.play_arrow),
              label: Text(
                done
                    ? 'Finished'
                    : watch.isRunning
                    ? 'Pause'
                    : locked
                    ? 'Resume'
                    : 'Start brewing',
              ),
            ),
          ),
          if (locked)
            TextButton(
              onPressed: () => setState(reset),
              child: const Text('Reset'),
            ),
        ],
      ),
      for (final (i, step) in recipe.steps.indexed)
        Row(
          children: [
            SizedBox(width: 60, child: Text(clock(step.$1))),
            Expanded(
              child: Text(
                recipe.instruction(i, grams),
                style: TextStyle(
                  fontWeight: locked && active == i
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
    ];
  }

  List<Widget> equipment() => [
    const Text(
      'Star your grinders to highlight them in recipes and conversions.',
    ),
    for (final g in Grinder.values)
      ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(g.label),
        subtitle: Text(g.specification),
        leading: IconButton(
          tooltip: 'Source for ${g.label}',
          icon: const Icon(Icons.info_outline),
          onPressed: () => showDialog<void>(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(g.label),
              scrollable: true,
              content: SelectableText(
                '${g.attribution} • ${g.travel} μm per ${g.unit}\n\n'
                '${g.sourceUrl}'
                '${g.dial == null ? "" : "\n\nDial guide\n${Dial.chart}"}'
                '${g.extraSource == null ? "" : "\n\n${g.extraSource}"}',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            ),
          ),
        ),
        trailing: Icon(
          stars.contains(g.name) ? Icons.star : Icons.star_outline,
          color: Theme.of(context).colorScheme.primary,
        ),
        onTap: () async {
          setState(() {
            if (!stars.remove(g.name)) {
              stars.add(g.name);
              grinder = g;
            }
          });
          await widget.storage.setStringList('stars', stars.toList());
        },
      ),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            key: ValueKey(page),
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  Icon(Icons.coffee, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'OpenBrew',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  PopupMenuButton<ThemeMode>(
                    tooltip: 'Appearance',
                    icon: Icon(switch (widget.mode) {
                      ThemeMode.dark => Icons.dark_mode_outlined,
                      ThemeMode.light => Icons.light_mode_outlined,
                      ThemeMode.system => Icons.brightness_auto_outlined,
                    }),
                    onSelected: widget.onModeChanged,
                    itemBuilder: (_) => [
                      for (final mode in ThemeMode.values)
                        CheckedPopupMenuItem<ThemeMode>(
                          value: mode,
                          checked: mode == widget.mode,
                          child: Text(switch (mode) {
                            ThemeMode.system => 'Use device setting',
                            ThemeMode.light => 'Light',
                            ThemeMode.dark => 'Dark',
                          }),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                ['Brew a cup', 'Convert grind', 'My grinders'][page],
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              for (final item in [brew, converter, equipment][page]())
                Padding(padding: const EdgeInsets.only(top: 12), child: item),
            ],
          ),
        ),
      ),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: page,
      onDestinationSelected: (i) => setState(() => page = i),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.menu_book_outlined),
          label: 'Recipes',
        ),
        NavigationDestination(icon: Icon(Icons.swap_horiz), label: 'Convert'),
        NavigationDestination(
          icon: Icon(Icons.star_outline),
          label: 'Grinders',
        ),
      ],
    ),
  );
}

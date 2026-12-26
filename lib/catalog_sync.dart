import 'dart:async';

import 'package:clock/clock.dart' as time;
import 'package:flutter/widgets.dart';

import 'catalog.dart';

/// Keep a stable snapshot while the timer or a selection sheet covers Home.
class CatalogSync extends StatefulWidget {
  const CatalogSync({
    super.key,
    required this.initial,
    required this.refresh,
    required this.builder,
  });

  final Catalog initial;
  final Future<Catalog?> Function(Catalog)? refresh;
  final Widget Function(Catalog) builder;

  @override
  State<CatalogSync> createState() => _CatalogSyncState();
}

class _CatalogSyncState extends State<CatalogSync> with WidgetsBindingObserver {
  late Catalog latest = widget.initial;
  late Catalog shown = widget.initial;
  Timer? timer;
  DateTime? lastAttempt;
  bool fetching = false;
  bool current = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _schedule();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    current = ModalRoute.isCurrentOf(context) ?? true;
    if (current) shown = latest;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _schedule();

  void _schedule() {
    final state = WidgetsBinding.instance.lifecycleState;
    timer?.cancel();
    if (widget.refresh == null ||
        (state != null && state != AppLifecycleState.resumed)) {
      return;
    }
    final now = time.clock.now();
    final elapsed = lastAttempt == null ? null : now.difference(lastAttempt!);
    const interval = Duration(minutes: 5);
    // Brief interruptions such as a permission prompt shouldn't refetch.
    if (elapsed != null &&
        !elapsed.isNegative &&
        elapsed < const Duration(minutes: 1)) {
      timer = Timer(interval - elapsed, _schedule);
      return;
    }
    timer = Timer(interval, _schedule);
    unawaited(_refresh(now));
  }

  Future<void> _refresh(DateTime now) async {
    if (fetching) return;
    fetching = true;
    lastAttempt = now;
    try {
      final next = await widget.refresh!(latest);
      if (!mounted || next == null || next.revision <= latest.revision) return;
      latest = next;
      if (current) setState(() => shown = next);
    } finally {
      fetching = false;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(shown);
}

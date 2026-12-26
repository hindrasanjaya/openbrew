import 'dart:async';
import 'dart:convert';

import 'package:brewcadence/brew_timer.dart';
import 'package:brewcadence/catalog.dart';
import 'package:brewcadence/home.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fixture.dart';

Catalog updated() {
  final data = jsonDecode(bundled) as Map<String, dynamic>;
  data['revision']++;
  final rows = data['recipes'] as List;
  rows.first['name'] = 'Updated morning press';
  rows.add({...rows.first as Map, 'id': 'extra', 'name': 'Extra brew'});
  return Catalog.parse(jsonEncode(data));
}

Future<void> openApp(
  WidgetTester tester,
  Future<Catalog?> Function(Catalog) refresh,
) async {
  tester.view.physicalSize = const Size(430, 960);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    'stars': ['k6'],
  });
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(BrewCadence(catalog, prefs, refresh: refresh));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'a live revision preserves dose and favorite and adds recipes without restarting',
    (tester) async {
      final request = Completer<Catalog?>();
      await openApp(tester, (_) => request.future);
      await tester.tap(find.byTooltip('Increase g coffee'));
      await tester.pumpAndSettle();
      request.complete(updated());
      await tester.pumpAndSettle();
      expect(find.text('Updated morning press'), findsOneWidget);
      expect(find.text('15 g coffee'), findsOneWidget);
      expect(find.text('★ KINGrinder K6'), findsOneWidget);
      await tester.tap(find.text('Recipe'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'extra');
      await tester.pumpAndSettle();
      expect(find.text('Extra brew'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('a running timer keeps its recipe until returning to setup', (
    tester,
  ) async {
    final request = Completer<Catalog?>();
    await openApp(tester, (_) => request.future);
    await tester.tap(find.text('Start brewing'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start timer'));
    await tester.pump(const Duration(seconds: 2));
    request.complete(updated());
    await tester.pumpAndSettle();
    expect(
      tester.widget<BrewTimer>(find.byType(BrewTimer)).recipe,
      same(catalog.recipes.first),
    );
    expect(
      tester.widget<Home>(find.byType(Home, skipOffstage: false)).catalog,
      same(catalog),
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Updated morning press'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'open pickers keep their snapshot and apply the selection by ID',
    (tester) async {
      final request = Completer<Catalog?>();
      await openApp(tester, (_) => request.future);
      await tester.tap(find.text('Recipe'));
      await tester.pumpAndSettle();
      request.complete(updated());
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'extra');
      await tester.pumpAndSettle();
      expect(find.text('Extra brew'), findsNothing);
      await tester.enterText(find.byType(TextField), 'long');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Long steep'));
      await tester.pumpAndSettle();
      expect(find.text('Long steep'), findsOneWidget);
      expect(
        tester.widget<Home>(find.byType(Home)).catalog.revision,
        catalog.revision + 1,
      );
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('particle mode stays on the selected pair during refresh', (
    tester,
  ) async {
    final request = Completer<Catalog?>();
    await openApp(tester, (_) => request.future);
    for (final label in ['Convert', 'Particle size', 'Try C40 → K-Ultra']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    expect(find.text('≈ Dial 9.1'), findsOneWidget);
    request.complete(updated());
    await tester.pumpAndSettle();
    expect(find.text('≈ Dial 9.1'), findsOneWidget);
    expect(find.textContaining('No particle data'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'foreground polling, resume cooldown and single in-flight request',
    (tester) async {
      var calls = 0;
      final first = Completer<Catalog?>();
      await openApp(tester, (_) async {
        calls++;
        if (calls == 1) return first.future;
        return null;
      });
      expect(calls, 1);
      await tester.pump(const Duration(minutes: 5));
      expect(calls, 1);
      first.complete(null);
      await tester.pump();
      await tester.pump(const Duration(minutes: 5));
      expect(calls, 2);
      final change = tester.binding.handleAppLifecycleStateChanged;
      change(AppLifecycleState.inactive);
      change(AppLifecycleState.resumed);
      expect(calls, 2);
      change(AppLifecycleState.paused);
      await tester.pump(const Duration(minutes: 10));
      expect(calls, 2);
      change(AppLifecycleState.resumed);
      await tester.pump();
      expect(calls, 3);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(minutes: 10));
      expect(calls, 3);
    },
  );
}

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brewcadence/brew.dart';
import 'package:brewcadence/home.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('matches mechanical travel and rounds to whole clicks', () {
    expect(Grinder.q2.convert(45, Grinder.xPro), 90);
    expect(Grinder.q2.convert(22, Grinder.jMax), 63); // Exactly 62.5.
    expect(Grinder.c40.convert(26, Grinder.redClix), 52);
    expect(Grinder.c40.convert(26, Grinder.kUltra), 75);
    expect(Grinder.c40.convert(21, Grinder.kUltra), 61);
    expect(Grinder.c40.convert(26, Grinder.k6), 94);
    expect(Grinder.jxPro.convert(91, Grinder.jx), 46);
  });

  test('all supported settings land within half a target step, ties up', () {
    for (final source in Grinder.values) {
      for (final target in Grinder.values) {
        for (var clicks = 2; clicks <= source.inputLimit; clicks++) {
          final result = source.convert(clicks, target);
          final error = result * target.travel - clicks * source.travel;
          if (error <= -target.travel / 2 + 1e-8 ||
              error > target.travel / 2 + 1e-8) {
            fail('$source $clicks → $target $result (error $error μm)');
          }
        }
      }
    }
  });

  test('every grinder has a source and a usable conversion range', () {
    expect(Grinder.values.map((g) => g.label).toSet(), hasLength(31));
    for (final g in Grinder.values) {
      expect(Uri.parse(g.sourceUrl).scheme, 'https');
      expect(g.inputLimit, greaterThan(2));
      expect(g.convert(45, g), 45);
      expect(Grinder.q2.convert(54, g), lessThanOrEqualTo(g.inputLimit));
    }
    expect(Grinder.q2.convert(48, Grinder.k6), 75);
    expect(Grinder.k6.convert(75, Grinder.jUltra), 150);
    expect(Grinder.p2.convert(30, Grinder.q2), 40);
  });

  test('dial variants, stepless divisions and sub-click estimates', () {
    expect(Grinder.c40.convert(24, Grinder.redClix), 48);
    expect(Grinder.c3.convert(12, Grinder.c3Esp), 43);
    expect(Grinder.c5Pro.convert(10, Grinder.c5EspPro), 21);
    expect(Grinder.traveler.setting(50), '≈ 50 divisions');
    expect(Grinder.rebel.convert(45, Grinder.s5Pro), 30);
    final tiny = Grinder.jUltra.convert(2, Grinder.c3);
    expect(Grinder.c3.setting(tiny), 'Less than 1 click');
  });

  test('all recipes have timed steps and complete scaled pours', () {
    expect(recipes, hasLength(27));
    for (final recipe in recipes) {
      expect(recipe.steps.first.$1, 0);
      var previous = -1;
      var poured = 0.0;
      for (final (time, _, fraction) in recipe.steps) {
        expect(time, greaterThan(previous));
        previous = time;
        if (fraction == 0) continue;
        expect(fraction, greaterThan(poured));
        poured = fraction;
      }
      expect(poured, 1);
      final lastPour = recipe.steps.lastIndexWhere((s) => s.$3 == 1);
      for (final dose in [8, recipe.dose, 16]) {
        expect(
          recipe.instruction(lastPour, dose),
          endsWith('${recipe.water(dose)} g'),
        );
      }
    }
  });

  test('Switch sources, reference grinders and fractional pours', () {
    final sourced = recipes.where((r) => r.source != null);
    expect(sourced, hasLength(10));
    for (final r in sourced) {
      expect(Uri.parse(r.source!).scheme, 'https');
      expect(r.notes, isNotEmpty);
    }
    final sherry = recipes.firstWhere((r) => r.name.startsWith('Sherry'));
    expect(sherry.reference, Grinder.kUltra);
    expect(sherry.instruction(1, 16), endsWith('150 g'));
    expect(sherry.instruction(2, 20), endsWith('300 g'));
    final ryan = recipes.firstWhere((r) => r.name.startsWith('Ryan'));
    expect(ryan.water(15), 220);
    expect(ryan.instruction(2, 15), contains('92°C'));
    expect(ryan.steps[3].$1, 110);
    final cabra = recipes.firstWhere((r) => r.name.startsWith('La Cabra'));
    expect(cabra.water(15), 250);
    expect(cabra.water(18), 300);
  });

  test('Switch scales cumulative pours', () {
    expect(recipes[1].instruction(0, 20), endsWith('160 g'));
    expect(recipes[1].instruction(1, 20), endsWith('320 g'));
  });

  testWidgets('brewer selection, dose, pause and reset', (tester) async {
    tester.view.physicalSize = const Size(430, 960);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(BrewCadence(await SharedPreferences.getInstance()));
    Future<void> tap(String text) async {
      await tester.ensureVisible(find.text(text));
      await tester.pumpAndSettle();
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    await tap('Brewer');
    await tap('Hario Switch');
    await tester.tap(find.byTooltip('Increase g coffee'));
    await tester.pumpAndSettle();
    expect(find.text('256 g'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -650));
    await tester.pumpAndSettle();
    await tap('Recipe notes & source');
    expect(find.text('Watch video'), findsOneWidget);
    const launcher = MethodChannel('plugins.flutter.io/url_launcher');
    final messenger = tester.binding.defaultBinaryMessenger;
    String? opened;
    messenger.setMockMethodCallHandler(launcher, (call) async {
      opened = call.arguments['url'] as String;
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(launcher, null));
    await tap('Open source · coffeechronicler.com');
    expect(opened, 'https://coffeechronicler.com/hario-switch/');
    await tap('Start brewing');
    await tap('Start timer');
    await tap('Pause');
    expect(find.text('Resume'), findsOneWidget);
    await tap('Reset');
    expect(find.text('Start timer'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Start brewing'), findsOneWidget);
  });

  testWidgets('multiple stars persist and individual stars can be removed', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 960);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(BrewCadence(prefs));
    for (final label in ['Grinders', '1Zpresso Q2', '1Zpresso JX']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    expect(prefs.getStringList('stars'), ['q2', 'jx']);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(BrewCadence(prefs));
    await tester.tap(find.text('Grinders'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.star), findsNWidgets(2));
    await tester.tap(find.text('1Zpresso Q2'));
    await tester.pumpAndSettle();
    expect(prefs.getStringList('stars'), ['jx']);
  });
}

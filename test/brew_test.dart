import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brewcadence/home.dart';
import 'package:brewcadence/source_links.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fixture.dart';

void main() {
  test('matches mechanical travel and rounds to whole clicks', () {
    expect(model('q2').convert(45, model('xPro')), 90);
    expect(model('q2').convert(22, model('jMax')), 63); // Exactly 62.5.
    expect(model('c40').convert(26, model('redClix')), 52);
    expect(model('c40').convert(26, model('kUltra')), 75);
    expect(model('c40').convert(21, model('kUltra')), 61);
    expect(model('c40').convert(26, model('k6')), 94);
    expect(model('jxPro').convert(91, model('jx')), 46);
  });

  test('all supported settings land within half a target step, ties up', () {
    for (final source in catalog.grinders.values) {
      for (final target in catalog.grinders.values) {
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
    expect(
      catalog.grinders.values.map((g) => g.label).toSet(),
      hasLength(greaterThanOrEqualTo(31)),
    );
    for (final g in catalog.grinders.values) {
      expect(Uri.parse(g.sourceUrl).scheme, 'https');
      expect(g.inputLimit, greaterThan(2));
      expect(g.convert(45, g), 45);
      expect(model('q2').convert(54, g), lessThanOrEqualTo(g.inputLimit));
    }
    expect(model('q2').convert(48, model('k6')), 75);
    expect(model('k6').convert(75, model('jUltra')), 150);
    expect(model('p2').convert(30, model('q2')), 40);
  });

  test('dial variants, stepless divisions and sub-click estimates', () {
    expect(model('c40').convert(24, model('redClix')), 48);
    expect(model('c3').convert(12, model('c3Esp')), 43);
    expect(model('c5Pro').convert(10, model('c5EspPro')), 21);
    expect(model('traveler').setting(50), '≈ 50 divisions');
    expect(model('rebel').convert(45, model('s5Pro')), 30);
    final tiny = model('jUltra').convert(2, model('c3'));
    expect(model('c3').setting(tiny), 'Less than 1 click');
  });

  test('all recipes have timed steps and complete scaled pours', () {
    expect(recipes, hasLength(greaterThanOrEqualTo(52)));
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

  test('every brewer has credited recipes with source notes', () {
    for (final group in catalog.byBrewer.entries) {
      final methods = group.value.where((r) => r.source != null);
      expect(methods.length, greaterThanOrEqualTo(5), reason: group.key);
      for (final r in methods) {
        expect(r.author, isNotEmpty);
        expect(Uri.parse(r.source!).scheme, 'https');
        expect(r.notes, isNotEmpty);
        if (r.videoId != null) expect(r.videoAuthor, isNotEmpty);
      }
    }
  });

  test('Switch reference grinders and fractional pours', () {
    final sherry = recipes.firstWhere((r) => r.name.startsWith('Sherry'));
    expect(sherry.reference, model('kUltra'));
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
    await tester.pumpWidget(
      BrewCadence(catalog, await SharedPreferences.getInstance()),
    );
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
    expect(find.text('Watch video'), findsNothing);
    expect(find.byType(ExpansionTile), findsNothing);
    expect(
      find.text('Asser Christensen · The Coffee Chronicler'),
      findsOneWidget,
    );
    expect(find.text('Video by The Coffee Chronicler'), findsOneWidget);
    expect(
      tester.widget<RecipeVideo>(find.byType(RecipeVideo)).id,
      '68ZOXrXbVHc',
    );
    const launcher = MethodChannel('plugins.flutter.io/url_launcher');
    final messenger = tester.binding.defaultBinaryMessenger;
    String? opened;
    messenger.setMockMethodCallHandler(launcher, (call) async {
      opened = call.arguments['url'] as String;
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(launcher, null));
    await tap('Open on YouTube');
    expect(opened, 'https://www.youtube.com/watch?v=68ZOXrXbVHc');
    await tap('Original recipe · coffeechronicler.com');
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
    await tester.pumpWidget(BrewCadence(catalog, prefs));
    for (final label in ['Grinders', '1Zpresso Q2', '1Zpresso JX']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    expect(prefs.getStringList('stars'), ['q2', 'jx']);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(BrewCadence(catalog, prefs));
    await tester.tap(find.text('Grinders'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.star), findsNWidgets(2));
    await tester.tap(find.text('1Zpresso Q2'));
    await tester.pumpAndSettle();
    expect(prefs.getStringList('stars'), ['jx']);
  });
}

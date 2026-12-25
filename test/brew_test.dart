import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openbrew/brew.dart';
import 'package:openbrew/home.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('matches mechanical travel and rounds to whole clicks', () {
    expect(Grinder.q2.convert(45, Grinder.xPro), 90);
    expect(Grinder.jxPro.convert(91, Grinder.jx), 46);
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
    await tester.pumpWidget(OpenBrew(await SharedPreferences.getInstance()));
    Future<void> tap(String text) async {
      await tester.ensureVisible(find.text(text));
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    await tap('Hario Switch');
    await tester.tap(find.byTooltip('Increase g coffee'));
    await tester.pumpAndSettle();
    expect(find.textContaining('256 g water'), findsOneWidget);
    await tap('Start brewing');
    await tap('Pause');
    expect(find.text('Resume'), findsOneWidget);
    await tap('Reset');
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
    await tester.pumpWidget(OpenBrew(prefs));
    for (final label in ['Grinders', '1Zpresso Q2', '1Zpresso JX']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    expect(prefs.getStringList('stars'), ['q2', 'jx']);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(OpenBrew(prefs));
    await tester.tap(find.text('Grinders'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.star), findsNWidgets(2));
    await tester.tap(find.text('1Zpresso Q2'));
    await tester.pumpAndSettle();
    expect(prefs.getStringList('stars'), ['jx']);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:openbrew/home.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('small screens keep the brew action visible when scrolling', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(OpenBrew(await SharedPreferences.getInstance()));
    final start = find.text('Start brewing');
    expect(start.hitTestable(), findsOneWidget);
    final before = tester.getCenter(start);
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(tester.getCenter(start), before);
    expect(find.text('Brew steps'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('search filters saved equipment without losing stars', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await SharedPreferences.getInstance();
    await tester.pumpWidget(OpenBrew(storage));
    await tester.tap(find.text('Grinders'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'K-ULTRA');
    await tester.pumpAndSettle();
    expect(find.text('1Zpresso Q2'), findsNothing);
    await tester.tap(find.text('1Zpresso K-Ultra'));
    await tester.pumpAndSettle();
    expect(storage.getStringList('stars'), ['kUltra']);
    await tester.enterText(find.byType(TextField), 'no match');
    await tester.pumpAndSettle();
    expect(find.textContaining('No grinders found'), findsOneWidget);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:brewcadence/home.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fixture.dart';

void main() {
  test('1Zpresso chart examples and model-specific rollovers', () {
    expect(model('kUltra').dial!.describe(65), 'Dial 6.5');
    expect(model('kUltra').dial!.describe(123), '1 turn · Dial 2.3');
    expect(model('zp6').dial!.parts(90), (1, 0, 0));
    expect(model('q2').dial!.parts(42), (1, 4, 0));
    expect(model('jxPro').dial!.parts(112), (2, 8, 0));
    expect(model('xUltra').dial!.parts(100), (1, 4, 0));
    expect(model('jMax').dial!.parts(135), (1, 4, 5));
    expect(model('jUltra').dial!.parts(150), (1, 5, 0));
    expect(model('k6').setting(65), '≈ 65 clicks');
    for (final g in catalog.grinders.values) {
      final dial = g.dial;
      if (dial == null) continue;
      for (var n = 0; n <= g.inputLimit; n++) {
        final (turn, number, extra) = dial.parts(n);
        expect(dial.steps(turn, number, extra), n);
      }
    }
  });

  testWidgets('number controls and click totals stay in sync', (tester) async {
    tester.view.physicalSize = const Size(375, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(BrewCadence(catalog, await SharedPreferences.getInstance()));
    await tester.tap(find.text('Convert'));
    await tester.pumpAndSettle();
    expect(find.textContaining('45 total clicks'), findsOneWidget);
    await tester.tap(find.byTooltip('Increase Number'));
    await tester.pumpAndSettle();
    expect(find.textContaining('48 total clicks'), findsOneWidget);
    await tester.tap(find.byTooltip('Decrease Turns'));
    await tester.pumpAndSettle();
    expect(find.textContaining('18 total clicks'), findsOneWidget);
    expect(find.textContaining('Dial 3.6'), findsOneWidget);
    expect(find.byType(Slider), findsOneWidget);
  });
}

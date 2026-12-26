import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:brewcadence/home.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fixture.dart';

void main() {
  testWidgets('appearance follows the device and saves manual choices', (
    tester,
  ) async {
    final device = tester.platformDispatcher;
    addTearDown(device.clearPlatformBrightnessTestValue);
    device.platformBrightnessTestValue = Brightness.dark;
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(BrewCadence(catalog, prefs));

    Brightness brightness() =>
        Theme.of(tester.element(find.byType(Scaffold))).brightness;

    Future<void> choose(String label) async {
      await tester.tap(find.byTooltip('Appearance'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(CheckedPopupMenuItem<ThemeMode>, label),
      );
      await tester.pumpAndSettle();
    }

    expect(brightness(), Brightness.dark);
    device.platformBrightnessTestValue = Brightness.light;
    await tester.pumpAndSettle();
    expect(brightness(), Brightness.light);
    await tester.tap(find.text('Convert'));
    await tester.pumpAndSettle();
    await choose('Dark');
    expect(find.text('Convert grind'), findsOneWidget);
    expect(brightness(), Brightness.dark);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(BrewCadence(catalog, prefs));
    expect(brightness(), Brightness.dark);
    await tester.tap(find.text('Grinders'));
    await tester.pumpAndSettle();
    await choose('Light');
    expect(brightness(), Brightness.light);
    device.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(brightness(), Brightness.light);
    await choose('Use device setting');
    expect(brightness(), Brightness.dark);
  });
}

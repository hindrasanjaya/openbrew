import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:brewcadence/home.dart';
import 'package:brewcadence/selection.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fixture.dart';

void main() {
  testWidgets('search a 20-brewer list and select the last result', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    String? picked;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SelectionField<String>(
          label: 'Brewer',
          icon: Icons.coffee,
          current: 'Brewer 1',
          options: List.generate(20, (i) => 'Brewer ${i + 1}'),
          title: (name) => name,
          detail: (_) => '3 recipes',
          onChanged: (name) => picked = name,
        ),
      ),
    ));
    await tester.tap(find.text('Brewer'));
    await tester.pumpAndSettle();
    expect(find.text('Search 20 brewers'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'unknown');
    await tester.pumpAndSettle();
    expect(find.textContaining('No matches'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'BREWER 20');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Brewer 20'));
    await tester.pumpAndSettle();
    expect(picked, 'Brewer 20');
  });

  testWidgets('filter Switch recipes by creator and update the dose', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'appearance': 'dark'});
    await tester.pumpWidget(BrewCadence(catalog, await SharedPreferences.getInstance()));
    for (final text in ['Brewer', 'Hario Switch', 'Recipe']) {
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }
    await tester.enterText(find.byType(TextField), 'sherry');
    await tester.pumpAndSettle();
    expect(find.textContaining('16 g   •   1:15'), findsOneWidget);
    await tester.tap(find.textContaining('Sherry Hsu'));
    await tester.pumpAndSettle();
    expect(find.text('16 g coffee'), findsOneWidget);
    expect(find.text('240 g'), findsOneWidget);
  });
}

import 'package:flutter/services.dart';
import 'package:brewcadence/brew.dart';
import 'package:brewcadence/home.dart';
import 'package:brewcadence/particle_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final ultra = particleProfiles[Grinder.kUltra]!;
  final c40 = particleProfiles[Grinder.c40]!;
  final red = particleProfiles[Grinder.redClix]!;
  final k6 = particleProfiles[Grinder.k6]!;

  test('scan averages, interpolation and inverse settings', () {
    expect(ultra.microns(60), 679.5);
    expect(ultra.microns(65), closeTo(749.96, .001));
    expect(k6.setting(ultra.microns(65)!), 70);
    expect(k6.microns(95), 939.08);
    expect(ultra.setting(k6.microns(20)!), isNull);
    expect(k6.setting(ultra.microns(130)!), isNull);
    expect(k6.setting(c40.microns(26)!), isNull);
    expect(ultra.setting(c40.microns(21)!), 75);
    expect(particleProfiles[Grinder.q2], isNull);
  });

  test('C40 and Red Clix use the sieve matches in both directions', () {
    expect(ultra.setting(c40.microns(26)!), 91);
    expect(c40.setting(ultra.microns(77)!), 22);
    expect(red.setting(ultra.microns(91)!), 52);
    expect(red.microns(41), ultra.microns(74));
    for (var i = red.min; i <= red.max; i++) {
      expect(c40.setting(red.microns(i)!), (i / 2).round());
    }
    expect(c40.microns(20), isNull);
    expect(c40.setting(ultra.microns(73)!), isNull);
    expect(c40.setting(ultra.microns(92)!), isNull);
    expect(Grinder.c40.convert(26, Grinder.kUltra), 75);
  });

  test('all profiles round trip without extrapolation or reversals', () {
    for (final entry in particleProfiles.entries) {
      final p = entry.value;
      expect(p.max, lessThanOrEqualTo(entry.key.inputLimit));
      expect(Uri.parse(p.url).scheme, 'https');
      expect(p.microns(p.min - 1), isNull);
      expect(p.microns(p.max + 1), isNull);
      var previous = 0.0;
      for (var i = p.min; i <= p.max; i++) {
        final size = p.microns(i)!;
        expect(size, greaterThan(previous));
        expect(p.setting(size), i);
        previous = size;
      }
    }
  });

  testWidgets('switch modes, see citations and keep the same grinder pair', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(BrewCadence(await SharedPreferences.getInstance()));
    Future<void> tap(String label) async {
      await tester.ensureVisible(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    await tap('Convert');
    await tap('Particle size');
    expect(find.textContaining('No particle data for'), findsOneWidget);
    await tap('Try C40 → K-Ultra');
    await tester.drag(find.byType(ListView), const Offset(0, -640));
    await tester.pumpAndSettle();
    expect(find.text('≈ Dial 9.1'), findsOneWidget);
    await tap('Data & sources');
    expect(find.textContaining('howitfared.com'), findsOneWidget);
    expect(find.textContaining('9barbenchmark.com'), findsOneWidget);
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    final messenger = tester.binding.defaultBinaryMessenger;
    String? opened;
    messenger.setMockMethodCallHandler(channel, (call) async {
      opened = call.arguments['url'] as String;
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await tap('C40 sieve test · howitfared.com');
    expect(opened, c40.url);
    await tester.drag(find.byType(ListView), const Offset(0, 1200));
    await tester.pumpAndSettle();
    await tap('Mechanical');
    expect(find.text('≈ Dial 7.5'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

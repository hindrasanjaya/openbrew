import 'dart:convert';
import 'dart:io';

import 'package:brewcadence/catalog.dart';
import 'package:brewcadence/catalog_store.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixture.dart';

String changed(void Function(Map<String, dynamic>) edit) {
  final data = jsonDecode(bundled) as Map<String, dynamic>;
  data['revision']++;
  edit(data);
  return jsonEncode(data);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('shipped catalog is the reviewed file', () async {
    expect(await rootBundle.loadString('data/catalog.json'), bundled);
  });

  test('new grinder, profile, brewer and recipe require only JSON', () {
    final next = Catalog.parse(
      changed((data) {
        data['grinders'].add({
          ...data['grinders'][0] as Map,
          'id': 'newModel',
          'label': 'New model',
          'limit': 150,
        });
        data['profiles'].add({
          ...data['profiles'][0] as Map,
          'grinder': 'newModel',
        });
        data['recipes'].add({
          ...data['recipes'][0] as Map,
          'id': 'new-recipe',
          'brewer': 'New brewer',
          'grinder': 'newModel',
        });
      }),
    );
    final recipe = next.byBrewer['New brewer']!.single;
    expect(recipe.reference, next.grinders['newModel']);
    expect(next.profiles[recipe.reference], isNotNull);
    expect(next.grinders['q2']!.name, model('q2').name);
  });

  test(
    'reject unsafe sources, duplicate IDs, invalid curves and broken recipes',
    () {
      for (final edit in <void Function(Map<String, dynamic>)>[
        (d) => d['schema'] = 2,
        (d) => d['recipes'][1]['author'] = '',
        (d) => d['recipes'][1].remove('videoAuthor'),
        (d) => d['grinders'][0]['source'] = 'file:///private',
        (d) => d['grinders'][1]['id'] = d['grinders'][0]['id'],
        (d) => d['grinders'][1]['travel'] = 0,
        (d) => d['recipes'][0]['grinder'] = 'missing',
        (d) => d['recipes'][0]['steps'][1]['seconds'] = 0,
        (d) => d['recipes'][0]['steps'][0]['water'] = 0.5,
        (d) => d['recipes'][1]['videoId'] = '" onload="',
        (d) => d['profiles'][0]['samples'][1][1] = 0,
      ]) {
        expect(() => Catalog.parse(changed(edit)), throwsFormatException);
      }
    },
  );

  test(
    'cache survives bad updates, offline starts and older revisions',
    () async {
      final dir = await Directory.systemTemp.createTemp('brewcadence-test');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/catalog.json');
      var response = changed((data) => data['recipes'][0]['name'] = 'Updated');
      final store = CatalogStore(file, fetch: () async => response);
      expect(await store.load(catalog), same(catalog));
      expect((await store.refresh(catalog))?.revision, catalog.revision + 1);
      expect(catalog.recipes.first.name, isNot('Updated'));
      final active = await store.load(catalog);
      expect(active.recipes.first.name, 'Updated');
      response = bundled;
      expect(await store.refresh(active), isNull);
      response = '{';
      expect(await store.refresh(active), isNull);
      final offline = CatalogStore(
        file,
        fetch: () async => throw const SocketException('Offline'),
      );
      expect(await offline.refresh(active), isNull);
      expect((await offline.load(catalog)).revision, active.revision);
      final newerBundle = Catalog.parse(changed((d) => d['revision']++));
      expect(await store.load(newerBundle), same(newerBundle));
      await file.writeAsString('broken');
      expect(await store.load(catalog), same(catalog));
    },
  );
}

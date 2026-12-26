import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'catalog.dart';
import 'catalog_store.dart';
import 'home.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await SharedPreferences.getInstance();
  final bundled = Catalog.parse(
    await rootBundle.loadString('data/catalog.json'),
  );
  CatalogStore? store;
  try {
    final dir = await getApplicationSupportDirectory();
    store = CatalogStore(File('${dir.path}/catalog-v1.json'));
  } catch (_) {
    // Storage may be unavailable. Start with bundled data.
  }
  final active = await store?.load(bundled) ?? bundled;
  runApp(BrewCadence(active, storage, refresh: store?.refresh));
}

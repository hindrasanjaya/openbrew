import 'dart:async';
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
  runApp(BrewCadence(active, storage));
  if (store != null) unawaited(_checkForUpdates(store, active, storage));
}

Future<void> _checkForUpdates(
  CatalogStore store,
  Catalog active,
  SharedPreferences storage,
) async {
  final now = DateTime.now().millisecondsSinceEpoch;
  const key = 'catalogLastCheck';
  final last = storage.getInt(key) ?? 0;
  if (now >= last && now - last < const Duration(hours: 24).inMilliseconds) {
    return;
  }
  if (await store.refresh(active)) {
    try {
      await storage.setInt(key, now);
    } on PlatformException {
      // Retry on the next launch.
    }
  }
}

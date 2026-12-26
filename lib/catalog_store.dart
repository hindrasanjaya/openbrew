import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'catalog.dart';

class CatalogStore {
  CatalogStore(this.file, {this.fetch = download});
  final File file;
  final Future<String> Function() fetch;
  static final url = Uri.parse(
    'https://raw.githubusercontent.com/hindrasanjaya/brewcadence/main/data/catalog.json',
  );

  static Future<String> download() async {
    final client = HttpClient();
    Future<String> read() async {
      final request = await client.getUrl(url);
      request.followRedirects = false;
      final response = await request.close();
      if (response.statusCode != 200) {
        throw HttpException('Catalog unavailable');
      }
      final bytes = <int>[];
      await for (final chunk in response) {
        if (bytes.length + chunk.length > Catalog.maxBytes) {
          throw const FormatException('Catalog too large');
        }
        bytes.addAll(chunk);
      }
      return utf8.decode(bytes);
    }

    try {
      return await read().timeout(const Duration(seconds: 12));
    } finally {
      client.close(force: true);
    }
  }

  Future<Catalog> load(Catalog bundled) async {
    try {
      if (await file.length() <= Catalog.maxBytes) {
        final cached = Catalog.parse(await file.readAsString());
        if (cached.revision > bundled.revision) return cached;
      }
    } catch (_) {
      // Missing, outdated or damaged cache. The bundle is always available.
    }
    return bundled;
  }

  // Only publish a new snapshot after the on-disk replacement succeeds.
  Future<Catalog?> refresh(Catalog current) async {
    try {
      final raw = await fetch();
      final next = Catalog.parse(raw);
      if (next.revision > current.revision) {
        final temp = File('${file.path}.tmp');
        await temp.writeAsString(raw, flush: true);
        await temp.rename(file.path);
        return next;
      }
      return null;
    } catch (_) {
      // Offline, incompatible schema or write failure. Keep the good copy.
      return null;
    }
  }
}

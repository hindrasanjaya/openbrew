import 'dart:io';

import 'package:brewcadence/catalog.dart';

void main(List<String> args) {
  final catalog = Catalog.parse(File('data/catalog.json').readAsStringSync());
  if (args.isNotEmpty) {
    final previous = Catalog.parse(File(args.single).readAsStringSync());
    if (catalog.revision <= previous.revision) {
      throw const FormatException(
        'Increase revision when editing the catalog.',
      );
    }
  }
  stdout.writeln(
    'Revision ${catalog.revision}: ${catalog.grinders.length} grinders, ${catalog.profiles.length} profiles, ${catalog.recipes.length} recipes',
  );
}

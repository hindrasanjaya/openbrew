import 'dart:io';

import 'package:brewcadence/catalog.dart';
import 'package:brewcadence/brew.dart';

final bundled = File('data/catalog.json').readAsStringSync();
final catalog = Catalog.parse(bundled);
final recipes = catalog.recipes;
final particleProfiles = catalog.profiles;
Grinder model(String id) => catalog.grinders[id]!;

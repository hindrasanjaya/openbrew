import 'dart:convert';

import 'brew.dart';
import 'particle_size.dart';

typedef _Row = Map<String, dynamic>;

void _check(bool ok, String message) {
  if (!ok) throw FormatException(message);
}

String _text(dynamic value) {
  _check(
    value is String && value.trim().isNotEmpty && value.length <= 2048,
    'Invalid text',
  );
  return value as String;
}

String _id(dynamic value) {
  final id = _text(value);
  _check(RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(id), 'Invalid ID: $id');
  return id;
}

String _link(dynamic value) {
  final url = _text(value);
  final uri = Uri.parse(url);
  _check(
    uri.scheme == 'https' && uri.host.isNotEmpty && uri.userInfo.isEmpty,
    'Invalid citation: $url',
  );
  return url;
}

int _int(dynamic value, int min, int max) {
  _check(
    value is int && value >= min && value <= max,
    'Expected integer $min–$max, got $value',
  );
  return value as int;
}

class Catalog {
  Catalog._(this.revision, this.grinders, this.recipes, this.profiles);
  final int revision;
  final Map<String, Grinder> grinders;
  final List<Recipe> recipes;
  final Map<Grinder, ParticleProfile> profiles;
  late final Map<String, List<Recipe>> byBrewer = _group();

  Map<String, List<Recipe>> _group() {
    final groups = <String, List<Recipe>>{};
    for (final recipe in recipes) {
      (groups[recipe.brewer] ??= []).add(recipe);
    }
    return groups;
  }

  static const maxBytes = 1024 * 1024;
  factory Catalog.parse(String raw) {
    _check(utf8.encode(raw).length <= maxBytes, 'Catalog too large');
    final data = jsonDecode(raw) as _Row;
    _check(data['schema'] == 1, 'Unsupported schema');
    final revision = _int(data['revision'], 1, 2147483647);
    final grinders = <String, Grinder>{};
    for (final _Row row in data['grinders'] as List) {
      final id = _id(row['id']);
      _check(!grinders.containsKey(id), 'Duplicate grinder $id');
      final travel = (row['travel'] as num).toDouble();
      _check(
        travel >= .1 && travel <= 1000 && travel * 10 == (travel * 10).round(),
        'Invalid travel for $id',
      );
      final dial = row['dial'] as List?;
      _check(dial == null || dial.length == 2, 'Invalid dial for $id');
      final unit = _text(row['unit']);
      _check(unit == 'click' || unit == 'division', 'Invalid unit for $id');
      grinders[id] = Grinder(
        id,
        _text(row['label']),
        travel,
        _int(row['limit'], 3, 10000),
        unit,
        _link(row['source']),
        _text(row['attribution']),
        row['extraSource'] == null ? null : _link(row['extraSource']),
        dial == null
            ? null
            : Dial(_int(dial[0], 1, 100), _int(dial[1], 1, 100)),
      );
    }
    Grinder model(dynamic id) =>
        grinders[id] ?? (throw FormatException('Unknown grinder $id'));
    _check(
      model('q2').inputLimit >= 45 && grinders.containsKey('xPro'),
      'Missing converter defaults',
    );

    final recipes = <Recipe>[];
    final ids = <String>{};
    for (final _Row row in data['recipes'] as List) {
      final id = _id(row['id']);
      _check(ids.add(id), 'Duplicate recipe $id');
      final reference = model(row['grinder']);
      final dose = _int(row['dose'], 8, 200);
      final ratio = row['ratio'] as num;
      _check(ratio >= 1 && ratio <= 100, 'Invalid ratio for $id');
      final steps = <(int, String, double)>[];
      final valves = <int, Valve>{};
      var poured = 0.0;
      for (final _Row step in row['steps'] as List) {
        final time = _int(step['seconds'], 0, 86400);
        _check(
          steps.isEmpty ? time == 0 : time > steps.last.$1,
          'Invalid timer sequence for $id',
        );
        final water = (step['water'] as num).toDouble();
        if (water != 0) {
          _check(
            water > poured && water <= 1,
            'Invalid cumulative pour for $id',
          );
          poured = water;
        }
        if (step['valve'] != null) {
          valves[steps.length] = Valve.values.byName(_text(step['valve']));
        }
        steps.add((time, _text(step['action']), water));
      }
      _check(steps.length >= 2 && poured == 1, 'Incomplete recipe $id');
      final house = row['origin'] == 'house';
      final video = row['videoId'] as String?;
      // Revision 1 predates explicit credits. It used creator-prefixed names.
      final legacy = revision == 1;
      final author = house
          ? 'BrewCadence'
          : legacy
          ? _text(row['name']).split(' · ').first
          : _text(row['author']);
      _check(
        video == null ||
            (!house && RegExp(r'^[A-Za-z0-9_-]{11}$').hasMatch(video)),
        'Invalid video for $id',
      );
      _check(!house || row['source'] == null, 'Conflicting source for $id');
      recipes.add(
        Recipe(
          _text(row['brewer']),
          _text(row['name']),
          dose,
          ratio,
          _int(row['clicks'], 1, reference.inputLimit),
          _int(row['temperature'], 1, 100),
          List.unmodifiable(steps),
          id: id,
          maxDose: _int(row['maxDose'], dose, 200),
          reference: reference,
          author: author,
          videoAuthor: video == null || legacy
              ? null
              : _text(row['videoAuthor']),
          source: house ? null : _link(row['source']),
          notes: house ? null : _text(row['notes']),
          videoId: video,
          valveChanges: Map.unmodifiable(valves),
        ),
      );
    }
    _check(recipes.isNotEmpty, 'Empty recipe catalog');

    final profiles = <Grinder, ParticleProfile>{};
    final rows = (data['profiles'] as List).cast<_Row>();
    // Resolve direct measurements before curves derived from them.
    for (final indirect in [false, true]) {
      for (final row in rows.where((r) => (r['via'] != null) == indirect)) {
        final g = model(row['grinder']);
        _check(!profiles.containsKey(g), 'Duplicate profile for ${g.name}');
        final points = <Point>[];
        for (final List pair in row['samples'] as List) {
          final x = (pair[0] as num).toDouble();
          final y = (pair[1] as num).toDouble();
          _check(
            pair.length == 2 &&
                x >= 1 &&
                y > 0 &&
                y <= 10000 &&
                (points.isEmpty || (x > points.last.$1 && y > points.last.$2)),
            'Invalid curve for ${g.name}',
          );
          points.add((x, y));
        }
        _check(points.length >= 2, 'Too few samples');
        final via = indirect ? profiles[model(row['via'])] : null;
        _check(
          !indirect ||
              (via != null &&
                  !via.indirect &&
                  points.first.$2 >= via.min &&
                  points.last.$2 <= via.max &&
                  row['via'] == 'kUltra' &&
                  ['c40', 'redClix'].contains(g.name)),
          'Invalid sieve reference',
        );
        final profile = ParticleProfile(
          _link(row['source']),
          List.unmodifiable(points),
          via: via,
          multiplier: indirect ? _int(row['multiplier'], 1, 10) : 1,
        );
        _check(
          profile.min < profile.max && profile.max <= g.inputLimit,
          'Invalid profile range for ${g.name}',
        );
        profiles[g] = profile;
      }
    }
    _check(
      profiles[model('c40')]?.microns(26) != null &&
          profiles.containsKey(model('kUltra')) &&
          grinders.containsKey('redClix'),
      'Missing comparison example',
    );
    return Catalog._(
      revision,
      Map.unmodifiable(grinders),
      List.unmodifiable(recipes),
      Map.unmodifiable(profiles),
    );
  }
}

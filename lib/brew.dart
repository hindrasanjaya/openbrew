class Dial {
  const Dial(this.numbers, this.perNumber);

  static const chart = 'https://1zpresso.coffee/grind-setting/';
  final int numbers, perNumber;
  int get perTurn => numbers * perNumber;

  int steps(int turns, int number, int extra) =>
      turns * perTurn + number * perNumber + extra;

  (int, int, int) parts(int steps) =>
      (steps ~/ perTurn, steps % perTurn ~/ perNumber, steps % perNumber);

  String describe(int steps) {
    final (turns, number, extra) = parts(steps);
    return [
      if (turns > 0) '$turns ${turns == 1 ? "turn" : "turns"}',
      if (perNumber == 10) 'Dial $number.$extra' else 'Mark $number',
      if (perNumber != 10 && extra > 0)
        '+$extra ${extra == 1 ? "click" : "clicks"}',
    ].join(' · ');
  }
}

class Grinder {
  const Grinder(
    this.name,
    this.label,
    this.travel,
    this.inputLimit,
    this.unit,
    this.sourceUrl,
    this.attribution,
    this.extraSource,
    this.dial,
  );
  final String name;
  final int inputLimit;
  final Dial? dial;
  final String label;
  final double travel;
  final String sourceUrl;
  final String unit;
  final String attribution;
  final String? extraSource;

  String get specification => dial == null
      ? '$travel μm / $unit'
      : '${dial!.perTurn} clicks / turn · ${dial!.perNumber} / number';

  String setting(int steps) {
    if (steps == 0) return 'Less than 1 $unit';
    final total = '$steps $unit${steps == 1 ? "" : "s"}';
    if (dial == null) return '≈ $total';
    return '≈ ${dial!.describe(steps)} ($total)';
  }

  // Keep half-click ties exact for decimal specifications such as 8.8 μm.
  int get _tenths => (travel * 10).round();

  int convert(int clicks, Grinder target) =>
      (clicks * _tenths + target._tenths ~/ 2) ~/ target._tenths;
}

enum Valve { open, closed }

class Recipe {
  const Recipe(
    this.brewer,
    this.name,
    this.dose,
    this.ratio,
    this.clicks,
    this.temperature,
    this.steps, {
    this.valveChanges = const {},
    this.source,
    required this.author,
    this.videoAuthor,
    this.videoId,
    this.notes,
    required this.reference,
    required this.id,
    required this.maxDose,
  });
  final String id, brewer, name, author;
  final int maxDose;
  final int dose, clicks, temperature;
  final num ratio;
  final String? source, videoId, videoAuthor, notes;
  final Grinder reference;
  // Step index to valve position. Unlisted steps retain the previous position.
  final Map<int, Valve> valveChanges;

  String get ratioLabel => ratio is int ? '$ratio' : ratio.toStringAsFixed(2);
  int water(int grams) => (grams * ratio).round();
  final List<(int, String, double)> steps;

  int targetAt(int i, int grams) {
    for (; i >= 0; i--) {
      final fraction = steps[i].$3;
      if (fraction > 0) return (grams * ratio * fraction).round();
    }
    return 0;
  }

  String instruction(int i, int grams) {
    final (_, action, fraction) = steps[i];
    return fraction == 0 ? action : '$action ${targetAt(i, grams)} g';
  }
}

String clock(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

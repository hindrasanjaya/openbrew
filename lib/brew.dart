enum Grinder {
  q2('1Zpresso Q2', 25),
  xPro('1Zpresso X-Pro', 12.5),
  jx('1Zpresso JX', 25),
  jxPro('1Zpresso JX-Pro', 12.5);

  const Grinder(this.label, this.travel);
  final String label;
  final double travel;

  int convert(int clicks, Grinder target) =>
      (clicks * travel / target.travel).round();
}

class Recipe {
  const Recipe(
    this.brewer,
    this.name,
    this.dose,
    this.ratio,
    this.clicks,
    this.temperature,
    this.steps,
  );
  final String brewer, name;
  final int dose, ratio, clicks, temperature;
  final List<(int, String, double)> steps;

  String instruction(int i, int grams) {
    final (_, action, fraction) = steps[i];
    return fraction == 0
        ? action
        : '$action ${(grams * ratio * fraction).round()} g';
  }
}

const recipes = [
  Recipe('AeroPress', 'Morning press', 14, 14, 42, 90, [
    (0, 'Stand upright • pour to', 1),
    (10, 'Stir gently and fit plunger', 0),
    (90, 'Press slowly', 0),
    (120, 'Serve', 0),
  ]),
  Recipe('Hario Switch', 'Half & half', 15, 16, 54, 93, [
    (0, 'Open switch • pour to', .5),
    (45, 'Close switch • pour to', 1),
    (120, 'Open switch and drain', 0),
    (180, 'Serve', 0),
  ]),
  Recipe('V60', 'Three pours', 18, 16, 50, 94, [
    (0, 'Bloom to', .2),
    (40, 'Pour to', .6),
    (85, 'Pour to', 1),
    (180, 'Serve once drained', 0),
  ]),
  Recipe('AeroPress', 'Short & strong', 16, 10, 38, 92, [
    (0, 'Stand upright • pour to', 1),
    (15, 'Stir and fit plunger', 0),
    (60, 'Press slowly', 0),
    (90, 'Serve or dilute to taste', 0),
  ]),
  Recipe('Hario Switch', 'Full immersion', 15, 15, 48, 94, [
    (0, 'Close switch • pour to', 1),
    (20, 'Stir gently', 0),
    (150, 'Open switch and drain', 0),
    (210, 'Serve once drained', 0),
  ]),
  Recipe('V60', 'Steady pour', 16, 15, 46, 92, [
    (0, 'Bloom to', .2),
    (35, 'Pour slowly to', 1),
    (150, 'Serve once drained', 0),
  ]),
];

String clock(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

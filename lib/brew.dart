enum Grinder {
  q2(
    '1Zpresso Q2',
    25,
    'https://1zpresso.coffee/manual-q-jp/',
  ),
  xPro(
    '1Zpresso X-Pro',
    12.5,
    'https://1zpresso.coffee/wp-content/uploads/2022/08/X-Pro-User-Manual.pdf',
  ),
  jx(
    '1Zpresso JX',
    25,
    'https://1zpresso.coffee/jx-vs-jxpro/',
  ),
  jxPro(
    '1Zpresso JX-Pro',
    12.5,
    'https://1zpresso.coffee/jx-vs-jxpro/',
  ),
  jMax(
    '1Zpresso J-Max',
    8.8,
    'https://1zpresso.coffee/wp-content/uploads/2021/08/J-Max-User-Manual-20210819.pdf',
  ),
  jUltra(
    '1Zpresso J-Ultra',
    8,
    'https://1zpresso.coffee/j-ultra/',
  ),
  kUltra(
    '1Zpresso K-Ultra',
    20,
    'https://1zpresso.coffee/manual-kultra-en/',
  ),
  xUltra(
    '1Zpresso X-Ultra',
    12.5,
    'https://1zpresso.coffee/manual-xultra-en/',
  ),
  zp6(
    '1Zpresso ZP6 Special',
    22,
    'https://1zpresso.coffee/product/zp6-special/',
  ),
  kPro(
    '1Zpresso K-Pro',
    22,
    'https://1zpresso.coffee/k/',
  ),
  kMax(
    '1Zpresso K-Max',
    22,
    'https://1zpresso.coffee/k/',
  ),
  kPlus(
    '1Zpresso K-Plus',
    22,
    'https://1zpresso.coffee/k/',
  ),
  k0(
    'KINGrinder K0',
    18,
    'https://www.kingrinder.com/blog/comparison',
  ),
  k1(
    'KINGrinder K1',
    18,
    'https://www.kingrinder.com/blog/comparison',
  ),
  k2(
    'KINGrinder K2',
    18,
    'https://www.kingrinder.com/blog/comparison',
  ),
  k3(
    'KINGrinder K3',
    18,
    'https://www.kingrinder.com/blog/comparison',
  ),
  k4(
    'KINGrinder K4',
    16,
    'https://www.kingrinder.com/blog/comparison',
  ),
  k5(
    'KINGrinder K5',
    18,
    'https://www.kingrinder.com/blog/comparison',
  ),
  k6(
    'KINGrinder K6',
    16,
    'https://www.kingrinder.com/blog/comparison',
  ),
  p0(
    'KINGrinder P0',
    33.3,
    'https://www.kingrinder.com/p',
  ),
  p1(
    'KINGrinder P1',
    33.3,
    'https://www.kingrinder.com/p',
  ),
  p2(
    'KINGrinder P2',
    33.3,
    'https://www.kingrinder.com/p',
  );

  const Grinder(this.label, this.travel, this.sourceUrl);
  final String label;
  final double travel;
  final String sourceUrl;

  // Keep the converter's original 2.25 mm input window across all models.
  // This is a UI limit, not a mechanical end stop.
  int get inputLimit => (2250 / travel).floor();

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

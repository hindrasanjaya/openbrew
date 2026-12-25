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
  ),
  c3(
    'Timemore C3 Classic',
    83.3,
    'https://www.timemore.com/collections/manual-grinders/products/c3-series',
  ),
  c3Esp(
    'Timemore C3 ESP',
    23.3,
    'https://www.timemore.com/collections/manual-grinders/products/c3-series',
  ),
  c5Pro(
    'Timemore C5 Pro',
    31,
    'https://www.timemore.com/collections/manual-grinders/products/timemore-manual-coffee-grinder-chestnut-c5-series',
  ),
  c5EspPro(
    'Timemore C5 ESP Pro',
    15,
    'https://www.timemore.com/collections/manual-grinders/products/timemore-manual-coffee-grinder-chestnut-c5-series',
  ),
  s5Pro(
    'Timemore S5 Pro',
    15,
    'https://www.timemore.com/products/timemore-manual-coffee-grinder-chestnut-s5-pro',
  ),
  c40(
    'Comandante C40',
    58,
    'https://www.reddit.com/r/1zpresso/comments/14f3qrk/',
    attribution: 'Community estimate of vertical movement',
  ),
  redClix(
    'Comandante C40 Red Clix',
    29,
    'https://comandantegrinder.com/products/red-clix-drivetrain-set',
    attribution: 'Half the estimated C40 travel • manufacturer ratio',
    extraSource: 'https://www.reddit.com/r/1zpresso/comments/14f3qrk/',
  ),
  traveler(
    'Kinu M47 Traveler',
    10,
    'https://kinugrinders.com/products/m47-traveler',
    unit: 'division',
  ),
  rebel(
    'Kinu M47 Rebel',
    10,
    'https://kinugrinders.com/products/m47-rebel',
    unit: 'division',
  );

  const Grinder(
    this.label,
    this.travel,
    this.sourceUrl, {
    this.unit = 'click',
    this.attribution = 'Manufacturer specification',
    this.extraSource,
  });

  final String label;
  final double travel;
  final String sourceUrl;
  final String unit;
  final String attribution;
  final String? extraSource;

  String setting(int steps) => steps == 0
      ? 'Less than 1 $unit'
      : '≈ $steps $unit${steps == 1 ? "" : "s"}';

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
  Recipe('AeroPress', 'Long steep', 13, 15, 47, 94, [
    (0, 'Stand upright • pour to', 1),
    (15, 'Stir twice and fit plunger', 0),
    (180, 'Press gently', 0),
    (210, 'Serve', 0),
  ]),
  Recipe('Hario Switch', 'Bloom then steep', 14, 15, 51, 92, [
    (0, 'Open switch • bloom to', .2),
    (40, 'Close switch • pour to', 1),
    (110, 'Open switch and drain', 0),
    (165, 'Serve once drained', 0),
  ]),
  Recipe('V60', 'Five equal pours', 15, 16, 55, 93, [
    (0, 'Bloom to', .2),
    (40, 'Pour to', .4),
    (75, 'Pour to', .6),
    (110, 'Pour to', .8),
    (145, 'Pour to', 1),
    (210, 'Serve once drained', 0),
  ]),
  Recipe('French press', 'Classic steep', 20, 15, 65, 94, [
    (0, 'Saturate grounds • pour to', 1),
    (30, 'Stir gently and cover', 0),
    (240, 'Lower plunger slowly', 0),
    (270, 'Decant into a cup', 0),
  ]),
  Recipe('French press', 'Quiet settle', 18, 17, 54, 95, [
    (0, 'Pour to', 1),
    (240, 'Break crust and skim foam', 0),
    (480, 'Rest filter at surface and decant gently', 0),
  ]),
  Recipe('French press', 'Rich cup', 20, 12, 60, 89, [
    (0, 'Saturate grounds • pour to', .3),
    (30, 'Top up to', 1),
    (45, 'Stir and cover', 0),
    (210, 'Press slowly', 0),
    (240, 'Decant and serve', 0),
  ]),
  Recipe('Clever Dripper', 'Easy immersion', 16, 16, 49, 93, [
    (0, 'Off the cup • pour to', 1),
    (15, 'Stir to wet all grounds', 0),
    (120, 'Set on cup to drain', 0),
    (195, 'Serve once drained', 0),
  ]),
  Recipe('Clever Dripper', 'Split steep', 18, 15, 54, 91, [
    (0, 'Off the cup • pour to', .5),
    (45, 'Top up to', 1),
    (150, 'Set on cup to drain', 0),
    (225, 'Serve once drained', 0),
  ]),
  Recipe('Clever Dripper', 'Gentle bloom', 15, 17, 52, 95, [
    (0, 'Off the cup • bloom to', .2),
    (35, 'Pour to', 1),
    (90, 'Swirl once', 0),
    (180, 'Set on cup to drain', 0),
    (255, 'Serve once drained', 0),
  ]),
  Recipe('Kalita Wave', 'Low pulses', 16, 16, 52, 93, [
    (0, 'Bloom to', .2),
    (35, 'Pour low to', .5),
    (70, 'Pour low to', .75),
    (105, 'Pour low to', 1),
    (180, 'Serve once drained', 0),
  ]),
  Recipe('Kalita Wave', 'Slow spiral', 15, 15, 48, 91, [
    (0, 'Bloom to', .2),
    (40, 'Slow spiral pour to', 1),
    (165, 'Serve once drained', 0),
  ]),
  Recipe('Kalita Wave', 'Three equal pours', 18, 16, 56, 95, [
    (0, 'Wet evenly to', 1 / 3),
    (45, 'Pour to', 2 / 3),
    (90, 'Pour to', 1),
    (195, 'Serve once drained', 0),
  ]),
];

String clock(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

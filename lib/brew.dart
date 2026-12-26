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
      if (perNumber != 10 && extra > 0) '+$extra ${extra == 1 ? "click" : "clicks"}',
    ].join(' · ');
  }
}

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

  Dial? get dial => switch (this) {
    q2 || jx => const Dial(10, 3),
    jxPro => const Dial(10, 4),
    xPro || xUltra => const Dial(6, 10),
    jMax || zp6 || kPro || kMax || kPlus => const Dial(9, 10),
    jUltra || kUltra => const Dial(10, 10),
    _ => null,
  };

  String get specification => dial == null
      ? '$travel μm / $unit'
      : '${dial!.perTurn} clicks / turn · ${dial!.perNumber} / number';

  String setting(int steps) {
    if (steps == 0) return 'Less than 1 $unit';
    final total = '$steps $unit${steps == 1 ? "" : "s"}';
    if (dial == null) return '≈ $total';
    return '≈ ${dial!.describe(steps)} ($total)';
  }

  int get inputLimit => switch (this) {
    jxPro => 200,
    xPro || xUltra => 240,
    jMax => 405,
    jUltra => 450,
    kUltra => 130,
    _ => (2250 / travel).floor(),
  };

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
    this.videoId,
    this.notes,
    this.reference = Grinder.q2,
  });
  final String brewer, name;
  final int dose, clicks, temperature;
  final num ratio;
  final String? source, videoId, notes;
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
    return fraction == 0
        ? action
        : '$action ${targetAt(i, grams)} g';
  }
}

const recipes = [
  Recipe('AeroPress', 'Morning press', 14, 14, 42, 90, [
    (0, 'Stand upright • pour to', 1),
    (10, 'Stir gently and fit plunger', 0),
    (90, 'Press slowly', 0),
    (120, 'Serve', 0),
  ]),
  Recipe('Hario Switch', 'Coffee Chronicler · Half & half', 15, 16, 54, 93, [
    (0, 'Open switch • pour to', .5),
    (45, 'Close switch • pour to', 1),
    (120, 'Open switch and drain', 0),
    (180, 'Serve', 0),
  ],
    valveChanges: {0: Valve.open, 1: Valve.closed, 2: Valve.open},
    videoId: '68ZOXrXbVHc',
    source: 'https://coffeechronicler.com/hario-switch/',
    notes: 'Standard timing, scaled to 15 g. BrewCadence suggests 93°C.',
  ),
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
  ],
    valveChanges: {0: Valve.closed, 2: Valve.open},
  ),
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
  ],
    valveChanges: {0: Valve.open, 1: Valve.closed, 2: Valve.open},
  ),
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
  Recipe('Hario Switch', 'Sherry Hsu · Sherrycipe', 16, 15, 70, 93, [
    (0, 'Open • circle to', 50 / 240),
    (30, 'Stay open • circle to', 150 / 240),
    (60, 'Close • pour down the center to', 1),
    (90, 'Open and drain', 0),
    (120, 'Serve once drained', 0),
  ],
    valveChanges: {0: Valve.open, 2: Valve.closed, 3: Valve.open},
    videoId: 'wCNxPYyGWoo',
    source: 'https://www.youtube.com/watch?v=wCNxPYyGWoo',
    notes: 'K-Ultra 7.0, medium-coarse. BrewCadence suggests 93°C. Finish around 1:45–2:00.',
    reference: Grinder.kUltra,
  ),
  Recipe('Hario Switch', 'Coffee Chronicler · Sweet', 20, 16, 54, 93, [
    (0, 'Open • pour to', 160 / 320),
    (25, 'Close • pour to', 1),
    (120, 'Open and drain', 0),
    (180, 'Serve once drained', 0),
  ],
    valveChanges: {0: Valve.open, 1: Valve.closed, 2: Valve.open},
    videoId: 'KYvSzfIxfDY',
    source: 'https://coffeechronicler.com/hario-switch/',
    notes: 'The earlier closure extends immersion. BrewCadence suggests 93°C.',
  ),
  Recipe('Hario Switch', 'Tetsu Kasuya · Devil', 20, 14, 40, 90, [
    (0, 'Open • bloom at 90°C to', 60 / 280),
    (30, 'Stay open • pour at 90°C to', 120 / 280),
    (75, 'Close • use 70°C water to reach', 1),
    (105, 'Open and drain', 0),
    (180, 'Remove dripper and taste', 0),
  ],
    valveChanges: {0: Valve.open, 2: Valve.closed, 3: Valve.open},
    videoId: 'gC8K40kZ_6E',
    source: 'https://klaire.codes/coffee/coffee/tetsu-kasuya-hario-switch-god-devil/',
    notes: 'Grind relatively fine. Prepare water at both 90°C and 70°C.',
  ),
  Recipe('Hario Switch', 'Ryan Wibawa · Two steeps', 15, 220 / 15, 50, 86, [
    (0, 'Close • use 86°C water to reach', 100 / 220),
    (40, 'Open for about 5 seconds', 0),
    (45, 'Close • use 92°C water to reach', 1),
    (110, 'Open and drain', 0),
    (150, 'Serve once drained', 0),
  ],
    valveChanges: {0: Valve.closed, 1: Valve.open, 2: Valve.closed, 3: Valve.open},
    source: 'https://www.hario-europe.com/blogs/hario-community/interview-with-ryan-wibawa-switch-recipe',
    notes: 'Medium grind. Prepare 86°C and 92°C water. One clock includes the first 5-second drain and 65-second second steep.',
  ),
  Recipe('Hario Switch', 'Partners Coffee · Three pours', 15, 16, 44, 93, [
    (0, 'Open • pour over 10 seconds to', 30 / 240),
    (40, 'Stay open • pour over 15 seconds to', 140 / 240),
    (75, 'Close • pour slowly to', 1),
    (150, 'Open and drain', 0),
    (240, 'Close and lift off the brewer', 0),
  ],
    valveChanges: {0: Valve.open, 2: Valve.closed, 3: Valve.open, 4: Valve.closed},
    source: 'https://help.partnerscoffee.com/en-US/hario-switch-413861',
    notes: 'Medium-fine grind. Use small circles. BrewCadence picks 93°C within the published range.',
  ),
  Recipe('Hario Switch', 'La Cabra · Immersion bloom', 15, 250 / 15, 56, 96, [
    (0, 'Close • bloom to', 60 / 250),
    (45, 'Open • continue pouring to', 1),
    (120, 'Serve once drained', 0),
  ],
    valveChanges: {0: Valve.closed, 1: Valve.open},
    source: 'https://lacabra.com/pages/hario-switch-brew-guide',
    notes: 'Medium-coarse grind. Release the bloom as you begin the second pour.',
  ),
  Recipe('Hario Switch', 'Hario UK · Steep and swirl', 15, 250 / 15, 50, 93, [
    (0, 'Close • bloom to', 50 / 250),
    (30, 'Keep closed • fill to', 1),
    (120, 'Open and swirl gently', 0),
    (180, 'Serve once drained', 0),
  ],
    valveChanges: {0: Valve.closed, 2: Valve.open},
    source: 'https://www.hario.co.uk/pages/brew-guides-switch',
    notes: 'Medium grind, 92–94°C. Use a cone large enough for the full immersion volume.',
  ),
  Recipe('Hario Switch', 'Reddit · Four pours', 20, 15, 21, 92, [
    (0, 'Close • bloom to', 60 / 300),
    (30, 'Keep closed • pour to', 150 / 300),
    (75, 'Open • pour to', 240 / 300),
    (95, 'At bed level, close and pour to', 1),
    (130, 'Open and drain', 0),
    (160, 'Serve once drained', 0),
  ],
    valveChanges: {0: Valve.closed, 2: Valve.open, 3: Valve.closed, 4: Valve.open},
    source: 'https://www.reddit.com/r/pourover/comments/1o0ltl5/',
    notes: 'C40 MK4 at 21 clicks. For pour four, wait until the water reaches the bed, around 1:35–1:40.',
    reference: Grinder.c40,
  ),
  Recipe('Hario Switch', 'Reddit · Split bloom', 15, 250 / 15, 16, 93, [
    (0, 'Close • wet evenly to', 50 / 250),
    (30, 'Open • reserve bloom in first cup', 0),
    (45, 'Over second cup, close, pour briskly and stir. Total', 1),
    (105, 'Open and drain', 0),
    (150, 'Blend reserved bloom to taste', 0),
  ],
    valveChanges: {0: Valve.closed, 1: Valve.open, 2: Valve.closed, 3: Valve.open},
    source: 'https://www.reddit.com/r/pourover/comments/tc5jd1/',
    notes: 'C40 at 16 clicks. Use a fast filter and two cups. Keep the cumulative water count when swapping cups.',
    reference: Grinder.c40,
  ),
];

String clock(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

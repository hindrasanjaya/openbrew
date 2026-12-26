import 'brew.dart';

typedef Point = (double, double);

// A curve is strictly increasing in both directions. Never project past a
// measured endpoint, even if rounding would produce a valid click.
double? _lookup(List<Point> points, double x, {bool reverse = false}) {
  for (var i = 1; i < points.length; i++) {
    final (a, b) = points[i - 1];
    final (c, d) = points[i];
    final (x0, y0, x1, y1) = reverse ? (b, a, d, c) : (a, b, c, d);
    if (x == x0) return y0;
    if (x == x1) return y1;
    if (x > x0 && x < x1) return y0 + (x - x0) * (y1 - y0) / (x1 - x0);
  }
  return null;
}

class ParticleProfile {
  const ParticleProfile(this.slug, this.samples, {this.multiplier = 0});

  final String slug;
  final List<Point> samples;
  final int multiplier;
  bool get indirect => multiplier != 0;
  int get min => (samples.first.$1 * (indirect ? multiplier : 1)).ceil();
  int get max => (samples.last.$1 * (indirect ? multiplier : 1)).floor();
  String get url => indirect
      ? 'https://howitfared.com/reviews/1zpresso-k-ultra-c40-sieve-grind-settings/'
      : 'https://www.9barbenchmark.com/grinders/$slug-review';

  double? microns(int clicks) {
    if (clicks < min || clicks > max) return null;
    if (!indirect) return _lookup(samples, clicks.toDouble());
    final equivalent = _lookup(samples, clicks / multiplier);
    return equivalent == null ? null : _lookup(_kUltra, equivalent);
  }

  // Inverting two curves can put a half-click a few ulps below the tie.
  int _nearest(double clicks) => (clicks + 1e-10).round();

  int? setting(double size) {
    if (!indirect) {
      final clicks = _lookup(samples, size, reverse: true);
      return clicks == null ? null : _nearest(clicks);
    }
    final equivalent = _lookup(_kUltra, size, reverse: true);
    if (equivalent == null) return null;
    final standard = _lookup(samples, equivalent, reverse: true);
    return standard == null ? null : _nearest(standard * multiplier);
  }
}

// 9 Bar Benchmark, mean of five DiFluid Omni D50 scans at each setting.
// Coordinates are total clicks from zero and median particle size in μm.
// The review slugs below form the source URLs displayed in Convert.
const _kUltra = <Point>[
  (10, 426.96),
  (20, 452.86),
  (30, 503.14),
  (40, 578.70),
  (50, 625.70),
  (60, 679.50),
  (70, 820.42),
  (80, 1098.20),
  (90, 1163.82),
  (100, 1224.98),
  (110, 1294.88),
  (120, 1372.36),
  (130, 1446.38),
];

// How It Fared's sieve comparison: standard C40 clicks → K-Ultra clicks.
// Use the midpoint of the reported 20–21 click match. Red Clix doubles
// the standard click count per Comandante (Grinder.redClix.sourceUrl).
const _sieve = <Point>[(20.5, 74), (22, 77), (26, 91)];

const particleProfiles = {
  Grinder.kUltra: ParticleProfile('1zpresso-k-ultra', _kUltra),
  Grinder.jUltra: ParticleProfile('1zpresso-j-ultra', [
    (100, 409.96),
    (150, 496.06),
    (200, 637.50),
    (250, 848.98),
    (300, 1134.38),
    (350, 1217.10),
    (400, 1405.18),
    (450, 1413.86),
  ]),
  Grinder.k6: ParticleProfile('kingrinder-k6', [
    (20, 350.38), (30, 369.22), (40, 441.56), (50, 582.60), (60, 629.80),
    (70, 747.80), (80, 801.82),
    // Pool the inverted 90/100 measurements at their mean coordinates.
    (95, 939.08), (110, 1151.04), (120, 1161.32),
  ]),
  Grinder.c5EspPro: ParticleProfile('timemore-c5-esp-pro', [
    (20, 331.50),
    (30, 371.46),
    (40, 432.98),
    (50, 497.32),
    (60, 564.84),
    (70, 724.34),
    (80, 730.66),
    (90, 922.54),
    (100, 1157.70),
    (110, 1235.86),
    (120, 1373.68),
    (130, 1465.62),
    (140, 1492.46),
    (150, 1636.06),
  ]),
  Grinder.c40: ParticleProfile('sieve', _sieve, multiplier: 1),
  Grinder.redClix: ParticleProfile('sieve', _sieve, multiplier: 2),
};

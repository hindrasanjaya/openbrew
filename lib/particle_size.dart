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
  const ParticleProfile(
    this.url,
    this.samples, {
    this.multiplier = 1,
    this.via,
  });

  final String url;
  final ParticleProfile? via;
  final List<Point> samples;
  final int multiplier;
  bool get indirect => via != null;
  int get min => (samples.first.$1 * multiplier).ceil();
  int get max => (samples.last.$1 * multiplier).floor();
  double? microns(int clicks) {
    if (clicks < min || clicks > max) return null;
    if (!indirect) return _lookup(samples, clicks.toDouble());
    final equivalent = _lookup(samples, clicks / multiplier);
    return equivalent == null ? null : _lookup(via!.samples, equivalent);
  }

  // Inverting two curves can put a half-click a few ulps below the tie.
  int _nearest(double clicks) => (clicks + 1e-10).round();

  int? setting(double size) {
    if (!indirect) {
      final clicks = _lookup(samples, size, reverse: true);
      return clicks == null ? null : _nearest(clicks);
    }
    final equivalent = _lookup(via!.samples, size, reverse: true);
    if (equivalent == null) return null;
    final standard = _lookup(samples, equivalent, reverse: true);
    return standard == null ? null : _nearest(standard * multiplier);
  }
}

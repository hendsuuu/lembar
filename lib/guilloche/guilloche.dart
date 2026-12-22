import 'dart:math' as math;
import 'dart:ui';

/// Banknote security lines. Every wallet, goal and splash ring is drawn from
/// the same curve: r(t) = R + A cos(n t + phase).
abstract final class Guilloche {
  static final _cache = <Object, Path>{};

  /// One closed loop, starting at twelve o'clock and running clockwise.
  static Path loop(Offset c, double radius, double amplitude, int petals, double phase) {
    final steps = math.max(90, petals * 9);
    final path = Path();
    for (var i = 0; i <= steps; i++) {
      final t = 2 * math.pi * i / steps - math.pi / 2;
      final r = radius + amplitude * math.cos(petals * t + phase);
      final x = c.dx + r * math.cos(t), y = c.dy + r * math.sin(t);
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    return path;
  }

  /// [lines] loops with evenly spread phases, centred on the origin.
  static List<Path> loops(RingSpec ring) => [
    for (var j = 0; j < ring.lines; j++)
      loop(Offset.zero, ring.radius, ring.amplitude, ring.petals, 2 * math.pi * j / ring.lines),
  ];

  /// The same loops merged into one path, cached.
  static Path ring(RingSpec ring) => _cache.putIfAbsent(ring, () {
    final path = Path();
    for (final l in loops(ring)) {
      path.addPath(l, Offset.zero);
    }
    return path;
  });

  /// A ribbon of waves across [width], centred on y = 0.
  static Path band(double width, BandSpec band) => _cache.putIfAbsent((width.round(), band), () {
    final path = Path();
    for (var j = 0; j < band.lines; j++) {
      final p = math.pi * j / band.lines;
      for (var x = -4.0; x <= width + 4; x += 4) {
        final y =
            band.amplitude *
            math.sin(2 * math.pi * x / band.wave + p + band.shift) *
            (.55 + .45 * math.cos(2 * math.pi * x / (band.wave * 2.6) + p));
        x == -4 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
    }
    return path;
  });
}

typedef RingSpec = ({double radius, double amplitude, int petals, int lines});

RingSpec ringSpec(double radius, double amplitude, int petals, [int lines = 6]) =>
    (radius: radius, amplitude: amplitude, petals: petals, lines: lines);

typedef BandSpec = ({double y, double amplitude, double wave, int lines, double shift});

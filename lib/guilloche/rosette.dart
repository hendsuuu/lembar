import 'dart:ui' show PathMetric;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/frozen_paint.dart';
import 'guilloche.dart';

/// Rosettes whose lines are inked up to [progress]. A full circle is a full goal.
class Rosette extends StatefulWidget {
  const Rosette({
    super.key,
    required this.size,
    required this.rings,
    required this.progress,
    this.baseColor,
    this.strokeWidth = 1.1,
    this.child,
  });

  final double size;
  final List<(RingSpec, Color)> rings;

  /// Inked share of each ring, by ring index.
  final double Function(int ring) progress;

  /// Colour of the uninked lines. Leave out to draw only the inked part.
  final Color? baseColor;
  final double strokeWidth;
  final Widget? child;

  @override
  State<Rosette> createState() => _RosetteState();
}

class _RosetteState extends State<Rosette> {
  // Measuring the loops is the costly part, so keep the metrics.
  late List<List<_InkedLoop>> _metrics = _measure();

  List<List<_InkedLoop>> _measure() => [
    for (final (ring, _) in widget.rings) [for (final l in Guilloche.loops(ring)) _InkedLoop(l)],
  ];

  @override
  void didUpdateWidget(Rosette old) {
    super.didUpdateWidget(old);
    final same =
        old.rings.length == widget.rings.length &&
        [for (var i = 0; i < widget.rings.length; i++) old.rings[i].$1 == widget.rings[i].$1].every((e) => e);
    if (!same) _metrics = _measure();
  }

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: widget.size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        if (widget.baseColor case final base?) FrozenPaint(size: _square, painter: _BasePainter(widget.rings, base)),
        FrozenPaint(
          size: _square,
          settle: const Duration(milliseconds: 150),
          painter: _InkPainter(
            metrics: _metrics,
            rings: widget.rings,
            progress: [for (var i = 0; i < widget.rings.length; i++) widget.progress(i).clamp(0.0, 1.0)],
            strokeWidth: widget.strokeWidth,
          ),
        ),
        ?widget.child,
      ],
    ),
  );

  Size get _square => Size.square(widget.size);
}

class _InkedLoop {
  _InkedLoop(Path path) : _metric = path.computeMetrics().first;
  final PathMetric _metric;

  Path upTo(double t) => _metric.extractPath(0, _metric.length * t);
}

/// The uninked lines underneath.
class _BasePainter extends CustomPainter {
  _BasePainter(this.rings, this.color);

  final List<(RingSpec, Color)> rings;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .7
      ..color = color.withValues(alpha: .55);
    for (final (ring, _) in rings) {
      canvas.drawPath(Guilloche.ring(ring), paint);
    }
  }

  @override
  bool shouldRepaint(_BasePainter old) => old.color != color || !listEquals(old.rings, rings);
}

class _InkPainter extends CustomPainter {
  _InkPainter({required this.metrics, required this.rings, required this.progress, required this.strokeWidth});

  final List<List<_InkedLoop>> metrics;
  final List<(RingSpec, Color)> rings;
  final List<double> progress;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    for (final (i, (_, color)) in rings.indexed) {
      if (progress[i] <= 0) continue;
      paint.color = color;
      for (final m in metrics[i]) {
        canvas.drawPath(m.upTo(progress[i]), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_InkPainter old) => !listEquals(old.progress, progress) || !listEquals(old.rings, rings);
}

/// Rosettes used as background texture on wallets and cards.
class RingTexture extends StatelessWidget {
  const RingTexture({super.key, required this.center, required this.rings, this.band, this.strokeWidth = .7});

  /// Measured from the top right corner: dx goes left, dy goes down.
  final Offset center;
  final List<(RingSpec, Color)> rings;

  /// Ribbon of waves behind the rings.
  final (BandSpec, Color)? band;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) =>
      FrozenPaint(size: Size.infinite, painter: _TexturePainter(center, rings, band, strokeWidth));
}

class _TexturePainter extends CustomPainter {
  _TexturePainter(this.center, this.rings, this.band, this.strokeWidth);

  final Offset center;
  final List<(RingSpec, Color)> rings;
  final (BandSpec, Color)? band;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    if (band case (final spec, final color)) {
      canvas.save();
      canvas.translate(0, spec.y);
      canvas.drawPath(Guilloche.band(size.width, spec), paint..color = color);
      canvas.restore();
    }
    canvas.translate(size.width - center.dx, center.dy);
    for (final (ring, color) in rings) {
      canvas.drawPath(Guilloche.ring(ring), paint..color = color);
    }
  }

  @override
  bool shouldRepaint(_TexturePainter old) =>
      old.center != center || old.band != band || old.strokeWidth != strokeWidth || !listEquals(old.rings, rings);
}

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/motion.dart';

/// Share per category. Tapping a slice widens it and quiets the others.
class DonutChart extends StatefulWidget {
  const DonutChart({
    super.key,
    required this.slices,
    required this.selected,
    required this.onSelect,
    required this.replay,
    required this.child,
  });

  /// Share between 0 and 1, and colour.
  final List<(double, Color)> slices;
  final int? selected;
  final ValueChanged<int> onSelect;
  final Object replay;
  final Widget child;

  static const size = 212.0;

  @override
  State<DonutChart> createState() => _DonutChartState();
}

class _DonutChartState extends State<DonutChart> with SingleTickerProviderStateMixin {
  late final _focus = AnimationController(vsync: this, duration: const Duration(milliseconds: 250), value: 1);
  int? _previous;

  @override
  void didUpdateWidget(DonutChart old) {
    super.didUpdateWidget(old);
    if (old.selected == widget.selected) return;
    _previous = old.selected;
    Motion.reduced(context) ? _focus.value = 1 : _focus.forward(from: 0);
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _tap(TapUpDetails d) {
    final p = d.localPosition - const Offset(DonutChart.size / 2, DonutChart.size / 2);
    if ((p.distance - _DonutPainter.radius).abs() > 26) return;
    final turn = ((math.atan2(p.dy, p.dx) + math.pi / 2) / (2 * math.pi)) % 1;
    var end = 0.0;
    for (final (i, (share, _)) in widget.slices.indexed) {
      end += share;
      if (turn < end) return widget.onSelect(i);
    }
  }

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: DonutChart.size,
    child: GestureDetector(
      onTapUp: _tap,
      excludeFromSemantics: true,
      behavior: HitTestBehavior.opaque,
      child: Reveal(
        replay: widget.replay,
        curve: Curves.easeOutCubic,
        builder: (_, t) => AnimatedBuilder(
          animation: _focus,
          builder: (_, child) => CustomPaint(
            painter: _DonutPainter(widget.slices, t, widget.selected, _previous, Curves.ease.transform(_focus.value)),
            child: child,
          ),
          child: Padding(
            padding: const EdgeInsets.all(34),
            child: Center(child: widget.child),
          ),
        ),
      ),
    ),
  );
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.slices, this.sweep, this.selected, this.previous, this.focus);

  final List<(double, Color)> slices;
  final double sweep;
  final int? selected;
  final int? previous;
  final double focus;

  static const radius = 88.0;
  static const _gap = .007;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: radius);
    double mix(double Function(int? chosen) f) => f(previous) + (f(selected) - f(previous)) * focus;
    var start = 0.0;
    for (final (i, (share, color)) in slices.indexed) {
      final length = share * sweep - _gap;
      if (length > 0) {
        canvas.drawArc(
          rect,
          (start * sweep + _gap / 2 - .25) * 2 * math.pi,
          length * 2 * math.pi,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = mix((s) => s == i ? 32 : 26)
            ..color = color.withValues(alpha: mix((s) => s == null || s == i ? 1 : .28)),
        );
      }
      start += share;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) => true;
}

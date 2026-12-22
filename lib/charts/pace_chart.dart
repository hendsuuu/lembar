import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../core/motion.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';

/// Running total of this month against last month. Touch or drag to read a day.
class PaceChart extends StatefulWidget {
  const PaceChart({super.key, required this.current, required this.previous, required this.day, required this.onDay});

  /// Running totals in rupiah, one per day.
  final List<int> current;
  final List<int> previous;

  /// Highlighted day, counted from 1.
  final int day;
  final ValueChanged<int> onDay;

  @override
  State<PaceChart> createState() => _PaceChartState();
}

class _PaceChartState extends State<PaceChart> {
  Timer? _reset;

  @override
  void dispose() {
    _reset?.cancel();
    super.dispose();
  }

  void _pick(Offset at, double width) {
    _reset?.cancel();
    final day = ((at.dx - _PacePainter.left) / _PacePainter.step(width)).round() + 1;
    widget.onDay(day.clamp(1, widget.current.length));
  }

  /// Gives the reader a moment with the figure after lifting the finger.
  void _release() {
    _reset?.cancel();
    _reset = Timer(const Duration(milliseconds: 1600), () => widget.onDay(widget.current.length));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final now = widget.current.length;
    return Semantics(
      image: true,
      label:
          'Grafik garis pengeluaran kumulatif. Desember ${Fmt.millions(widget.current.last)} sampai tanggal $now, '
          'November ${Fmt.millions(widget.previous[now - 1])} di tanggal yang sama.',
      child: LayoutBuilder(
        builder: (context, box) {
          final width = box.maxWidth;
          return MouseRegion(
            cursor: SystemMouseCursors.precise,
            onHover: (e) => _pick(e.localPosition, width),
            onExit: (_) => _release(),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTapDown: (d) => _pick(d.localPosition, width),
              onTapUp: (_) => _release(),
              onHorizontalDragStart: (d) => _pick(d.localPosition, width),
              onHorizontalDragUpdate: (d) => _pick(d.localPosition, width),
              onHorizontalDragEnd: (_) => _release(),
              child: Reveal(
                duration: Motion.line,
                builder: (_, t) => CustomPaint(
                  size: Size(width, 184),
                  painter: _PacePainter(widget.current, widget.previous, widget.day, t, c),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PacePainter extends CustomPainter {
  _PacePainter(this.current, this.previous, this.day, this.t, this.c);

  final List<int> current;
  final List<int> previous;
  final int day;
  final double t;
  final LembarColors c;

  static const left = 4.0;
  static const base = 160.0;
  static const plot = 150.0;
  static const tick = 2500000;
  static double step(double width) => (width - 27.5) / 30;

  @override
  void paint(Canvas canvas, Size size) {
    final dx = step(size.width);
    final peak = math.max(current.last, previous.last);
    final top = math.max(7500000, (peak / tick).ceil() * tick);
    double x(int d) => left + (d - 1) * dx;
    double y(num v) => base - v / top * plot;
    Path line(List<int> values) {
      final path = Path()..moveTo(x(1), y(values.first));
      for (var i = 1; i < values.length; i++) {
        path.lineTo(x(i + 1), y(values[i]));
      }
      return path;
    }

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (var v = 0; v < top; v += tick) {
      canvas.drawLine(
        Offset(0, y(v)),
        Offset(size.width, y(v)),
        Paint()
          ..color = c.line
          ..strokeWidth = 1,
      );
      if (v > 0) _text(canvas, Fmt.millions(v), Offset(size.width, y(v) - 5), 1);
    }

    final now = line(current);
    final area = Path.from(now)
      ..lineTo(x(current.length), base)
      ..lineTo(left, base)
      ..close();
    final fade = ((t - .6) / .4).clamp(0.0, 1.0);
    canvas.drawPath(area, Paint()..color = c.spend.withValues(alpha: .14 * fade));

    for (final m in line(previous).computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 6) {
        final at = m.getTangentForOffset(d)!.position;
        canvas.drawCircle(at, 1, Paint()..color = c.reference);
      }
    }

    final drawn = Motion.draw.transform(t);
    for (final m in now.computeMetrics()) {
      canvas.drawPath(
        m.extractPath(0, m.length * drawn),
        stroke
          ..color = c.spend
          ..strokeWidth = 3.2,
      );
    }

    final cursor = x(day);
    canvas.drawLine(Offset(cursor, 6), Offset(cursor, base), Paint()..color = c.muted);
    _dot(canvas, Offset(cursor, y(previous[day - 1])), 4, c.reference, 2);
    _dot(canvas, Offset(cursor, y(current[day - 1])), 6.5, c.spend, 2.5);

    _text(canvas, '1', const Offset(0, 182), 0);
    _text(canvas, '10', Offset(x(10), 182), .5);
    _text(canvas, '20', Offset(x(20), 182), .5);
    _text(canvas, '31 Des', Offset(size.width, 182), 1);
  }

  void _dot(Canvas canvas, Offset at, double r, Color color, double ring) {
    canvas.drawCircle(at, r + ring / 2, Paint()..color = c.card);
    canvas.drawCircle(at, r - ring / 2, Paint()..color = color);
  }

  /// [at] is a baseline point; [anchor] is 0 for start, .5 for middle, 1 for end.
  void _text(Canvas canvas, String text, Offset at, double anchor) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: AppType.text(11, color: c.muted),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final baseline = painter.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    painter.paint(canvas, at - Offset(painter.width * anchor, baseline));
    painter.dispose();
  }

  @override
  bool shouldRepaint(_PacePainter old) =>
      old.t != t ||
      old.day != day ||
      old.c != c ||
      old.current.last != current.last ||
      old.current.length != current.length;
}

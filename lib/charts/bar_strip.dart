import 'package:material_ui/material_ui.dart';

import '../core/motion.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import '../widgets/pressable.dart';

class Bar {
  const Bar(this.label, this.value, this.semantics);

  final String label;
  final int value;
  final String semantics;
}

/// Row of bars that grow once. The selected bar carries the full colour, the
/// rest a tint, so one figure is read at a time.
class BarStrip extends StatelessWidget {
  const BarStrip({
    super.key,
    required this.bars,
    required this.height,
    required this.barHeight,
    required this.color,
    required this.mutedColor,
    this.selected,
    this.onSelect,
    this.gap = 10,
    this.barWidth = double.infinity,
    this.labelSize = 12,
    this.replay,
    this.limit,
  });

  final List<Bar> bars;
  final double height;

  /// Height of the tallest bar.
  final double barHeight;
  final Color color;
  final Color mutedColor;
  final int? selected;
  final ValueChanged<int>? onSelect;
  final double gap;
  final double barWidth;
  final double labelSize;
  final Object? replay;

  /// Dashed line at this value, with its label.
  final (int, String)? limit;

  static const _labelGap = 8.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final top = [for (final b in bars) b.value, ?limit?.$1].fold(1, (a, b) => a > b ? a : b);
    final labelHeight = labelSize * 1.26;

    final strip = Reveal(
      replay: replay,
      duration: Motion.bars,
      builder: (context, t) => Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: gap,
        children: [
          for (final (i, bar) in bars.indexed)
            Expanded(
              child: _wrap(
                i,
                SizedBox(
                  height: height,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Transform.scale(
                        scaleY: stagger(t, i, bars.length),
                        alignment: Alignment.bottomCenter,
                        child: AnimatedContainer(
                          duration: Motion.of(context, Motion.quick),
                          constraints: BoxConstraints(maxWidth: barWidth),
                          width: double.infinity,
                          height: barHeight * bar.value / top,
                          decoration: BoxDecoration(
                            color: i == selected ? color : mutedColor,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                          ),
                        ),
                      ),
                      const SizedBox(height: _labelGap),
                      SizedBox(
                        height: labelHeight,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            bar.label,
                            maxLines: 1,
                            style: AppType.text(
                              labelSize,
                              weight: i == selected ? 700 : 500,
                              color: i == selected ? c.ink : c.muted,
                              height: 1.26,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    final line = limit;
    if (line == null) return strip;
    final y = labelHeight + _labelGap + barHeight * line.$1 / top;
    return Stack(
      children: [
        strip,
        Positioned(
          left: 0,
          right: 0,
          bottom: y,
          child: IgnorePointer(
            child: CustomPaint(size: const Size.fromHeight(1.5), painter: _DashPainter(c.muted)),
          ),
        ),
        Positioned(
          right: 0,
          bottom: y + 4,
          child: IgnorePointer(
            child: Text(line.$2, style: AppType.text(11, color: c.muted)),
          ),
        ),
      ],
    );
  }

  Widget _wrap(int i, Widget child) => onSelect == null
      ? Semantics(label: bars[i].semantics, excludeSemantics: true, child: child)
      : Pressable(label: bars[i].semantics, selected: i == selected, onTap: () => onSelect!(i), child: child);
}

class _DashPainter extends CustomPainter {
  _DashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    for (var x = 0.0; x < size.width; x += 7.5) {
      canvas.drawLine(Offset(x, .75), Offset((x + 4.5).clamp(0, size.width), .75), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../core/motion.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import '../widgets/pressable.dart';

typedef MonthFlow = ({String label, int income, int spend});

/// Income and spending side by side, month by month.
class FlowBars extends StatelessWidget {
  const FlowBars({super.key, required this.months, required this.selected, required this.onSelect});

  final List<MonthFlow> months;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final peak = months.fold(1, (a, m) => math.max(a, math.max(m.income, m.spend)));
    final perMillion = math.min(11.0, 140 / (peak / 1e6));

    Widget bar(int value, Color color, double grow) => Transform.scale(
      scaleY: grow,
      alignment: Alignment.bottomCenter,
      child: Container(
        width: 15,
        height: value / 1e6 * perMillion,
        decoration: BoxDecoration(
          color: color,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(5)),
        ),
      ),
    );

    return Reveal(
      builder: (context, t) => Row(
        spacing: 6,
        children: [
          for (final (i, m) in months.indexed)
            Expanded(
              child: Pressable(
                label: '${m.label}, masuk ${Fmt.millions(m.income)}, keluar ${Fmt.millions(m.spend)}',
                selected: i == selected,
                onTap: () => onSelect(i),
                child: SizedBox(
                  height: 166,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      AnimatedOpacity(
                        duration: Motion.of(context, Motion.quick),
                        opacity: i == selected ? 1 : .5,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          spacing: 2,
                          children: [
                            bar(m.income, c.primary, stagger(t, i, months.length)),
                            bar(m.spend, c.spend, stagger(t, i, months.length)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        m.label,
                        style: AppType.text(
                          12,
                          weight: i == selected ? 700 : 500,
                          color: i == selected ? c.ink : c.muted,
                          height: 1.26,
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
  }
}

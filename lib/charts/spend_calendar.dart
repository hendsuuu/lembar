import 'package:material_ui/material_ui.dart';

import '../core/clock.dart';
import '../core/format.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import '../widgets/pressable.dart';

/// Five steps from thrifty to pricey, as a share of the spending colour.
double _heat(int amount) => switch (amount) {
  0 => 0,
  < 100000 => .10,
  < 200000 => .24,
  < 300000 => .44,
  < 480000 => .68,
  _ => .94,
};

Color _heatColor(LembarColors c, int amount) => Color.lerp(c.spendSoft, c.spend, _heat(amount))!;

/// December as a grid, Monday first. Darker means more spent.
class SpendCalendar extends StatelessWidget {
  const SpendCalendar({super.key, required this.daily, required this.selected, required this.onSelect});

  /// Spending per day so far, in rupiah.
  final List<int> daily;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final lead = DemoClock.monthStart.weekday - 1;
    return Column(
      children: [
        ExcludeSemantics(
          child: Row(
            spacing: 4,
            children: [
              for (var w = 0; w < 7; w++)
                Expanded(
                  child: Text(
                    Fmt.weekdayShort(DateTime(2026, 12, 7 + w)),
                    textAlign: TextAlign.center,
                    style: AppType.text(11, color: c.muted),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        for (var row = 0; row < 5; row++) ...[
          if (row > 0) const SizedBox(height: 4),
          Row(
            spacing: 4,
            children: [for (var col = 0; col < 7; col++) Expanded(child: _cell(context, row * 7 + col - lead + 1))],
          ),
        ],
      ],
    );
  }

  Widget _cell(BuildContext context, int day) {
    if (day < 1 || day > DemoClock.monthEnd.day) return const SizedBox(height: 44);
    final c = context.colors;
    final ahead = day > daily.length;
    final amount = ahead ? 0 : daily[day - 1];
    return Pressable(
      label: '$day Des, ${ahead ? 'belum ada data' : Fmt.rupiah(amount)}',
      selected: day == selected,
      onTap: ahead ? null : () => onSelect(day),
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: ahead ? null : _heatColor(c, amount),
          borderRadius: BorderRadius.circular(9),
          boxShadow: day == selected
              ? [BoxShadow(color: c.primary, spreadRadius: 4), BoxShadow(color: c.card, spreadRadius: 2)]
              : null,
        ),
        child: Text(
          '$day',
          style: AppType.number(12, color: ahead ? c.muted : (_heat(amount) > .68 ? LembarColors.fir : c.ink)),
        ),
      ),
    );
  }
}

/// "Hemat" to "Boros" key for [SpendCalendar].
class HeatLegend extends StatelessWidget {
  const HeatLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final style = AppType.text(12, color: c.muted);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Text('Hemat', style: style),
        for (final v in const [50000, 150000, 250000, 400000, 600000])
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: _heatColor(c, v), borderRadius: BorderRadius.circular(4)),
          ),
        Text('Boros', style: style),
      ],
    );
  }
}

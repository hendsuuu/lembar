import 'package:material_ui/material_ui.dart';

import '../charts/bar_strip.dart';
import '../core/clock.dart';
import '../core/format.dart';
import '../data/models.dart';
import '../data/seed.dart';
import '../data/store.dart';
import '../icons/lembar_icon.dart';
import '../nav.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import '../widgets/pressable.dart';
import '../widgets/ui.dart';

/// Six months of one category, what it went to, and the latest entries.
class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key, required this.category});

  final Category category;

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  int _month = 5;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final store = context.store;
    final category = widget.category;
    final tint = category.color(c);
    final months = [for (final v in History.recentByCategory[category]!) v * 1000, store.spent(category: category)];
    final groups = store.groupsIn(category);
    final entries = store.entries.where((e) => e.category == category).take(4).toList();
    final peak = months.fold(category.budget, (a, b) => a > b ? a : b);

    return SubPage(
      title: category.label,
      children: [
        Panel(
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Muted(_month == 5 ? 'Desember, sampai tanggal ${DemoClock.today.day}' : Fmt.month(7 + _month)),
                        const SizedBox(height: 4),
                        Figure(Fmt.rupiah(months[_month]), size: 30),
                      ],
                    ),
                  ),
                  SealBadge(category.icon, color: tint, size: 52, solid: true),
                ],
              ),
              const SizedBox(height: 18),
              BarStrip(
                height: 156,
                barHeight: peak == category.budget ? 107 : 125,
                gap: 10,
                color: tint,
                mutedColor: Color.lerp(c.card, tint, .26)!,
                selected: _month,
                onSelect: (i) => setState(() => _month = i),
                limit: (category.budget, 'Batas ${Fmt.millions(category.budget)}'),
                bars: [
                  for (final (i, v) in months.indexed)
                    Bar(Fmt.monthShort(7 + i), v, '${Fmt.month(7 + i)}, ${Fmt.rupiah(v)}'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (groups.isNotEmpty)
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Heading('Paling banyak ${category == Category.food ? 'ke' : 'untuk'} ${_sentence(groups.first.name)}'),
                for (final (i, g) in groups.indexed) ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            style: AppType.text(14, weight: 600),
                            children: [
                              TextSpan(text: '${g.name}  '),
                              TextSpan(
                                text: '${g.count} kali',
                                style: AppType.text(14, color: c.muted),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Text(Fmt.number(g.amount), style: AppType.number(14)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Meter(
                    value: g.amount / groups.first.amount,
                    color: tint,
                    delay: Duration(milliseconds: 100 + 60 * i),
                  ),
                ],
              ],
            ),
          ),
        const SizedBox(height: 20),
        const Heading('Transaksi terakhir'),
        const SizedBox(height: 4),
        for (final e in entries)
          Pressable(
            onTap: () => context.openEntry(e),
            child: Container(
              constraints: const BoxConstraints(minHeight: 60),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: c.line)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppType.text(15, weight: 600),
                        ),
                        const SizedBox(height: 2),
                        Muted('${Fmt.relativeDay(e.at)} ${Fmt.time(e.at)}', size: 12),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(Fmt.signed(e.amount), style: AppType.number(15)),
                ],
              ),
            ),
          ),
      ],
    );
  }

  /// Lower-cases an ordinary word but leaves acronyms such as "KRL" alone.
  static String _sentence(String s) =>
      s.length > 1 && s[1] == s[1].toUpperCase() ? s : s[0].toLowerCase() + s.substring(1);
}

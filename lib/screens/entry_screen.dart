import 'package:material_ui/material_ui.dart';

import '../charts/bar_strip.dart';
import '../core/format.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../guilloche/guilloche.dart';
import '../guilloche/rosette.dart';
import '../icons/icons.dart';
import '../icons/lembar_icon.dart';
import '../nav.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import '../widgets/ui.dart';

/// One transaction as a receipt, with earlier visits to the same place.
class EntryScreen extends StatelessWidget {
  const EntryScreen({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    final entry = store.entry(id);
    if (entry == null) {
      return const SubPage(title: 'Detail transaksi', children: [Muted('Transaksi ini sudah tidak ada.', size: 14)]);
    }
    final visits = store.entries.where((e) => e.name == entry.name).toList().reversed.toList();
    return SubPage(
      title: 'Detail transaksi',
      trailing: IconButton44(
        LembarIcons.pencil,
        label: 'Ubah transaksi',
        onTap: () => context.openRecord(editing: entry),
      ),
      children: [
        _Receipt(entry),
        if (visits.length > 1) ...[const SizedBox(height: 12), _Visits(entry: entry, visits: visits)],
      ],
    );
  }
}

class _Receipt extends StatelessWidget {
  const _Receipt(this.entry);

  final Entry entry;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tint = entry.category.color(c);
    final at = entry.at;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: ColoredBox(
        color: c.card,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 190,
              child: LayoutBuilder(
                builder: (_, box) => RingTexture(
                  center: Offset(box.maxWidth / 2, 52),
                  strokeWidth: .6,
                  rings: [
                    (ringSpec(120, 20, 30, 5), tint.withValues(alpha: .22)),
                    (ringSpec(78, 14, 20, 5), tint.withValues(alpha: .22)),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
              child: Column(
                children: [
                  SealBadge(entry.badge, color: tint, size: 68, solid: true),
                  const SizedBox(height: 14),
                  Text(entry.name, textAlign: TextAlign.center, style: AppType.text(17, weight: 700)),
                  const SizedBox(height: 6),
                  Text(
                    Fmt.signed(entry.amount),
                    style: AppType.number(34, weight: 700, color: entry.isIncome ? c.primary : c.ink),
                  ),
                  const SizedBox(height: 24),
                  for (final (label, value) in [
                    ('Kategori', entry.category.label),
                    ('Dompet', entry.wallet.label),
                    ('Waktu', '${Fmt.dayMonth(at)} ${at.year}, ${Fmt.time(at)}'),
                    if (entry.note case final note?) ('Catatan', note),
                  ])
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(color: c.line)),
                      ),
                      child: Row(
                        children: [
                          Muted(label, size: 14),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(value, textAlign: TextAlign.end, style: AppType.text(14, weight: 600)),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Visits extends StatelessWidget {
  const _Visits({required this.entry, required this.visits});

  final Entry entry;

  /// Oldest first.
  final List<Entry> visits;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tint = entry.category.color(c);
    final total = visits.fold(0, (sum, e) => sum + e.amount.abs());
    final shown = visits.length > 6 ? visits.sublist(visits.length - 6) : visits;
    return Panel(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Heading('${visits.length} kali ${entry.category == Category.food ? 'ke sini ' : ''}bulan ini', size: 15),
          const SizedBox(height: 4),
          MutedWithFigure(
            before: 'Total',
            figure: Fmt.rupiah(total),
            after: ', rata-rata ${Fmt.number(total / visits.length)}',
          ),
          const SizedBox(height: 12),
          BarStrip(
            height: 84,
            barHeight: 56,
            gap: 8,
            labelSize: 11,
            barWidth: 60,
            color: tint,
            mutedColor: Color.lerp(c.card, tint, .26)!,
            selected: shown.indexWhere((e) => e.id == entry.id),
            bars: [
              for (final e in shown)
                Bar(Fmt.dayMonth(e.at), e.amount.abs(), '${Fmt.dayMonth(e.at)}, ${Fmt.rupiah(e.amount)}'),
            ],
          ),
        ],
      ),
    );
  }
}

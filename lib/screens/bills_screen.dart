import 'package:material_ui/material_ui.dart';

import '../core/clock.dart';
import '../core/format.dart';
import '../core/motion.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../icons/icons.dart';
import '../icons/lembar_icon.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import '../widgets/pressable.dart';
import '../widgets/toast.dart';
import '../widgets/ui.dart';

class BillsScreen extends StatelessWidget {
  const BillsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final store = context.store;
    final due = store.unpaidBills.fold(0, (sum, b) => sum + b.amount);
    return SubPage(
      title: 'Tagihan',
      trailing: IconButton44(
        LembarIcons.plus,
        label: 'Tambah tagihan',
        onTap: () => showNotInDemo(context, 'Tambah tagihan'),
      ),
      children: [
        Muted(due > 0 ? 'Belum dibayar sampai 31 Des' : 'Semua tagihan Desember lunas'),
        const SizedBox(height: 4),
        Figure(Fmt.rupiah(due), size: 32),
        const SizedBox(height: 18),
        const _DayStrip(),
        const SizedBox(height: 26),
        const Heading('Akan datang'),
        const SizedBox(height: 8),
        Panel(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(
            children: [
              for (final (i, b) in store.bills.indexed) ...[
                if (i > 0) Divider(height: 1, thickness: 1, color: c.line),
                _BillRow(b),
              ],
            ],
          ),
        ),
        const SizedBox(height: 26),
        const Heading('Sudah dibayar'),
        for (final e in store.settledBills)
          Container(
            constraints: const BoxConstraints(minHeight: 58),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.line)),
            ),
            child: Row(
              children: [
                Expanded(child: _NameAndDate(e.name, Fmt.dayMonth(e.at))),
                Text(Fmt.number(e.amount), style: AppType.number(15)),
              ],
            ),
          ),
      ],
    );
  }
}

/// Today to the end of the month, with due days marked.
class _DayStrip extends StatelessWidget {
  const _DayStrip();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final store = context.store;
    return Panel(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      child: Row(
        children: [
          for (var i = 0; i <= DemoClock.daysLeftInMonth; i++)
            Expanded(
              child: () {
                final day = DemoClock.today.add(Duration(days: i));
                final bills = store.bills.where((b) => b.due.isSameDay(day));
                final waiting = bills.any((b) => !store.isPaid(b));
                final (background, ink) = switch ((bills.isNotEmpty, waiting)) {
                  (true, true) => (LembarColors.warning, LembarColors.fir),
                  (true, false) => (c.soft, c.primary),
                  _ when i == 0 => (c.primary, c.onPrimary),
                  _ => (c.card, c.ink),
                };
                return Semantics(
                  label:
                      '${Fmt.weekday(day)} ${day.day}${i == 0 ? ', hari ini' : ''}'
                      '${waiting
                          ? ', ada tagihan'
                          : bills.isNotEmpty
                          ? ', lunas'
                          : ''}',
                  excludeSemantics: true,
                  child: Column(
                    children: [
                      Text(
                        Fmt.weekdayShort(day),
                        maxLines: 1,
                        textScaler: TextScaler.noScaling,
                        style: AppType.text(11, color: c.muted),
                      ),
                      const SizedBox(height: 6),
                      AnimatedContainer(
                        duration: Motion.of(context, const Duration(milliseconds: 250)),
                        width: 30,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: background, shape: BoxShape.circle),
                        child: Text(
                          '${day.day}',
                          textScaler: TextScaler.noScaling,
                          style: AppType.number(13, color: ink),
                        ),
                      ),
                    ],
                  ),
                );
              }(),
            ),
        ],
      ),
    );
  }
}

class _BillRow extends StatelessWidget {
  const _BillRow(this.bill);

  final Bill bill;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final paid = context.store.isPaid(bill);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 68),
      child: Row(
        children: [
          Expanded(
            child: _NameAndDate(
              bill.name,
              '${Fmt.weekday(bill.due)} ${Fmt.dayMonth(bill.due)}${bill.automatic ? ', otomatis' : ''}',
              struck: paid,
            ),
          ),
          const SizedBox(width: 12),
          Text(Fmt.number(bill.amount), style: AppType.number(15)),
          const SizedBox(width: 4),
          Transform.translate(
            offset: const Offset(8, 0),
            child: Pressable(
              label: 'Tandai ${bill.name} lunas',
              toggled: paid,
              onTap: () {
                context.readStore.toggleBill(bill);
                showToast(
                  context,
                  paid ? '${bill.name} belum dibayar lagi' : '${bill.name} lunas, ${Fmt.rupiah(bill.amount)} dicatat',
                );
              },
              child: SizedBox.square(
                dimension: 44,
                child: Center(
                  child: AnimatedContainer(
                    duration: Motion.of(context, Motion.quick),
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: paid ? c.primary : c.primary.withValues(alpha: 0),
                      shape: BoxShape.circle,
                      border: Border.all(color: paid ? c.primary : c.muted, width: 2),
                    ),
                    child: paid ? LembarIcon(LembarIcons.check, size: 15, lineWidth: 3, color: c.onPrimary) : null,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NameAndDate extends StatelessWidget {
  const _NameAndDate(this.name, this.date, {this.struck = false});

  final String name;
  final String date;
  final bool struck;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(name, style: AppType.text(15, weight: 600).copyWith(decoration: struck ? TextDecoration.lineThrough : null)),
      const SizedBox(height: 2),
      Muted(date, size: 12),
    ],
  );
}

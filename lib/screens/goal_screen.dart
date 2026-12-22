import 'package:material_ui/material_ui.dart';

import '../core/clock.dart';
import '../core/format.dart';
import '../core/motion.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../guilloche/guilloche.dart';
import '../guilloche/rosette.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import '../widgets/toast.dart';
import '../widgets/ui.dart';

/// A goal as one large rosette. Every deposit inks more of its lines.
class GoalScreen extends StatefulWidget {
  const GoalScreen({super.key, required this.id});

  final String id;

  @override
  State<GoalScreen> createState() => _GoalScreenState();
}

class _GoalScreenState extends State<GoalScreen> {
  late int _monthly = context.readStore.goal(widget.id).monthly;

  /// The month the goal fills up at the chosen pace, starting next month.
  static String _doneBy(Goal goal, int monthly) {
    if (goal.isFull) return 'Sudah penuh';
    final months = (goal.remaining / monthly).ceil();
    final done = DateTime(DemoClock.today.year, DemoClock.today.month + months - 1);
    return '${Fmt.month(done.month)} ${done.year}';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final store = context.store;
    final goal = store.goal(widget.id);
    final amount = goal.isFull ? 0 : (_monthly < goal.remaining ? _monthly : goal.remaining);
    final short = !store.canSpend(Wallet.main, amount);
    final step = goal.monthly ~/ 6;

    return SubPage(
      title: goal.name,
      top: 0,
      footer: Container(
        padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset(context, 28)),
        decoration: BoxDecoration(
          color: c.card,
          border: Border(top: BorderSide(color: c.line)),
        ),
        child: PrimaryButton(
          goal.isFull
              ? 'Target tercapai'
              : short
              ? 'Saldo Rekening utama tidak cukup'
              : 'Tambah setoran',
          onTap: goal.isFull || short
              ? null
              : () {
                  context.readStore.deposit(goal.id, amount);
                  showToast(context, 'Setoran ${Fmt.rupiah(amount)} dicatat');
                },
        ),
      ),
      children: [
        Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Semantics(
              label: 'Target terisi ${(goal.progress * 100).round()} persen',
              excludeSemantics: true,
              child: Reveal(
                duration: const Duration(milliseconds: 1640),
                builder: (_, t) => TweenAnimationBuilder<double>(
                  tween: Tween(end: goal.progress),
                  duration: Motion.of(context, const Duration(milliseconds: 1100)),
                  curve: Curves.easeInOutCubic,
                  builder: (_, filled, _) => Rosette(
                    size: 330,
                    rings: [
                      (ringSpec(140, 14, 36), c.primary),
                      (ringSpec(108, 15, 24), c.bills),
                      (ringSpec(77, 13, 16), c.shopping),
                    ],
                    baseColor: c.reference,
                    progress: (ring) =>
                        filled * Curves.easeInOutCubic.transform(((t * 1.64 - ring * .12) / 1.4).clamp(0, 1)),
                    child: Text('${(filled * 100).round()}%', style: AppType.number(40, weight: 700, height: 1)),
                  ),
                ),
              ),
            ),
          ),
        ),
        Center(child: Figure(Fmt.rupiah(goal.saved), size: 26)),
        const SizedBox(height: 4),
        Muted(
          goal.isFull
              ? 'dari ${Fmt.number(goal.target)}, sudah terkumpul semua'
              : 'dari ${Fmt.number(goal.target)}, kurang ${Fmt.number(goal.remaining)}',
          size: 14,
          align: TextAlign.center,
        ),
        const SizedBox(height: 22),
        Panel(
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Muted('Setoran per bulan'),
                        const SizedBox(height: 4),
                        Figure(Fmt.rupiah(_monthly), size: 20),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Muted('Tercapai'),
                      const SizedBox(height: 4),
                      Text(_doneBy(goal, _monthly), style: AppType.text(17, weight: 700)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 44,
                child: Slider(
                  value: _monthly.toDouble(),
                  min: step * 2,
                  max: step * 12,
                  divisions: 10,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  semanticFormatterCallback: Fmt.rupiah,
                  onChanged: goal.isFull ? null : (v) => setState(() => _monthly = v.round()),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Heading('Riwayat setoran'),
        const SizedBox(height: 4),
        for (final d in goal.deposits)
          Container(
            constraints: const BoxConstraints(minHeight: 54),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.line)),
            ),
            child: Row(
              children: [
                Expanded(child: Text(Fmt.dayMonthLong(d.at), style: AppType.text(14))),
                Text(Fmt.signed(d.amount), style: AppType.number(14)),
              ],
            ),
          ),
      ],
    );
  }
}

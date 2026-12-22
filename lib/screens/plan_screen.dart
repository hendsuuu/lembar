import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../core/motion.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../guilloche/guilloche.dart';
import '../guilloche/rosette.dart';
import '../icons/icons.dart';
import '../icons/lembar_icon.dart';
import '../nav.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import '../widgets/pressable.dart';
import '../widgets/toast.dart';
import '../widgets/ui.dart';

class PlanScreen extends StatefulWidget {
  const PlanScreen({super.key, this.showGoals = false});

  final bool showGoals;

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  late bool _goals = widget.showGoals;

  @override
  Widget build(BuildContext context) => TabPage(
    title: 'Rencana',
    action: Pressable(
      onTap: context.openBills,
      child: SizedBox(
        height: 44,
        child: Row(
          children: [
            const LembarIcon(LembarIcons.receipt, size: 19),
            const SizedBox(width: 6),
            Text('Tagihan', style: AppType.text(14, weight: 600)),
          ],
        ),
      ),
    ),
    controls: Segmented(
      options: const [(false, 'Anggaran'), (true, 'Target')],
      value: _goals,
      onChanged: (v) => setState(() => _goals = v),
    ),
    body: SingleChildScrollView(
      key: ValueKey(_goals),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: _goals ? const _Goals() : const _Budgets(),
    ),
  );
}

class _Budgets extends StatelessWidget {
  const _Budgets();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final store = context.store;
    final left = store.budgetLeft;
    final spent = {for (final k in Category.spending) k: store.spent(category: k)};
    return Column(
      children: [
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Muted(left < 0 ? 'Anggaran Desember lewat' : 'Sisa anggaran Desember'),
              const SizedBox(height: 4),
              Figure(Fmt.rupiah(left), size: 32, color: left < 0 ? c.danger : null),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: ColoredBox(
                  color: c.soft,
                  child: Reveal(
                    builder: (_, t) => CustomPaint(
                      size: const Size(double.infinity, 14),
                      painter: _SharePainter([
                        for (final k in Category.spending) (spent[k]! / store.budgetTotal, k.color(c)),
                      ], t),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Muted('Terpakai ${Fmt.number(store.spent())}', size: 12)),
                  Muted('dari ${Fmt.number(store.budgetTotal)}', size: 12),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Panel(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
          child: Column(
            children: [
              for (final (i, k) in Category.spending.indexed) ...[
                if (i > 0) Divider(height: 1, thickness: 1, color: c.line),
                _BudgetRow(category: k, spent: spent[k]!, order: i),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _BudgetRow extends StatelessWidget {
  const _BudgetRow({required this.category, required this.spent, required this.order});

  final Category category;
  final int spent;
  final int order;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tint = category.color(c);
    final left = category.budget - spent;
    return Pressable(
      onTap: () => context.openCategory(category),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SealBadge(category.icon, color: tint, size: 40),
                const SizedBox(width: 12),
                Expanded(child: Text(category.label, style: AppType.text(15, weight: 600))),
                if (left < 0)
                  Container(
                    height: 26,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(color: LembarColors.warning, borderRadius: BorderRadius.circular(13)),
                    child: Row(
                      children: [
                        const LembarIcon(
                          LembarIcons.alert,
                          size: 16,
                          lineWidth: 2,
                          color: LembarColors.fir,
                          knockout: LembarColors.warning,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Lewat ${Fmt.number(left)}',
                          style: AppType.text(12, weight: 700, color: LembarColors.fir),
                        ),
                      ],
                    ),
                  )
                else
                  MutedWithFigure(before: 'Sisa', figure: Fmt.number(left)),
              ],
            ),
            const SizedBox(height: 12),
            Meter(
              value: spent / category.budget,
              color: tint,
              hatched: left < 0,
              delay: Duration(milliseconds: 50 * order),
            ),
            const SizedBox(height: 7),
            Text(
              '${Fmt.number(spent)} dari ${Fmt.number(category.budget)}',
              style: AppType.number(12, weight: 500, color: c.muted),
            ),
          ],
        ),
      ),
    );
  }
}

/// Category shares side by side with small gaps.
class _SharePainter extends CustomPainter {
  _SharePainter(this.shares, this.t);

  final List<(double, Color)> shares;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    var x = 0.0;
    for (final (i, (share, color)) in shares.indexed) {
      final width = share * size.width;
      canvas.drawRect(Rect.fromLTWH(x, 0, width * stagger(t, i, shares.length), size.height), Paint()..color = color);
      x += width + 2;
    }
  }

  @override
  bool shouldRepaint(_SharePainter old) => old.t != t || old.shares != shares;
}

class _Goals extends StatelessWidget {
  const _Goals();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final store = context.store;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Muted('Terkumpul untuk ${store.goals.length} target'),
        const SizedBox(height: 4),
        Figure(Fmt.rupiah(store.goalsTotal), size: 32),
        const SizedBox(height: 18),
        for (final g in store.goals) ...[_GoalCard(g), const SizedBox(height: 12)],
        Pressable(
          onTap: () => showNotInDemo(context, 'Buat target baru'),
          child: CustomPaint(
            painter: _DashedPill(c.reference),
            child: SizedBox(
              height: 56,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const LembarIcon(LembarIcons.plus, size: 18, lineWidth: 2.2),
                  const SizedBox(width: 8),
                  Text('Buat target baru', style: AppType.text(14, weight: 700)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard(this.goal);

  final Goal goal;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final percent = (goal.progress * 100).round();
    return Pressable(
      label: '${goal.name}, terisi $percent persen, ${Fmt.rupiah(goal.saved)} ${goal.caption}',
      onTap: () => context.openGoal(goal.id),
      child: Panel(
        padding: const EdgeInsets.fromLTRB(12, 14, 16, 14),
        child: Row(
          children: [
            Reveal(
              delay: const Duration(milliseconds: 100),
              duration: const Duration(milliseconds: 1000),
              curve: Curves.easeInOutCubic,
              builder: (_, t) => Rosette(
                size: 104,
                rings: [(ringSpec(39, goal.amplitude * .9, goal.petals, 5), goal.tint.color(c))],
                baseColor: c.reference,
                strokeWidth: 1.2,
                progress: (_) => goal.progress * t,
                child: Text('$percent%', style: AppType.number(17, weight: 700)),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(goal.name, style: AppType.text(16, weight: 700)),
                  Text(Fmt.rupiah(goal.saved), style: AppType.number(14)),
                  Muted(goal.caption, size: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedPill extends CustomPainter {
  _DashedPill(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Path()
      ..addRRect(RRect.fromRectAndRadius((Offset.zero & size).deflate(.75), Radius.circular(size.height / 2)));
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = color;
    for (final m in outline.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 8) {
        canvas.drawPath(m.extractPath(d, d + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedPill old) => old.color != color;
}

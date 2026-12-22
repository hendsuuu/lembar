import 'package:material_ui/material_ui.dart';

import '../core/motion.dart';
import '../icons/icon_spec.dart';
import '../icons/icons.dart';
import '../icons/lembar_icon.dart';
import '../icons/svg_path.dart';
import '../nav.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import '../widgets/pressable.dart';
import '../widgets/ui.dart';
import 'analytics_screen.dart';
import 'home_screen.dart';
import 'plan_screen.dart';
import 'transactions_screen.dart';

/// The four tabs and the bottom menu.
class Shell extends StatelessWidget {
  const Shell({super.key});

  @override
  Widget build(BuildContext context) {
    final tab = TabScope.watch(context);
    return PopScope(
      canPop: tab == AppTab.home,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) context.goTab(AppTab.home);
      },
      child: Scaffold(
        body: AnimatedSwitcher(
          duration: Motion.of(context, Motion.page),
          reverseDuration: Duration.zero,
          child: KeyedSubtree(
            key: ValueKey(tab),
            child: switch (tab) {
              AppTab.home => const HomeScreen(),
              AppTab.transactions => const TransactionsScreen(),
              AppTab.analytics => const AnalyticsScreen(),
              AppTab.plan => const PlanScreen(),
            },
          ),
        ),
        bottomNavigationBar: _BottomMenu(tab),
      ),
    );
  }
}

class _BottomMenu extends StatelessWidget {
  const _BottomMenu(this.tab);

  final AppTab tab;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget item(AppTab id, String label, IconSpec icon) {
      final on = id == tab;
      return Expanded(
        child: Pressable(
          selected: on,
          onTap: () => context.goTab(id),
          child: SizedBox(
            height: 56,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                LembarIcon(icon, size: 26, color: on ? c.primary : c.muted, back: on ? LembarColors.gold : null),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  textScaler: TextScaler.noScaling,
                  style: AppType.text(11, weight: on ? 700 : 500, color: on ? c.primary : c.muted),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: EdgeInsets.fromLTRB(10, 8, 10, bottomInset(context, 20)),
      decoration: BoxDecoration(
        color: c.card,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: Row(
        children: [
          item(AppTab.home, 'Beranda', LembarIcons.home),
          item(AppTab.transactions, 'Transaksi', LembarIcons.transactions),
          Expanded(
            child: Center(
              heightFactor: 1,
              child: Pressable(
                label: 'Catat transaksi',
                onTap: () => context.openRecord(),
                child: CustomPaint(size: const Size.square(60), painter: _AddPainter(c.primary, c.onPrimary)),
              ),
            ),
          ),
          item(AppTab.analytics, 'Analitik', LembarIcons.analytics),
          item(AppTab.plan, 'Rencana', LembarIcons.plan),
        ],
      ),
    );
  }
}

/// Seal with a plus, the same shape transactions carry.
class _AddPainter extends CustomPainter {
  _AddPainter(this.seal, this.plus);

  final Color seal;
  final Color plus;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 44);
    canvas.drawPath(svgPath(sealPath), Paint()..color = seal);
    final paint = Paint()
      ..color = plus
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(22, 15), const Offset(22, 29), paint);
    canvas.drawLine(const Offset(15, 22), const Offset(29, 22), paint);
  }

  @override
  bool shouldRepaint(_AddPainter old) => old.seal != seal || old.plus != plus;
}

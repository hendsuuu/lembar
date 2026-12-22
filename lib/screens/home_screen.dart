import 'package:material_ui/material_ui.dart';

import '../charts/bar_strip.dart';
import '../core/clock.dart';
import '../core/format.dart';
import '../core/motion.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../guilloche/guilloche.dart';
import '../guilloche/rosette.dart';
import '../icons/icon_spec.dart';
import '../icons/icons.dart';
import '../icons/lembar_icon.dart';
import '../nav.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import '../widgets/pressable.dart';
import '../widgets/ui.dart';
import '../widgets/wallet_skin.dart';

const _heroHeight = 424.0;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scrolled = ValueNotifier<double>(0);

  @override
  void dispose() {
    _scrolled.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification scroll) {
    if (scroll.depth == 0) _scrolled.value = scroll.metrics.pixels;
    return false;
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: SingleChildScrollView(
          child: Stack(
            children: [
              const Positioned(left: 0, right: 0, top: 0, height: _heroHeight, child: _HeroField()),
              Padding(
                padding: EdgeInsets.fromLTRB(20, topInset(context, 52), 20, 28),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Greeting(),
                    SizedBox(height: 14),
                    _Balance(),
                    SizedBox(height: 20),
                    _WalletStack(),
                    SizedBox(height: 20),
                    _QuickActions(),
                    SizedBox(height: 24),
                    _SafeToSpend(),
                    SizedBox(height: 12),
                    _WeekSpend(),
                    SizedBox(height: 24),
                    _Latest(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      Positioned(left: 0, right: 0, top: 0, child: _StatusBarBacking(_scrolled)),
    ],
  );
}

/// Keeps the phone's clock and battery readable while the page scrolls behind
/// them: green as long as the hero is up there, then the page colour.
class _StatusBarBacking extends StatelessWidget {
  const _StatusBarBacking(this.scrolled);

  final ValueNotifier<double> scrolled;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final height = MediaQuery.paddingOf(context).top;
    return IgnorePointer(
      child: ValueListenableBuilder(
        valueListenable: scrolled,
        builder: (context, offset, _) {
          final pastHero = ((offset + height - _heroHeight + 56) / 56).clamp(0.0, 1.0);
          return Container(
            height: height,
            color: Color.lerp(c.hero, c.background, pastHero)!.withValues(alpha: (offset / 24).clamp(0.0, 1.0)),
          );
        },
      ),
    );
  }
}

class _HeroField extends StatelessWidget {
  const _HeroField();

  @override
  Widget build(BuildContext context) {
    final lines = Colors.white.withValues(alpha: .36);
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      child: ColoredBox(
        color: context.colors.hero,
        child: RingTexture(
          center: const Offset(38, 74),
          strokeWidth: .8,
          rings: [
            (ringSpec(150, 16, 36, 5), lines),
            (ringSpec(108, 18, 24, 5), lines),
            (ringSpec(64, 15, 14, 5), lines),
          ],
        ),
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting();

  static String get _partOfDay => switch (DemoClock.now.hour) {
    < 11 => 'Pagi',
    < 15 => 'Siang',
    < 18 => 'Sore',
    _ => 'Malam',
  };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final unread = context.store.unreadNotices;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Pressable(
          label: 'Profil Raka',
          onTap: context.openProfile,
          child: SizedBox(
            height: 44,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: c.card,
                  child: Text('RP', style: AppType.text(14, weight: 700, color: c.primary)),
                ),
                const SizedBox(width: 10),
                Text('$_partOfDay, Raka', style: AppType.text(15, weight: 600, color: c.onHero)),
              ],
            ),
          ),
        ),
        Pressable(
          label: unread == 0 ? 'Notifikasi' : 'Notifikasi, $unread belum dibaca',
          onTap: context.openNotices,
          child: SizedBox.square(
            dimension: 44,
            child: Stack(
              alignment: Alignment.center,
              children: [
                LembarIcon(LembarIcons.bell, size: 24, color: c.onHero, knockout: c.hero),
                if (unread > 0)
                  Positioned(
                    top: 8,
                    right: 9,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: c.food,
                        shape: BoxShape.circle,
                        border: Border.all(color: c.hero, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Balance extends StatelessWidget {
  const _Balance();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final store = context.store;
    final saved = store.savedThisMonth;
    Widget amount(String text) => HeroAmount(text, size: 38, prefixSize: 19, lift: 11, color: c.onHero);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Total saldo', style: AppType.text(14, weight: 600, color: c.onHeroMuted)),
            const SizedBox(width: 4),
            Pressable(
              label: 'Sembunyikan saldo',
              toggled: store.balancesHidden,
              onTap: context.readStore.toggleBalances,
              child: SizedBox(
                width: 44,
                height: 32,
                child: Center(
                  child: LembarIcon(LembarIcons.eye, size: 21, color: c.onHeroMuted, knockout: c.hero),
                ),
              ),
            ),
          ],
        ),
        store.balancesHidden ? amount('••••••••') : CountTo(store.total, builder: (value) => amount(Fmt.number(value))),
        const SizedBox(height: 8),
        Text.rich(
          TextSpan(
            style: AppType.text(13, weight: 500, color: c.onHeroMuted),
            children: [
              TextSpan(text: saved >= 0 ? 'Bulan ini bertambah ' : 'Bulan ini berkurang '),
              TextSpan(
                text: store.balancesHidden ? '••••••' : Fmt.rupiah(saved),
                style: AppType.number(13, weight: 700, color: c.onHero),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Four overlapping notes. Tapping one brings it to the front; tapping the
/// front one opens the wallets.
class _WalletStack extends StatefulWidget {
  const _WalletStack();

  @override
  State<_WalletStack> createState() => _WalletStackState();
}

class _WalletStackState extends State<_WalletStack> {
  List<Wallet> _order = const [Wallet.savings, Wallet.digital, Wallet.cash, Wallet.main];

  void _tap(Wallet wallet) {
    if (_order.last == wallet) return context.openWallets();
    setState(() => _order = [..._order.where((w) => w != wallet), wallet]);
  }

  static String _caption(LembarStore store, Wallet wallet) => switch (wallet) {
    Wallet.main => 'Masuk ${Fmt.number(store.incomeThisMonth(wallet: wallet))} bulan ini',
    Wallet.cash => 'Terakhir dicocokkan 20 Des',
    Wallet.digital =>
      'Dipakai ${store.entries.where((e) => e.wallet == wallet && !e.at.isBefore(LembarStore.weekStart)).length} kali minggu ini',
    Wallet.savings => 'Untuk ${store.goals.length} target',
  };

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    final hidden = store.balancesHidden;
    return SizedBox(
      height: 312,
      child: Stack(
        children: [
          for (final (i, wallet) in _order.indexed)
            AnimatedPositioned(
              key: ValueKey(wallet),
              duration: Motion.of(context, const Duration(milliseconds: 500)),
              curve: Motion.stack,
              left: 0,
              right: 0,
              top: i * 46,
              child: Pressable(
                label:
                    '${wallet.label}, saldo ${hidden ? 'disembunyikan' : Fmt.rupiah(store.balance(wallet))}'
                    '${i == 3 ? ', buka dompet' : ', bawa ke depan'}',
                onTap: () => _tap(wallet),
                child: _WalletNote(
                  wallet: wallet,
                  amount: hidden ? '••••••' : Fmt.number(store.balance(wallet)),
                  caption: _caption(store, wallet),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _WalletNote extends StatelessWidget {
  const _WalletNote({required this.wallet, required this.amount, required this.caption});

  final Wallet wallet;
  final String amount;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final skin = WalletSkin.of(wallet);
    return WalletSheet(
      wallet: wallet,
      height: 174,
      lifted: true,
      texture: skin.stackTexture,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 46,
              child: Row(
                children: [
                  Expanded(
                    child: Text(wallet.label, style: AppType.text(14, weight: 600, color: skin.ink)),
                  ),
                  Transform.translate(
                    offset: const Offset(8, 0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(color: skin.base, borderRadius: BorderRadius.circular(8)),
                      child: Text(amount, style: AppType.number(15, weight: 700, color: skin.ink)),
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Text(wallet.serial, style: AppType.number(13, weight: 500, spacing: 1.04, color: skin.ink)),
            const SizedBox(height: 3),
            Text(caption, style: AppType.text(12, color: skin.ink)),
          ],
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget action(String label, IconSpec icon, VoidCallback onTap) => Expanded(
      child: Pressable(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: c.card, shape: BoxShape.circle),
              child: LembarIcon(icon, size: 22, color: c.primary),
            ),
            const SizedBox(height: 8),
            Text(label, maxLines: 1, style: AppType.text(12, weight: 500)),
          ],
        ),
      ),
    );
    return Row(
      spacing: 8,
      children: [
        action('Pindah dana', LembarIcons.swap, context.openWallets),
        action('Scan struk', LembarIcons.scan, context.openRecord),
        action('Tagihan', LembarIcons.receipt, context.openBills),
        action('Target', LembarIcons.flag, () => context.openGoal(context.readStore.goals.first.id)),
      ],
    );
  }
}

class _SafeToSpend extends StatelessWidget {
  const _SafeToSpend();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final store = context.store;
    final used = store.spent() / store.budgetTotal;
    final left = store.budgetLeft;
    return Pressable(
      onTap: () => context.goTab(AppTab.plan),
      child: Panel(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Muted('Aman belanja per hari'),
                      const SizedBox(height: 4),
                      Figure(Fmt.rupiah(store.safePerDay), size: 24),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Muted(
                  'sampai ${Fmt.dayMonth(DemoClock.monthEnd)}\n${DemoClock.daysLeftInMonth} hari lagi',
                  size: 12,
                  height: 1.45,
                  align: TextAlign.end,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Meter(
              value: used,
              color: left < 0 ? c.danger : c.primary,
              hatched: left < 0,
              delay: const Duration(milliseconds: 200),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Muted('Terpakai ${(used * 100).round()}% dari anggaran', size: 12)),
                const SizedBox(width: 12),
                Text(
                  '${left < 0 ? 'Lewat' : 'Sisa'} ${Fmt.number(left)}',
                  style: AppType.number(12, weight: 500, color: c.muted),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekSpend extends StatefulWidget {
  const _WeekSpend();

  @override
  State<_WeekSpend> createState() => _WeekSpendState();
}

class _WeekSpendState extends State<_WeekSpend> {
  int _day = 6;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final store = context.store;
    final days = [for (var i = 0; i < 7; i++) LembarStore.weekStart.add(Duration(days: i))];
    final spent = [for (final d in days) store.spentOn(d)];
    final picked = days[_day];
    return Panel(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 20,
            child: OverflowBox(
              maxHeight: 44,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Flexible(child: Muted('Keluar, 7 hari terakhir', weight: 500)),
                  TextLink('Analitik', arrow: true, onTap: () => context.goTab(AppTab.analytics)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Figure(Fmt.rupiah(spent[_day]), size: 24),
          const SizedBox(height: 2),
          Muted(_day == 6 ? 'Hari ini, ${Fmt.dayMonth(picked)}' : Fmt.dayMonth(picked), size: 12),
          const SizedBox(height: 14),
          BarStrip(
            height: 118,
            barHeight: 88,
            barWidth: 24,
            gap: 6,
            color: c.spend,
            mutedColor: c.spendMuted,
            selected: _day,
            onSelect: (i) => setState(() => _day = i),
            bars: [
              for (final (i, d) in days.indexed)
                Bar(Fmt.weekdayShort(d), spent[i], '${Fmt.dayMonth(d)}, ${Fmt.rupiah(spent[i])}'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Latest extends StatelessWidget {
  const _Latest();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Heading('Terbaru'),
          TextLink('Lihat semua', onTap: () => context.goTab(AppTab.transactions)),
        ],
      ),
      for (final e in context.store.entries.take(4))
        EntryTile(
          e,
          badgeSize: 46,
          padding: 10,
          caption: '${Fmt.relativeDay(e.at)} ${Fmt.time(e.at)}, ${e.wallet.label}',
          onTap: () => context.openEntry(e),
        ),
    ],
  );
}

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../charts/bar_strip.dart';
import '../charts/donut_chart.dart';
import '../charts/flow_bars.dart';
import '../charts/pace_chart.dart';
import '../charts/spend_calendar.dart';
import '../core/clock.dart';
import '../core/format.dart';
import '../core/motion.dart';
import '../data/models.dart';
import '../data/seed.dart';
import '../data/store.dart';
import '../icons/icons.dart';
import '../icons/lembar_icon.dart';
import '../nav.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import '../widgets/pressable.dart';
import '../widgets/toast.dart';
import '../widgets/ui.dart';

Future<void> copyCsv(BuildContext context) async {
  final store = context.readStore;
  await Clipboard.setData(ClipboardData(text: store.csv));
  if (context.mounted) showToast(context, '${store.entries.length} transaksi disalin sebagai CSV');
}

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  Span _span = Span.month;

  @override
  Widget build(BuildContext context) => TabPage(
    title: 'Analitik',
    action: Transform.translate(
      offset: const Offset(10, 0),
      child: IconButton44(LembarIcons.download, label: 'Salin laporan CSV', onTap: () => copyCsv(context)),
    ),
    controls: Segmented(
      options: const [(Span.week, 'Minggu'), (Span.month, 'Bulan'), (Span.year, 'Tahun')],
      value: _span,
      onChanged: (v) => setState(() => _span = v),
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: Column(
        spacing: 12,
        children: [
          _SpendCard(key: ValueKey(('spend', _span)), span: _span),
          _WhereCard(key: ValueKey(('where', _span)), span: _span),
          const _FlowCard(),
          const _CalendarCard(),
        ],
      ),
    ),
  );
}

/// How much went out, against the stretch before.
class _SpendCard extends StatefulWidget {
  const _SpendCard({super.key, required this.span});

  final Span span;

  @override
  State<_SpendCard> createState() => _SpendCardState();
}

class _SpendCardState extends State<_SpendCard> {
  int _day = DemoClock.today.day;
  int? _bar;

  static List<int> _running(Iterable<int> daily) {
    var sum = 0;
    return [for (final v in daily) sum += v];
  }

  List<Bar> _bars(LembarStore store) => switch (widget.span) {
    Span.month => const [],
    Span.week => [
      for (var i = 0; i < 7; i++)
        () {
          final d = LembarStore.weekStart.add(Duration(days: i));
          final v = store.spentOn(d);
          return Bar(Fmt.weekdayShort(d), v, '${Fmt.weekday(d)}, ${Fmt.rupiah(v)}');
        }(),
    ],
    Span.year => [
      for (final (i, v) in [...History.monthlySpend.map((v) => v * 1000), store.spent()].indexed)
        Bar(Fmt.month(i + 1)[0], v, '${Fmt.month(i + 1)}, ${Fmt.rupiah(v)}'),
    ],
  };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final store = context.store;
    final total = store.spentIn(widget.span), before = store.spentBefore(widget.span);
    final today = DemoClock.today.day;
    final current = _running(store.dailySpend);
    final previous = _running(History.november.map((v) => v * 1000));
    final bars = _bars(store);

    var title = switch (widget.span) {
      Span.week => 'Keluar, ${LembarStore.weekStart.day} sampai $today Des',
      Span.month => 'Keluar, 1 sampai $today Des',
      Span.year => 'Keluar sepanjang 2026',
    };
    final reference = switch (widget.span) {
      Span.week => 'minggu sebelumnya',
      Span.month => '1 sampai $today Nov',
      Span.year => 'tahun 2025',
    };
    var amount = total;
    var worse = total > before;
    var note = '${worse ? 'Naik' : 'Turun'} ${Fmt.decimal((total - before).abs() / before * 100)}% dari $reference';
    var showArrow = true;

    if (widget.span == Span.month && _day != today) {
      final gap = previous[_day - 1] - current[_day - 1];
      title = 'Sampai $_day Des';
      amount = current[_day - 1];
      worse = gap < 0;
      note = '${Fmt.rupiah(gap)} lebih ${worse ? 'boros' : 'hemat'} dari Nov';
    } else if (_bar case final i?) {
      title = 'Keluar, ${bars[i].semantics.split(',').first}';
      amount = bars[i].value;
      note = '${Fmt.decimal(amount / math.max(1, total) * 100)}% dari total';
      showArrow = false;
    }
    final noteColor = !showArrow ? c.muted : (worse ? c.danger : c.primary);

    return Panel(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Muted(title),
          const SizedBox(height: 4),
          Reveal(
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (_, t) => Figure(Fmt.rupiah(amount * (.85 + .15 * t)), size: 32),
          ),
          const SizedBox(height: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 20),
            child: Row(
              children: [
                if (showArrow) ...[
                  Transform.flip(
                    flipY: worse,
                    child: LembarIcon(LembarIcons.arrowDown, size: 16, lineWidth: 2.2, color: noteColor),
                  ),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(note, style: AppType.text(13, weight: 700, color: noteColor)),
                ),
              ],
            ),
          ),
          if (widget.span == Span.month) ...[
            const SizedBox(height: 14),
            PaceChart(
              current: current,
              previous: previous,
              day: _day,
              onDay: (d) {
                if (mounted && d != _day) setState(() => _day = d);
              },
            ),
            const SizedBox(height: 10),
            Row(
              spacing: 18,
              children: [
                _Key('Desember', color: c.spend, line: true),
                _Key('November', color: c.reference, line: true, dotted: true),
              ],
            ),
          ] else ...[
            const SizedBox(height: 18),
            BarStrip(
              bars: bars,
              height: 186,
              barHeight: 152,
              barWidth: 30,
              gap: widget.span == Span.year ? 5 : 10,
              labelSize: 11,
              color: c.spend,
              mutedColor: c.spendMuted,
              selected: _bar ?? bars.length - 1,
              onSelect: (i) => setState(() => _bar = i),
            ),
          ],
        ],
      ),
    );
  }
}

/// Legend entry: a swatch for areas, a short stroke for lines.
class _Key extends StatelessWidget {
  const _Key(this.label, {required this.color, this.line = false, this.dotted = false});

  final String label;
  final Color color;
  final bool line;
  final bool dotted;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (dotted)
        SizedBox(
          width: 16,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < 3; i++)
                Container(
                  width: 3,
                  height: 3,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
            ],
          ),
        )
      else
        Container(
          width: line ? 16 : 12,
          height: line ? 4 : 12,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(line ? 2 : 4)),
        ),
      const SizedBox(width: 7),
      Muted(label, size: 12),
    ],
  );
}

/// Share per category.
class _WhereCard extends StatefulWidget {
  const _WhereCard({super.key, required this.span});

  final Span span;

  @override
  State<_WhereCard> createState() => _WhereCardState();
}

class _WhereCardState extends State<_WhereCard> {
  Category? _picked;

  void _pick(Category c) => setState(() => _picked = _picked == c ? null : c);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final store = context.store;
    final amounts = {for (final k in Category.spending) k: store.spentInCategory(widget.span, k)};
    final total = math.max(1, amounts.values.fold(0, (a, b) => a + b));
    double share(Category k) => amounts[k]! / total;
    final ranking = store.ranking(widget.span);
    final picked = _picked;

    return Panel(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Heading('Ke mana uangnya'),
          const SizedBox(height: 18),
          Center(
            child: DonutChart(
              replay: widget.span,
              slices: [for (final k in Category.spending) (share(k), k.color(c))],
              selected: picked == null ? null : Category.spending.indexOf(picked),
              onSelect: (i) => _pick(Category.spending[i]),
              child: Semantics(
                liveRegion: true,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Muted(picked?.label ?? 'Total keluar', size: 12),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        Fmt.number(picked == null ? total : amounts[picked]!),
                        style: AppType.number(21, weight: 700),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Muted(
                      picked == null
                          ? '${Category.spending.length} kategori'
                          : '${Fmt.percent(share(picked) * 100)} dari total',
                      size: 12,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          for (final (k, amount) in ranking) ...[
            Divider(height: 1, thickness: 1, color: c.line),
            Pressable(
              selected: k == picked,
              onTap: () => _pick(k),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 51),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(color: k.color(c), borderRadius: BorderRadius.circular(4)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(k.label, style: AppType.text(14, weight: k == picked ? 700 : 500)),
                    ),
                    Text(Fmt.percent(share(k) * 100), style: AppType.number(13, weight: 400, color: c.muted)),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 104),
                      child: Text(Fmt.number(amount), textAlign: TextAlign.end, style: AppType.number(14)),
                    ),
                  ],
                ),
              ),
            ),
          ],
          Divider(height: 1, thickness: 1, color: c.line),
          SizedBox(
            height: 51,
            child: Center(
              child: TextLink(
                'Rincian ${(picked ?? ranking.first.$1).label}',
                arrow: true,
                size: 14,
                weight: 700,
                onTap: () => context.openCategory(picked ?? ranking.first.$1),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Income against spending, last six months.
class _FlowCard extends StatefulWidget {
  const _FlowCard();

  @override
  State<_FlowCard> createState() => _FlowCardState();
}

class _FlowCardState extends State<_FlowCard> {
  int _month = 5;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final store = context.store;
    final months = <MonthFlow>[
      for (final (i, income) in History.recentIncome.indexed)
        (label: Fmt.monthShort(7 + i), income: income * 1000, spend: History.monthlySpend[6 + i] * 1000),
      (label: Fmt.monthShort(12), income: store.incomeThisMonth(), spend: store.spent()),
    ];
    final m = months[_month];
    final left = m.income - m.spend;
    return Panel(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Heading('Masuk dan keluar'),
          const SizedBox(height: 4),
          MutedWithFigure(
            before:
                '${m.label} masuk ${Fmt.millions(m.income)}, keluar ${Fmt.millions(m.spend)}, ${left < 0 ? 'kurang' : 'sisa'}',
            figure: Fmt.millions(left.abs()),
          ),
          const SizedBox(height: 12),
          FlowBars(months: months, selected: _month, onSelect: (i) => setState(() => _month = i)),
          const SizedBox(height: 12),
          Row(
            spacing: 18,
            children: [
              _Key('Masuk', color: c.primary),
              _Key('Keluar', color: c.spend),
            ],
          ),
        ],
      ),
    );
  }
}

class _CalendarCard extends StatefulWidget {
  const _CalendarCard();

  @override
  State<_CalendarCard> createState() => _CalendarCardState();
}

class _CalendarCardState extends State<_CalendarCard> {
  int _day = 19;

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    final daily = store.dailySpend;
    final top = store.priciestWeekday;
    return Panel(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Heading('${Fmt.weekday(DateTime(2026, 12, 6 + top.weekday))} paling boros'),
          const SizedBox(height: 4),
          MutedWithFigure(
            before: 'Rata-rata',
            figure: Fmt.rupiah((top.average / 1000).round() * 1000),
            after: ', ${Fmt.decimal(top.timesWorkday)} kali hari kerja',
          ),
          const SizedBox(height: 14),
          SpendCalendar(daily: daily, selected: _day, onSelect: (d) => setState(() => _day = d)),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              runSpacing: 8,
              children: [
                Semantics(liveRegion: true, child: Muted('$_day Des, ${Fmt.rupiah(daily[_day - 1])}', size: 12)),
                const HeatLegend(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../core/motion.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../icons/icons.dart';
import '../icons/lembar_icon.dart';
import '../nav.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import '../widgets/pressable.dart';
import '../widgets/toast.dart';
import '../widgets/ui.dart';

typedef _Filter = ({String label, bool Function(Entry e) test});

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  static final _filters = <_Filter>[
    (label: 'Semua', test: (_) => true),
    (label: 'Keluar', test: (e) => !e.isIncome),
    (label: 'Masuk', test: (e) => e.isIncome),
    for (final c in const [
      Category.food,
      Category.transport,
      Category.shopping,
      Category.fun,
      Category.bills,
      Category.other,
    ])
      (label: c.shortLabel, test: (e) => e.category == c),
  ];

  final _query = TextEditingController();
  int _filter = 0;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _query.clear();
    _filter = 0;
  });

  List<List<Entry>> _days(List<Entry> entries) {
    final words = _query.text.trim().toLowerCase();
    final days = <String, List<Entry>>{};
    for (final e in entries) {
      if (!_filters[_filter].test(e)) continue;
      if (!'${e.name} ${e.category.label}'.toLowerCase().contains(words)) continue;
      days.putIfAbsent(Fmt.daySection(e.at), () => []).add(e);
    }
    return days.values.toList();
  }

  @override
  Widget build(BuildContext context) {
    final days = _days(context.store.entries);
    return TabPage(
      title: 'Transaksi',
      action: Pressable(
        label: 'Desember 2026, ganti bulan',
        onTap: () => showToast(context, 'Data contoh hanya Desember 2026', icon: LembarIcons.calendar),
        child: SizedBox(
          height: 44,
          child: Row(
            children: [
              Text('Des 2026', style: AppType.text(14, weight: 600)),
              const SizedBox(width: 6),
              const LembarIcon(LembarIcons.down, size: 16, lineWidth: 2),
            ],
          ),
        ),
      ),
      controls: Column(
        children: [
          _SearchField(controller: _query, onChanged: () => setState(() {})),
          const SizedBox(height: 12),
          _FilterRow(
            labels: [for (final f in _filters) f.label],
            selected: _filter,
            onSelect: (i) => setState(() => _filter = i),
          ),
        ],
      ),
      body: days.isEmpty
          ? _Empty(onClear: _clear)
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              itemCount: days.length,
              itemBuilder: (context, i) => _Day(days[i]),
            ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(24)),
      child: Row(
        children: [
          LembarIcon(LembarIcons.search, size: 20, color: c.muted),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: (_) => onChanged(),
              textInputAction: TextInputAction.search,
              cursorColor: c.primary,
              style: AppType.text(15, color: c.ink),
              decoration: InputDecoration.collapsed(
                hintText: 'Cari nama atau kategori',
                hintStyle: AppType.text(15, color: c.muted),
              ),
            ),
          ),
          if (controller.text.isNotEmpty)
            Pressable(
              label: 'Hapus pencarian',
              onTap: () {
                controller.clear();
                onChanged();
              },
              child: SizedBox(
                width: 32,
                height: 44,
                child: Center(child: LembarIcon(LembarIcons.close, size: 16, lineWidth: 2, color: c.muted)),
              ),
            ),
        ],
      ),
    );
  }
}

/// Filter pills that scroll edge to edge.
class _FilterRow extends StatelessWidget {
  const _FilterRow({required this.labels, required this.selected, required this.onSelect});

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return LayoutBuilder(
      builder: (context, box) => SizedBox(
        height: 44,
        child: OverflowBox(
          maxWidth: box.maxWidth + 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: labels.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, i) => Pressable(
              selected: i == selected,
              onTap: () => onSelect(i),
              child: AnimatedContainer(
                duration: Motion.of(context, Motion.quick),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: i == selected ? c.primary : c.card,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Text(
                  labels[i],
                  style: AppType.text(14, weight: 600, color: i == selected ? c.onPrimary : c.ink),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day(this.entries);

  final List<Entry> entries;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final net = entries.fold(0, (sum, e) => sum + e.amount);
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Semantics(header: true, child: Muted(Fmt.daySection(entries.first.at), weight: 600)),
                Text(Fmt.signed(net), style: AppType.number(13, weight: 400, color: c.muted)),
              ],
            ),
          ),
          Panel(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                for (final (i, e) in entries.indexed) ...[
                  if (i > 0) Divider(height: 1, thickness: 1, color: c.line),
                  EntryTile(e, onTap: () => context.openEntry(e)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.symmetric(horizontal: 44, vertical: 56),
    child: Column(
      children: [
        const Heading('Tidak ada yang cocok'),
        const SizedBox(height: 8),
        const Muted(
          'Coba kata lain, atau hapus saringan untuk melihat semua transaksi.',
          size: 14,
          height: 1.5,
          align: TextAlign.center,
        ),
        const SizedBox(height: 20),
        PrimaryButton('Hapus saringan', height: 48, size: 14, expand: false, onTap: onClear),
      ],
    ),
  );
}

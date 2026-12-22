import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../charts/spend_calendar.dart';
import '../core/clock.dart';
import '../core/format.dart';
import '../core/motion.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../icons/icon_spec.dart';
import '../icons/icons.dart';
import '../icons/lembar_icon.dart';
import '../nav.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import '../widgets/pressable.dart';
import '../widgets/toast.dart';
import '../widgets/ui.dart';
import '../widgets/wallet_skin.dart';

/// Where income comes from. Spending uses [Category] instead.
enum _Source {
  salary('Gaji', LembarIcons.wallet),
  project('Proyek', LembarIcons.income),
  sale('Penjualan', LembarIcons.basket),
  refund('Uang kembali', LembarIcons.transactions),
  interest('Bunga', LembarIcons.analytics),
  other('Lainnya', LembarIcons.shapes);

  const _Source(this.label, this.icon);

  final String label;
  final IconSpec icon;
}

/// Records a transaction, or edits one when [editing] is set.
class RecordScreen extends StatefulWidget {
  const RecordScreen({super.key, this.editing});

  final Entry? editing;

  @override
  State<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends State<RecordScreen> {
  static const _maxDigits = 9;
  static const _wallets = [Wallet.digital, Wallet.cash, Wallet.main, Wallet.savings];

  late int _amount = widget.editing?.amount.abs() ?? 0;
  late bool _income = widget.editing?.isIncome ?? false;
  late Category _category = _income ? Category.food : widget.editing?.category ?? Category.food;
  late _Source _source = _Source.values.where((s) => s.label == widget.editing?.group).firstOrNull ?? _Source.salary;
  late Wallet _wallet = widget.editing?.wallet ?? Wallet.digital;
  late DateTime _day = (widget.editing?.at ?? DemoClock.now).dateOnly;

  void _type(String key) {
    HapticFeedback.selectionClick();
    final digits = _amount == 0 ? '' : '$_amount';
    final next = key.isEmpty ? (digits.isEmpty ? '' : digits.substring(0, digits.length - 1)) : digits + key;
    if (next.length > _maxDigits) return;
    setState(() => _amount = int.tryParse(next) ?? 0);
  }

  /// What the wallet can cover, counting back the entry being edited.
  int _available(LembarStore store) {
    final old = widget.editing;
    return store.balance(_wallet) - (old != null && old.wallet == _wallet ? old.amount : 0);
  }

  void _save() {
    final store = context.readStore;
    final old = widget.editing;
    final time = old?.at ?? DemoClock.now;
    final at = DateTime(_day.year, _day.month, _day.day, time.hour, time.minute);
    final signed = _income ? _amount : -_amount;
    final category = _income ? Category.income : _category;
    final sameKind = old != null && old.category == category && (!_income || old.group == _source.label);

    if (old != null) {
      store.replace(
        Entry(
          id: old.id,
          name: old.name,
          category: category,
          at: at,
          wallet: _wallet,
          amount: signed,
          group: _income ? _source.label : (sameKind ? old.group : null),
          icon: sameKind ? old.icon : null,
          note: old.note,
        ),
      );
      showToast(context, 'Perubahan disimpan');
      Navigator.of(context).pop();
      return;
    }
    store.record(
      category: category,
      wallet: _wallet,
      amount: signed,
      at: at,
      name: _income ? _source.label : null,
      icon: _income ? _source.icon : null,
      group: _income ? _source.label : null,
    );
    showToast(context, 'Tersimpan, ${Fmt.rupiah(_amount)}');
    context.goTab(AppTab.home);
  }

  Future<void> _pickDay() async {
    final day = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: context.colors.card,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 480),
      builder: (_) => _DaySheet(selected: _day.day),
    );
    if (day != null) setState(() => _day = DateTime(2026, 12, day));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final available = _available(context.store);
    final short = !_income && _amount > available;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(12, topInset(context, 52), 12, 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton44(
                        LembarIcons.close,
                        label: 'Tutup',
                        size: 24,
                        lineWidth: 2,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      Heading(widget.editing == null ? 'Catat transaksi' : 'Ubah transaksi'),
                      IconButton44(
                        LembarIcons.scan,
                        label: 'Scan struk',
                        onTap: () => showNotInDemo(context, 'Scan struk'),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Segmented(
                    options: const [(false, 'Keluar'), (true, 'Masuk')],
                    value: _income,
                    onChanged: (v) => setState(() => _income = v),
                  ),
                ),
                const SizedBox(height: 26),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Semantics(
                    liveRegion: true,
                    child: HeroAmount(
                      Fmt.number(_amount),
                      size: 46,
                      prefixSize: 21,
                      lift: 15,
                      color: _amount > 0 ? c.ink : c.muted,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 8,
                  children: [
                    _Chip(
                      leading: WalletChip(_wallet, width: 16, height: 11),
                      label: _wallet.label,
                      semantics: 'Dompet ${_wallet.label}, ketuk untuk ganti',
                      onTap: () =>
                          setState(() => _wallet = _wallets[(_wallets.indexOf(_wallet) + 1) % _wallets.length]),
                    ),
                    _Chip(
                      leading: const LembarIcon(LembarIcons.calendar, size: 20),
                      label: Fmt.relativeDay(_day),
                      semantics: 'Tanggal ${Fmt.dayMonthLong(_day)}, ketuk untuk ganti',
                      onTap: _pickDay,
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _income
                      ? _ChoiceGrid(
                          choices: [for (final s in _Source.values) (s.label, s.icon, c.primary)],
                          selected: _source.index,
                          onSelect: (i) => setState(() => _source = _Source.values[i]),
                        )
                      : _ChoiceGrid(
                          choices: [for (final k in Category.spending) (k.label, k.icon, k.color(c))],
                          selected: Category.spending.indexOf(_category),
                          onSelect: (i) => setState(() => _category = Category.spending[i]),
                        ),
                ),
                const Spacer(),
                const SizedBox(height: 16),
                _Keypad(onKey: _type),
                Padding(
                  padding: EdgeInsets.fromLTRB(20, 10, 20, bottomInset(context, 28)),
                  child: PrimaryButton(
                    short ? 'Saldo ${_wallet.label} sisa ${Fmt.number(available)}' : 'Simpan',
                    onTap: _amount > 0 && !short ? _save : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.leading, required this.label, required this.semantics, required this.onTap});

  final Widget leading;
  final String label;
  final String semantics;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    label: semantics,
    onTap: onTap,
    child: Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(color: context.colors.card, borderRadius: BorderRadius.circular(22)),
      child: Row(
        children: [
          leading,
          const SizedBox(width: 8),
          Text(label, style: AppType.text(13, weight: 600)),
        ],
      ),
    ),
  );
}

class _ChoiceGrid extends StatelessWidget {
  const _ChoiceGrid({required this.choices, required this.selected, required this.onSelect});

  final List<(String, IconSpec, Color)> choices;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget cell(int i) {
      final (label, icon, color) = choices[i];
      final on = i == selected;
      return Expanded(
        child: Pressable(
          selected: on,
          onTap: () => onSelect(i),
          child: AnimatedContainer(
            duration: Motion.of(context, Motion.quick),
            height: 72,
            decoration: BoxDecoration(color: on ? c.primary : c.card, borderRadius: BorderRadius.circular(16)),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                LembarIcon(icon, size: 26, color: on ? c.onPrimary : color, knockout: on ? c.primary : null),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.text(12, weight: 600, color: on ? c.onPrimary : c.ink),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      spacing: 8,
      children: [
        for (var row = 0; row < 2; row++)
          Row(spacing: 8, children: [for (var col = 0; col < 3; col++) cell(row * 3 + col)]),
      ],
    );
  }
}

class _Keypad extends StatelessWidget {
  const _Keypad({required this.onKey});

  /// Receives digits, or an empty string for backspace.
  final ValueChanged<String> onKey;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Column(
      spacing: 4,
      children: [
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
          ['000', '0', ''],
        ])
          Row(
            spacing: 4,
            children: [
              for (final key in row)
                Expanded(
                  child: Pressable(
                    label: key.isEmpty ? 'Hapus satu angka' : null,
                    onTap: () => onKey(key),
                    child: SizedBox(
                      height: 52,
                      child: Center(
                        child: key.isEmpty
                            ? const LembarIcon(LembarIcons.backspace, size: 26)
                            : Text(key, style: AppType.number(24)),
                      ),
                    ),
                  ),
                ),
            ],
          ),
      ],
    ),
  );
}

class _DaySheet extends StatelessWidget {
  const _DaySheet({required this.selected});

  final int selected;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(20, 24, 20, bottomInset(context, 28)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Heading('Desember 2026'),
        const SizedBox(height: 16),
        SpendCalendar(
          daily: context.store.dailySpend,
          selected: selected,
          onSelect: (day) => Navigator.of(context).pop(day),
        ),
        const SizedBox(height: 14),
        const HeatLegend(),
      ],
    ),
  );
}

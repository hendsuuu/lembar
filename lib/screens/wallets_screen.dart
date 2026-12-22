import 'dart:math' as math;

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
import '../widgets/wallet_skin.dart';

class WalletsScreen extends StatelessWidget {
  const WalletsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    return SubPage(
      title: 'Dompet',
      trailing: IconButton44(
        LembarIcons.plus,
        label: 'Tambah dompet',
        onTap: () => showNotInDemo(context, 'Tambah dompet'),
      ),
      children: [
        const _Transfer(),
        const SizedBox(height: 26),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Heading('${Wallet.values.length} dompet'),
            Text(Fmt.rupiah(store.total), style: AppType.number(15, weight: 700)),
          ],
        ),
        const SizedBox(height: 12),
        for (final w in Wallet.values) ...[
          WalletSheet(
            wallet: w,
            height: 106,
            texture: WalletSkin.of(w).smallTexture(const Offset(62, 53)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(w.label, style: AppType.text(14, weight: 600, color: WalletSkin.of(w).ink)),
                  Text(
                    Fmt.number(store.balance(w)),
                    style: AppType.number(22, weight: 700, color: WalletSkin.of(w).ink),
                  ),
                ],
              ),
            ),
          ),
          if (w != Wallet.values.last) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _Transfer extends StatefulWidget {
  const _Transfer();

  @override
  State<_Transfer> createState() => _TransferState();
}

class _TransferState extends State<_Transfer> {
  static const _amounts = [(100000, '100 rb'), (250000, '250 rb'), (500000, '500 rb'), (1000000, '1 jt')];

  Wallet _from = Wallet.main;
  Wallet _to = Wallet.cash;
  int _amount = 500000;
  int _turns = 0;

  /// Next wallet in line, skipping the one on the other side.
  static Wallet _next(Wallet current, Wallet other) {
    var i = (current.index + 1) % Wallet.values.length;
    if (i == other.index) i = (i + 1) % Wallet.values.length;
    return Wallet.values[i];
  }

  void _move() {
    context.readStore.transfer(_from, _to, _amount);
    showToast(context, '${Fmt.rupiah(_amount)} dipindahkan ke ${_to.label}');
    context.goTab(AppTab.home);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enough = context.store.canSpend(_from, _amount);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Heading('Pindah dana'),
          const SizedBox(height: 14),
          Stack(
            alignment: Alignment.centerRight,
            children: [
              Column(
                spacing: 8,
                children: [
                  _Side('Dari', _from, () => setState(() => _from = _next(_from, _to))),
                  _Side('Ke', _to, () => setState(() => _to = _next(_to, _from))),
                ],
              ),
              Positioned(
                right: 16,
                child: Pressable(
                  label: 'Tukar arah',
                  onTap: () => setState(() {
                    final from = _from;
                    _from = _to;
                    _to = from;
                    _turns++;
                  }),
                  child: AnimatedRotation(
                    turns: _turns / 2,
                    duration: Motion.of(context, const Duration(milliseconds: 350)),
                    curve: Motion.settle,
                    child: Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle),
                      child: Transform.rotate(
                        angle: math.pi / 2,
                        child: LembarIcon(LembarIcons.swap, size: 20, lineWidth: 2, color: c.onPrimary),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            spacing: 8,
            children: [
              for (final (value, label) in _amounts)
                Expanded(
                  child: Pressable(
                    selected: value == _amount,
                    onTap: () => setState(() => _amount = value),
                    child: Container(
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: value == _amount ? c.primary : c.line,
                          width: value == _amount ? 2 : 1,
                        ),
                      ),
                      child: Text(label, maxLines: 1, style: AppType.number(13)),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          PrimaryButton(
            enough ? 'Pindahkan ${Fmt.rupiah(_amount)}' : 'Saldo ${_from.label} tidak cukup',
            height: 54,
            size: 15,
            onTap: enough ? _move : null,
          ),
        ],
      ),
    );
  }
}

class _Side extends StatelessWidget {
  const _Side(this.role, this.wallet, this.onTap);

  final String role;
  final Wallet wallet;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    label: '$role ${wallet.label}, ketuk untuk ganti',
    onTap: onTap,
    child: Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(color: context.colors.soft, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          WalletChip(wallet),
          const SizedBox(width: 12),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Muted(role, size: 12),
              const SizedBox(height: 1),
              Text(wallet.label, style: AppType.text(14, weight: 700)),
            ],
          ),
        ],
      ),
    ),
  );
}

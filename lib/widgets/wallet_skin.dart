import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../guilloche/guilloche.dart';
import '../guilloche/rosette.dart';
import '../theme/tokens.dart';

/// Colours and engraving of one wallet, like the denomination of a banknote.
class WalletSkin {
  const WalletSkin(this.base, this.light, this.ink, this.line, this.accent, this._stack, this._petals, this._band);

  final Color base;
  final Color light;
  final Color ink;
  final Color line;
  final Color accent;
  final List<(double, double, int)> _stack;
  final int _petals;
  final (double, double) _band;

  static const _skins = {
    Wallet.main: WalletSkin(
      Color(0xFF2F6BF2),
      Color(0xFF6FA3FF),
      Colors.white,
      Color(0xFFD6E6FF),
      Color(0xFFFFE08A),
      [(92, 10, 24), (60, 16, 12), (26, 12, 8)],
      24,
      (150, 0),
    ),
    Wallet.cash: WalletSkin(
      Color(0xFFD63657),
      Color(0xFFFF7A8C),
      Colors.white,
      Color(0xFFFFD9DF),
      Color(0xFFFFE3A8),
      [(90, 14, 16), (56, 12, 20), (24, 14, 6)],
      16,
      (120, 1),
    ),
    Wallet.digital: WalletSkin(
      Color(0xFF7A45F5),
      Color(0xFFA884FF),
      Colors.white,
      Color(0xFFE6DBFF),
      Color(0xFFFFC7DD),
      [(94, 8, 32), (64, 18, 9), (26, 8, 12)],
      32,
      (180, 2),
    ),
    Wallet.savings: WalletSkin(
      Color(0xFFFFC83D),
      Color(0xFFFFE08F),
      LembarColors.fir,
      Color(0xFFA86E00),
      Colors.white,
      [(88, 16, 14), (52, 14, 14), (22, 12, 7)],
      14,
      (135, 3),
    ),
  };

  static WalletSkin of(Wallet wallet) => _skins[wallet]!;

  LinearGradient get gradient => LinearGradient(
    begin: const Alignment(-1, -.5),
    end: const Alignment(1, .5),
    colors: [base, base, light],
    stops: const [0, .42, 1],
  );

  /// Full engraving for the stack on the home screen.
  Widget get stackTexture => RingTexture(
    center: const Offset(78, 106),
    band: ((y: 112, amplitude: 30, wave: _band.$1, lines: 9, shift: _band.$2), line.withValues(alpha: .5)),
    rings: [
      (ringSpec(_stack[0].$1, _stack[0].$2, _stack[0].$3), line.withValues(alpha: .8)),
      (ringSpec(_stack[1].$1, _stack[1].$2, _stack[1].$3), accent.withValues(alpha: .85)),
      (ringSpec(_stack[2].$1, _stack[2].$2, _stack[2].$3, 5), line.withValues(alpha: .9)),
    ],
  );

  /// Two-ring engraving for smaller notes.
  Widget smallTexture(Offset center, {double inner = 38, double innerAmplitude = 15}) => RingTexture(
    center: center,
    rings: [
      (ringSpec(72, 12, _petals), line.withValues(alpha: .85)),
      (ringSpec(inner, innerAmplitude, 12), accent.withValues(alpha: .85)),
    ],
  );
}

/// A wallet as a banknote-like sheet.
class WalletSheet extends StatelessWidget {
  const WalletSheet({
    super.key,
    required this.wallet,
    required this.height,
    required this.texture,
    required this.child,
    this.lifted = false,
  });

  final Wallet wallet;
  final double height;
  final Widget texture;
  final Widget child;
  final bool lifted;

  @override
  Widget build(BuildContext context) {
    final skin = WalletSkin.of(wallet);
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: skin.gradient,
        borderRadius: BorderRadius.circular(14),
        boxShadow: lifted ? const [BoxShadow(color: Color(0x2408291D), offset: Offset(0, -4), blurRadius: 14)] : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          fit: StackFit.expand,
          children: [
            texture,
            DefaultTextStyle.merge(
              style: TextStyle(color: skin.ink),
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

/// Small coloured note used next to a wallet's name.
class WalletChip extends StatelessWidget {
  const WalletChip(this.wallet, {super.key, this.width = 26, this.height = 17});

  final Wallet wallet;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(color: WalletSkin.of(wallet).base, borderRadius: BorderRadius.circular(height * .18)),
  );
}

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/motion.dart';
import '../icons/icons.dart';
import '../icons/lembar_icon.dart';
import '../nav.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import '../widgets/pressable.dart';
import '../widgets/toast.dart';
import '../widgets/ui.dart';

/// Demo lock: any six digits open the app.
class PinScreen extends StatefulWidget {
  const PinScreen({super.key});

  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen> {
  static const _length = 6;
  int _filled = 0;
  Timer? _open;

  @override
  void dispose() {
    _open?.cancel();
    super.dispose();
  }

  void _digit() {
    if (_filled == _length) return;
    HapticFeedback.selectionClick();
    setState(() => _filled++);
    if (_filled == _length) _open = Timer(const Duration(milliseconds: 350), context.openShell);
  }

  void _erase() {
    if (_filled == 0 || _filled == _length) return;
    setState(() => _filled--);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget key(String n) => Pressable(
      onTap: _digit,
      child: Container(
        height: 72,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(36)),
        child: Text(n, style: AppType.number(28)),
      ),
    );
    Widget row(List<Widget> cells) => Row(spacing: 24, children: [for (final cell in cells) Expanded(child: cell)]);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(32, topInset(context, 88), 32, bottomInset(context, 32)),
              child: Column(
                children: [
                  const LembarLogo(size: 84),
                  const SizedBox(height: 24),
                  const Heading('Halo, Raka', size: 22),
                  const SizedBox(height: 6),
                  const Muted('Masukkan 6 angka PIN', size: 15),
                  const SizedBox(height: 32),
                  Semantics(
                    liveRegion: true,
                    label: '$_filled dari $_length angka terisi',
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 14,
                      children: [
                        for (var i = 0; i < _length; i++)
                          AnimatedScale(
                            scale: i < _filled ? 1.15 : 1,
                            duration: Motion.of(context, const Duration(milliseconds: 150)),
                            child: AnimatedContainer(
                              duration: Motion.of(context, const Duration(milliseconds: 150)),
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: i < _filled ? c.primary : c.reference,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(height: 32),
                  for (final digits in const ['123', '456', '789']) ...[
                    row([for (final n in digits.split('')) key(n)]),
                    const SizedBox(height: 12),
                  ],
                  row([
                    Pressable(
                      label: 'Masuk dengan sidik jari',
                      onTap: context.openShell,
                      child: SizedBox(
                        height: 72,
                        child: Center(
                          child: LembarIcon(LembarIcons.fingerprint, size: 40, lineWidth: 1.5, color: c.primary),
                        ),
                      ),
                    ),
                    key('0'),
                    Pressable(
                      label: 'Hapus satu angka',
                      onTap: _erase,
                      child: const SizedBox(
                        height: 72,
                        child: Center(child: LembarIcon(LembarIcons.backspace, size: 28)),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  DefaultTextStyle.merge(
                    style: TextStyle(color: c.muted),
                    child: TextLink(
                      'Lupa PIN?',
                      size: 14,
                      onTap: () => showToast(context, 'Versi demo: isi 6 angka apa saja', icon: LembarIcons.lock),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

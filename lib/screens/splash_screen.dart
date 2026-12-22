import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/motion.dart';
import '../guilloche/guilloche.dart';
import '../guilloche/rosette.dart';
import '../icons/lembar_icon.dart';
import '../nav.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';

/// Four rings of security lines ink themselves around the mark.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const _total = Duration(milliseconds: 2330);
  static const _green = Color(0xFF2BD08A);
  static final _rings = [
    (ringSpec(172, 13, 40), Colors.white),
    (ringSpec(142, 17, 28), const Color(0xFF07734C)),
    (ringSpec(109, 16, 20), const Color(0xFFFFF0A8)),
    (ringSpec(78, 14, 14), Colors.white),
  ];
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer ??= Timer(Duration(milliseconds: Motion.reduced(context) ? 1400 : 3000), context.openOnboarding);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Inner rings start first.
  static double _ink(double t, int ring) {
    final start = .15 + (3 - ring) * .16;
    return Motion.draw.transform(((t * 2.33 - start) / 1.7).clamp(0.0, 1.0));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _green,
    body: LayoutBuilder(
      builder: (context, box) {
        final centre = box.maxHeight * 366 / 844;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: box.maxWidth / 2 - 190,
              top: centre - 190,
              child: Reveal(
                duration: _total,
                builder: (_, t) => Rosette(size: 380, rings: _rings, strokeWidth: .8, progress: (i) => _ink(t, i)),
              ),
            ),
            Positioned(
              left: box.maxWidth / 2 - 54,
              top: centre - 54,
              child: Reveal(
                duration: const Duration(milliseconds: 700),
                curve: Motion.settle,
                builder: (_, t) => Opacity(
                  opacity: t.clamp(0, 1),
                  child: Transform.scale(
                    scale: .6 + .4 * t,
                    child: const LembarLogo(size: 108, seal: Colors.white, sheet: Color(0xFF067F54)),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              top: centre + 226,
              child: RiseIn(
                delay: const Duration(milliseconds: 1300),
                duration: const Duration(milliseconds: 600),
                child: Column(
                  children: [
                    Text(
                      'Lembar',
                      style: AppType.number(44, weight: 800, width: 125, spacing: -.88, color: const Color(0xFF08291D)),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Uangmu, lembar demi lembar.',
                      style: AppType.text(15, weight: 500, color: LembarColors.light.onHeroMuted),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}

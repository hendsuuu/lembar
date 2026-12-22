import 'package:material_ui/material_ui.dart';

import '../core/motion.dart';
import '../data/models.dart';
import '../guilloche/guilloche.dart';
import '../guilloche/rosette.dart';
import '../icons/svg_path.dart';
import '../nav.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import '../widgets/ui.dart';
import '../widgets/wallet_skin.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _pages = <(Widget, String, String)>[
    (
      _StackArt(),
      'Semua dompet, satu tumpukan',
      'Rekening, tunai, dompet digital, dan tabungan. Ketuk satu untuk menariknya ke depan.',
    ),
    (
      _PaceArt(),
      'Tahu ke mana uang pergi',
      'Bandingkan bulan ini dengan bulan lalu, hari demi hari, sebelum anggaran habis.',
    ),
    (
      _GoalArt(),
      'Isi target sampai penuh',
      'Tiap setoran menambah garis di roset. Lingkaran penuh berarti target tercapai.',
    ),
  ];

  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_page == _pages.length - 1) return context.openPin();
    if (Motion.reduced(context)) return _controller.jumpToPage(_page + 1);
    _controller.nextPage(duration: const Duration(milliseconds: 380), curve: Motion.settle);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.only(top: topInset(context, 52), bottom: bottomInset(context, 32)),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Align(
                alignment: Alignment.centerRight,
                child: DefaultTextStyle.merge(
                  style: TextStyle(color: c.muted),
                  child: TextLink('Lewati', size: 14, onTap: context.openPin),
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _page = i),
                children: [
                  for (final (art, title, body) in _pages)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Center(
                              child: FittedBox(fit: BoxFit.scaleDown, child: art),
                            ),
                          ),
                          ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 150),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Semantics(
                                  header: true,
                                  child: Text(title, style: AppType.number(30, weight: 700, height: 1.12)),
                                ),
                                const SizedBox(height: 12),
                                Muted(body, size: 15, height: 1.5),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Semantics(
                    label: 'Halaman ${_page + 1} dari ${_pages.length}',
                    child: Row(
                      spacing: 6,
                      children: [
                        for (var i = 0; i < _pages.length; i++)
                          AnimatedContainer(
                            duration: Motion.of(context, const Duration(milliseconds: 300)),
                            width: i == _page ? 26 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: i == _page ? c.primary : c.reference,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  PrimaryButton(
                    _page == _pages.length - 1 ? 'Mulai' : 'Lanjut',
                    height: 54,
                    expand: false,
                    onTap: _next,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StackArt extends StatelessWidget {
  const _StackArt();

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 300,
    child: Stack(
      children: [
        for (final (i, wallet) in const [Wallet.savings, Wallet.digital, Wallet.cash, Wallet.main].indexed)
          Positioned(
            left: 0,
            right: 0,
            top: i * 50,
            child: RiseIn(
              delay: Duration(milliseconds: 90 * i),
              child: WalletSheet(
                wallet: wallet,
                height: 150,
                lifted: true,
                texture: WalletSkin.of(wallet).smallTexture(const Offset(74, 88), inner: 40, innerAmplitude: 14),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 13, 16, 0),
                  child: Text(wallet.label, style: AppType.text(14, weight: 600, color: WalletSkin.of(wallet).ink)),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class _PaceArt extends StatelessWidget {
  const _PaceArt();

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: 'Contoh grafik pengeluaran bulan ini lebih rendah dari bulan lalu',
    child: Reveal(
      duration: const Duration(milliseconds: 1400),
      builder: (context, t) => CustomPaint(size: const Size(330, 300), painter: _PaceArtPainter(t, context.colors)),
    ),
  );
}

class _PaceArtPainter extends CustomPainter {
  _PaceArtPainter(this.t, this.c);

  final double t;
  final LembarColors c;

  static const _last =
      'M10 262C50 250 62 220 96 214C130 208 140 120 176 112C212 104 226 60 260 52C294 44 300 34 320 28';
  static const _now = 'M10 264C48 256 66 240 98 232C130 224 142 168 178 160C214 152 224 132 248 126';

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawLine(const Offset(10, 270), const Offset(320, 270), Paint()..color = c.line);
    for (final m in svgPath(_last).computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 10) {
        canvas.drawCircle(m.getTangentForOffset(d)!.position, 1.6, Paint()..color = c.reference);
      }
    }
    final drawn = Motion.draw.transform((t / .86).clamp(0, 1));
    for (final m in svgPath(_now).computeMetrics()) {
      canvas.drawPath(
        m.extractPath(0, m.length * drawn),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 5
          ..color = c.spend,
      );
    }
    final dot = ((t - .8) / .2).clamp(0.0, 1.0);
    canvas.drawCircle(const Offset(248, 126), 12, Paint()..color = c.background.withValues(alpha: dot));
    canvas.drawCircle(const Offset(248, 126), 8, Paint()..color = c.spend.withValues(alpha: dot));
  }

  @override
  bool shouldRepaint(_PaceArtPainter old) => old.t != t || old.c != c;
}

class _GoalArt extends StatelessWidget {
  const _GoalArt();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      image: true,
      label: 'Contoh target tabungan terisi 64 persen',
      excludeSemantics: true,
      child: Reveal(
        delay: const Duration(milliseconds: 100),
        duration: const Duration(milliseconds: 1300),
        curve: Motion.draw,
        builder: (_, t) => Rosette(
          size: 300,
          rings: [(ringSpec(126, 13, 30), c.primary), (ringSpec(90, 13, 20), c.bills)],
          baseColor: c.reference,
          strokeWidth: 1.3,
          progress: (_) => .64 * t,
          child: Text('64%', style: AppType.number(36, weight: 700)),
        ),
      ),
    );
  }
}

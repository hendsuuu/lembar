import 'dart:math' as math;

import 'package:lembar/core/motion.dart';
import 'package:lembar/guilloche/guilloche.dart';
import 'package:lembar/guilloche/rosette.dart';
import 'package:lembar/theme/type.dart';
import 'package:material_ui/material_ui.dart';

const stageSize = Size(1920, 1080);
const phoneSize = Size(390, 844);

/// The colours of one full-screen sheet.
class SheetSkin {
  const SheetSkin(this.base, this.light, this.ink, this.line);

  final Color base;
  final Color light;
  final Color ink;
  final Color line;

  static const emerald = SheetSkin(Color(0xFF2BD08A), Color(0xFF7BE8B8), Color(0xFF08291D), Colors.white);
}

/// A sheet that slides up over the previous scene, the way wallets overlap in
/// the app. [t] runs from 0, below the frame, to 1, in place.
class Sheet extends StatelessWidget {
  const Sheet({
    super.key,
    required this.skin,
    required this.t,
    required this.child,
    this.rings = const Offset(560, 560),
  });

  final SheetSkin skin;
  final double t;
  final Offset rings;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final eased = Motion.settle.transform(t);
    return Transform.translate(
      offset: Offset(0, stageSize.height * (1 - eased)),
      child: ClipRRect(
        borderRadius: BorderRadius.vertical(top: Radius.circular(72 * (1 - eased))),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: const Alignment(-1, -.5),
              end: const Alignment(1, .6),
              colors: [skin.base, skin.base, skin.light],
              stops: const [0, .45, 1],
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              RingTexture(
                center: rings,
                strokeWidth: 1.3,
                rings: [
                  (ringSpec(620, 44, 48, 9), skin.line.withValues(alpha: .3)),
                  (ringSpec(470, 52, 36, 9), skin.line.withValues(alpha: .3)),
                  (ringSpec(320, 46, 24, 7), skin.line.withValues(alpha: .3)),
                ],
              ),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

/// A phone around a live screen. The screen lays out at [phoneSize] whatever
/// the [scale], so it looks exactly as it does on a device.
class Phone extends StatelessWidget {
  const Phone({super.key, required this.child, required this.barColor, this.scale = 1.14});

  final Widget child;
  final Color barColor;
  final double scale;

  static const _bezel = 10.0;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: (phoneSize.width + _bezel * 2) * scale,
    height: (phoneSize.height + _bezel * 2) * scale,
    child: FittedBox(
      child: Container(
        padding: const EdgeInsets.all(_bezel),
        decoration: BoxDecoration(
          color: const Color(0xFF08291D),
          borderRadius: BorderRadius.circular(54),
          boxShadow: const [BoxShadow(color: Color(0x4008291D), offset: Offset(0, 24), blurRadius: 60)],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(44),
          child: SizedBox.fromSize(
            size: phoneSize,
            child: Stack(
              children: [
                MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    size: phoneSize,
                    devicePixelRatio: 2.4,
                    padding: const EdgeInsets.only(top: 40),
                  ),
                  child: child,
                ),
                Positioned(left: 0, right: 0, top: 0, height: 44, child: _StatusBar(barColor)),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// The demo clock stands at 14.05, so the phone does too.
class _StatusBar extends StatelessWidget {
  const _StatusBar(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(30, 12, 28, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('14.05', style: AppType.text(14, weight: 700, color: color)),
          const Spacer(),
          CustomPaint(size: const Size(25, 12), painter: _BatteryPainter(color)),
        ],
      ),
    ),
  );
}

class _BatteryPainter extends CustomPainter {
  _BatteryPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = color.withValues(alpha: .55);
    canvas
      ..translate(0, 3)
      ..drawRRect(RRect.fromLTRBR(.6, .6, 21.4, 11.4, const Radius.circular(3.6)), outline)
      ..drawRRect(RRect.fromLTRBR(2.4, 2.4, 16.5, 9.6, const Radius.circular(2)), Paint()..color = color)
      ..drawRRect(RRect.fromLTRBR(22.8, 4, 24.4, 8, const Radius.circular(1)), outline..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(_BatteryPainter old) => old.color != color;
}

/// Where the finger is, and how far it is pressed in (0 to 1).
class Finger {
  Offset at = Offset.zero;
  double press = 0;
}

class FingerPainter extends CustomPainter {
  FingerPainter(this.at, this.press);

  final Offset at;
  final double press;

  @override
  void paint(Canvas canvas, Size size) {
    if (press <= 0) return;
    final radius = 40 - 12 * press;
    canvas
      ..drawCircle(at, radius, Paint()..color = const Color(0xFF08291D).withValues(alpha: .26 * press))
      ..drawCircle(
        at,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = Colors.white.withValues(alpha: .95 * math.min(1, press * 1.4)),
      );
  }

  @override
  bool shouldRepaint(FingerPainter old) => old.at != at || old.press != press;
}

/// One large line per scene, set in the app's own number face.
class Headline extends StatelessWidget {
  const Headline(this.text, {super.key, required this.color, required this.t, this.size = 104});

  final String text;
  final Color color;
  final double t;
  final double size;

  @override
  Widget build(BuildContext context) {
    final eased = Motion.settle.transform(t);
    return Opacity(
      opacity: eased.clamp(0, 1),
      child: Transform.translate(
        offset: Offset(0, 48 * (1 - eased)),
        child: Text(
          text,
          style: AppType.number(size, weight: 800, width: 122, height: 1.08, spacing: -.02 * size, color: color),
        ),
      ),
    );
  }
}

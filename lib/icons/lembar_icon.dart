import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import 'icon_spec.dart';
import 'icons.dart';
import 'svg_path.dart';

void _paintSpec(
  Canvas canvas,
  IconSpec spec, {
  required Color color,
  required Color knockout,
  Color? back,
  double lineWidth = 1.8,
}) {
  final fill = Paint()..isAntiAlias = true;
  final stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  if (spec.back case final d?) {
    canvas.drawPath(svgPath(d), fill..color = back ?? color.withValues(alpha: color.a * .38));
  }
  if (spec.front case final d?) canvas.drawPath(svgPath(d), fill..color = color);
  if (spec.detail case final d?) {
    canvas.drawPath(
      svgPath(d),
      stroke
        ..color = knockout
        ..strokeWidth = 1.7,
    );
  }
  if (spec.line case final d?) {
    canvas.drawPath(
      svgPath(d),
      stroke
        ..color = color
        ..strokeWidth = lineWidth,
    );
  }
}

class LembarIcon extends StatelessWidget {
  const LembarIcon(this.spec, {super.key, this.size = 22, this.color, this.back, this.knockout, this.lineWidth = 1.8});

  final IconSpec spec;
  final double size;
  final Color? color;

  /// Colour of the back sheet. Defaults to a tint of [color].
  final Color? back;
  final Color? knockout;
  final double lineWidth;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _IconPainter(
      spec,
      color ?? DefaultTextStyle.of(context).style.color ?? context.colors.ink,
      back,
      knockout ?? context.colors.knockout,
      lineWidth,
    ),
  );
}

class _IconPainter extends CustomPainter {
  _IconPainter(this.spec, this.color, this.back, this.knockout, this.lineWidth);

  final IconSpec spec;
  final Color color;
  final Color? back;
  final Color knockout;
  final double lineWidth;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    _paintSpec(canvas, spec, color: color, knockout: knockout, back: back, lineWidth: lineWidth);
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.spec != spec ||
      old.color != color ||
      old.back != back ||
      old.knockout != knockout ||
      old.lineWidth != lineWidth;
}

/// An icon on a banknote seal, tinted with its own colour. The badge every
/// transaction carries.
class SealBadge extends StatelessWidget {
  const SealBadge(this.spec, {super.key, required this.color, this.size = 44, this.solid = false});

  final IconSpec spec;
  final Color color;
  final double size;
  final bool solid;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _SealPainter(spec, color, context.colors.knockout, solid));
}

class _SealPainter extends CustomPainter {
  _SealPainter(this.spec, this.color, this.knockout, this.solid);

  final IconSpec spec;
  final Color color;
  final Color knockout;
  final bool solid;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 44);
    canvas.drawPath(svgPath(sealPath), Paint()..color = solid ? color : color.withValues(alpha: .14));
    canvas.translate(10, 10);
    _paintSpec(canvas, spec, color: solid ? Colors.white : color, knockout: solid ? color : knockout);
  }

  @override
  bool shouldRepaint(_SealPainter old) =>
      old.spec != spec || old.color != color || old.knockout != knockout || old.solid != solid;
}

/// The mark: a seal holding two sheets that form an L.
class LembarLogo extends StatelessWidget {
  const LembarLogo({super.key, required this.size, this.seal, this.sheet});

  final double size;
  final Color? seal;
  final Color? sheet;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _LogoPainter(seal ?? context.colors.primary, sheet ?? context.colors.onPrimary),
  );
}

class _LogoPainter extends CustomPainter {
  _LogoPainter(this.seal, this.sheet);

  final Color seal;
  final Color sheet;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    canvas.drawPath(svgPath(LogoPaths.seal), Paint()..color = seal);
    canvas.drawPath(svgPath(LogoPaths.base), Paint()..color = LembarColors.gold);
    canvas.drawPath(svgPath(LogoPaths.upright), Paint()..color = sheet);
  }

  @override
  bool shouldRepaint(_LogoPainter old) => old.seal != seal || old.sheet != sheet;
}

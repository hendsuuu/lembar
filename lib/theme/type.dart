import 'package:material_ui/material_ui.dart';

/// Two voices: Archivo, stretched wide, for amounts and screen titles;
/// Plus Jakarta Sans for everything else. Both are bundled variable fonts.
abstract final class AppType {
  static const textFamily = 'PlusJakartaSans';
  static const numberFamily = 'Archivo';

  static FontWeight _weight(int w) => FontWeight.values[(w ~/ 100) - 1];

  static TextStyle text(double size, {int weight = 400, Color? color, double? height}) => TextStyle(
    fontFamily: textFamily,
    fontSize: size,
    fontWeight: _weight(weight),
    fontVariations: [FontVariation('wght', weight.toDouble())],
    color: color,
    height: height,
  );

  static TextStyle number(
    double size, {
    int weight = 600,
    Color? color,
    double width = 116,
    double? height,
    double? spacing,
  }) => TextStyle(
    fontFamily: numberFamily,
    fontSize: size,
    fontWeight: _weight(weight),
    fontVariations: [FontVariation('wght', weight.toDouble()), FontVariation('wdth', width)],
    fontFeatures: const [FontFeature.tabularFigures()],
    letterSpacing: spacing ?? -.01 * size,
    color: color,
    height: height,
  );
}

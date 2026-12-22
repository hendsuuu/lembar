import 'package:material_ui/material_ui.dart';

import 'tokens.dart';
import 'type.dart';

ThemeData lembarTheme(Brightness brightness) {
  final c = brightness == Brightness.dark ? LembarColors.dark : LembarColors.light;
  final scheme = ColorScheme.fromSeed(seedColor: LembarColors.light.primary, brightness: brightness).copyWith(
    primary: c.primary,
    onPrimary: c.onPrimary,
    surface: c.card,
    onSurface: c.ink,
    onSurfaceVariant: c.muted,
    outlineVariant: c.line,
    error: c.danger,
  );
  return ThemeData(
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.background,
    fontFamily: AppType.textFamily,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    extensions: [c],
    sliderTheme: SliderThemeData(
      activeTrackColor: c.primary,
      inactiveTrackColor: c.soft,
      thumbColor: c.primary,
      trackHeight: 6,
      overlayColor: c.primary.withValues(alpha: .12),
      activeTickMarkColor: Colors.transparent,
      inactiveTickMarkColor: Colors.transparent,
    ),
  );
}

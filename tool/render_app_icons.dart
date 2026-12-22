// Draws the launcher and web icons from the logo paths used in the app.
// Usage: flutter test tool/render_app_icons.dart
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:lembar/icons/icons.dart';
import 'package:lembar/icons/svg_path.dart';

const _green = Color(0xFF2BD08A);

/// [corner] and [mark] are fractions of the icon's width.
Future<void> _draw(String file, int size, {required double corner, required double mark}) async {
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder)..scale(size.toDouble());
  canvas.drawRRect(
    RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 1, 1), Radius.circular(corner)),
    Paint()..color = _green,
  );
  canvas
    ..translate((1 - mark) / 2, (1 - mark) / 2)
    ..scale(mark / 100)
    ..drawPath(svgPath(LogoPaths.seal), Paint()..color = const Color(0xFFFFFFFF))
    ..drawPath(svgPath(LogoPaths.base), Paint()..color = const Color(0xFFFFC83D))
    ..drawPath(svgPath(LogoPaths.upright), Paint()..color = const Color(0xFF067F54));
  final image = await recorder.endRecording().toImage(size, size);
  final png = await image.toByteData(format: ImageByteFormat.png);
  File(file).writeAsBytesSync(png!.buffer.asUint8List());
}

void main() {
  test('render icons', () async {
    const android = {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192};
    for (final MapEntry(key: density, value: size) in android.entries) {
      await _draw('android/app/src/main/res/mipmap-$density/ic_launcher.png', size, corner: .22, mark: .74);
    }
    await _draw('web/favicon.png', 32, corner: .22, mark: .86);
    for (final size in [192, 512]) {
      await _draw('web/icons/Icon-$size.png', size, corner: .22, mark: .74);
      await _draw('web/icons/Icon-maskable-$size.png', size, corner: 0, mark: .6);
    }
  });
}

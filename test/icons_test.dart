import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:lembar/icons/icon_spec.dart';
import 'package:lembar/icons/icons.dart';
import 'package:lembar/icons/svg_path.dart';

void main() {
  test('every icon parses and stays inside its 24 by 24 grid', () {
    const grid = Rect.fromLTRB(-.5, -.5, 24.5, 24.5);
    for (final (i, IconSpec icon) in LembarIcons.all.indexed) {
      final parts = [icon.back, icon.front, icon.detail, icon.line].nonNulls;
      expect(parts, isNotEmpty, reason: 'icon $i');
      for (final d in parts) {
        final bounds = parseSvgPath(d).getBounds();
        expect(grid.expandToInclude(bounds), grid, reason: 'icon $i: $d is $bounds');
      }
    }
  });

  test('smooth curves mirror the previous control point', () {
    final long = parseSvgPath('M0 0C0 5 5 10 10 10C15 10 20 5 20 0').getBounds();
    final short = parseSvgPath('M0 0C0 5 5 10 10 10S20 5 20 0').getBounds();
    expect(short, long);
  });

  test('unknown commands are reported', () {
    expect(() => parseSvgPath('M0 0T5 5'), throwsFormatException);
  });
}

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lembar/app.dart';
import 'package:lembar/data/store.dart';
import 'package:material_ui/material_ui.dart';

const phone = Size(390, 844);

Future<void> loadFonts() async {
  for (final (family, file) in const [('Archivo', 'Archivo'), ('PlusJakartaSans', 'PlusJakartaSans')]) {
    final bytes = await File('assets/fonts/$file.ttf').readAsBytes();
    await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  }
}

/// Pumps the app at phone size and lets the opening animation finish.
Future<LembarStore> pumpApp(
  WidgetTester tester,
  Widget home, {
  Size size = phone,
  bool dark = false,
  double textScale = 1,
  Duration settle = const Duration(seconds: 2),
}) async {
  tester.view
    ..physicalSize = size * 2
    ..devicePixelRatio = 2;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final store = LembarStore();
  if (dark) store.toggleDark();
  await tester.pumpWidget(LembarApp(store: store, home: home));
  await tester.pump(const Duration(milliseconds: 16));
  await tester.pump(settle);
  await tester.pump(settle);
  return store;
}

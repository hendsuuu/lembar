import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lembar/core/motion.dart';
import 'package:material_ui/material_ui.dart';

import 'stage.dart';

const fps = 60;
const _frame = Duration(microseconds: 1000000 ~/ fps);

/// Steps a scene one frame at a time and hands every frame to ffmpeg, so the
/// result is smooth no matter how slowly the frames are drawn.
class Recorder {
  Recorder(this.tester, this.output);

  final WidgetTester tester;

  /// Without a file the scene still plays, which is enough to test the script.
  final File? output;
  final boundary = GlobalKey();
  final finger = Finger();
  final clock = ValueNotifier(0.0);
  Process? _ffmpeg;
  int _frames = 0;

  double get now => _frames / fps;

  Future<void> start() async {
    final file = output;
    if (file == null) return;
    file.parent.createSync(recursive: true);
    await tester.runAsync(() async {
      _ffmpeg = await Process.start('ffmpeg', [
        ...['-hide_banner', '-loglevel', 'error', '-y'],
        ...['-f', 'rawvideo', '-pix_fmt', 'rgba', '-s', '${stageSize.width.toInt()}x${stageSize.height.toInt()}'],
        ...['-r', '$fps', '-i', '-'],
        // Lossless with alpha: the sliding edge is composited afterwards.
        ...['-c:v', 'ffv1', '-level', '3', '-slices', '12', '-threads', '4', '-pix_fmt', 'gbrap', file.path],
      ]);
      _ffmpeg!.stderr.transform(utf8.decoder).listen(stderr.write);
    });
  }

  Future<void> _step() async {
    _frames++;
    clock.value = now;
    await tester.pump(_frame);
    final process = _ffmpeg;
    if (process == null) return;
    await tester.runAsync(() async {
      final bytes = await capture(ui.ImageByteFormat.rawStraightRgba);
      process.stdin.add(bytes);
      await process.stdin.flush();
    });
  }

  Future<List<int>> capture(ui.ImageByteFormat format) async {
    final render = boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await render.toImage();
    final data = await image.toByteData(format: format);
    image.dispose();
    return data!.buffer.asUint8List();
  }

  Future<void> until(double seconds) async {
    while (now < seconds) {
      await _step();
    }
  }

  Future<void> wait(double seconds) => until(now + seconds);

  Future<void> _press(double from, double to, double seconds) async {
    final frames = (seconds * fps).round();
    for (var i = 1; i <= frames; i++) {
      finger.press = from + (to - from) * Curves.easeOut.transform(i / frames);
      await _step();
    }
  }

  Future<void> tap(Finder target) async {
    finger.at = tester.getCenter(target.first);
    await _press(0, 1, .13);
    final gesture = await tester.startGesture(finger.at);
    await _step();
    await _step();
    await gesture.up();
    await _press(1, 0, .16);
  }

  /// Drags through [stops], given as offsets on the stage, easing between them.
  Future<void> drag(Offset from, List<(Offset, double)> stops, {bool showFinger = true}) async {
    finger.at = from;
    if (showFinger) await _press(0, 1, .16);
    final gesture = await tester.startGesture(from);
    var start = from;
    for (final (stop, seconds) in stops) {
      final frames = (seconds * fps).round();
      for (var i = 1; i <= frames; i++) {
        finger.at = Offset.lerp(start, stop, Curves.easeInOutCubic.transform(i / frames))!;
        await gesture.moveTo(finger.at);
        await _step();
      }
      start = stop;
    }
    await gesture.up();
    if (showFinger) await _press(1, 0, .2);
  }

  /// Scrolls the page under [inside] by [distance] logical pixels.
  Future<void> scroll(Finder inside, double distance, double seconds) async {
    final position = Scrollable.of(tester.element(inside.first)).position;
    final from = position.pixels;
    final to = (from + distance).clamp(0.0, position.maxScrollExtent);
    final frames = (seconds * fps).round();
    for (var i = 1; i <= frames; i++) {
      position.jumpTo(from + (to - from) * Curves.easeInOutCubic.transform(i / frames));
      await _step();
    }
  }

  Future<void> finish() async {
    final process = _ffmpeg;
    if (process != null) {
      await tester.runAsync(() async {
        await process.stdin.close();
        final code = await process.exitCode;
        if (code != 0) throw StateError('ffmpeg stopped with code $code');
      });
    }
    // Lets toasts and other short timers run out.
    await tester.pump(const Duration(seconds: 5));
  }
}

/// Progress of an entrance that begins at [start] and lasts [length] seconds.
double enter(double now, double start, [double length = .7]) => ((now - start) / length).clamp(0.0, 1.0);

/// [enter] with the app's own settling curve.
double settle(double now, double start, [double length = .7]) => Motion.settle.transform(enter(now, start, length));

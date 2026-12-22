import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// A [CustomPaint] for artwork made of thousands of line segments. While the
/// painter holds still, the drawing is kept as a bitmap, so scrolling and page
/// transitions copy one image instead of stroking every line again.
class FrozenPaint extends StatefulWidget {
  const FrozenPaint({super.key, required this.painter, this.size = Size.zero, this.settle = Duration.zero});

  final CustomPainter painter;
  final Size size;

  /// How long the painter must stay unchanged first. Animated art needs some,
  /// or every frame would create its own bitmap.
  final Duration settle;

  @override
  State<FrozenPaint> createState() => _FrozenPaintState();
}

class _FrozenPaintState extends State<FrozenPaint> {
  late final _snapshot = SnapshotController(allowSnapshotting: widget.settle == Duration.zero);

  // Android may drop GPU images while the app is in the background.
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(onResume: _snapshot.clear);
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _lifecycle;
    _freezeSoon();
  }

  @override
  void didUpdateWidget(FrozenPaint old) {
    super.didUpdateWidget(old);
    if (!widget.painter.shouldRepaint(old.painter)) return;
    _snapshot.clear();
    _freezeSoon();
  }

  void _freezeSoon() {
    if (widget.settle == Duration.zero) return;
    _snapshot.allowSnapshotting = false;
    _timer?.cancel();
    _timer = Timer(widget.settle, () => _snapshot.allowSnapshotting = true);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    _snapshot.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SnapshotWidget(
    controller: _snapshot,
    autoresize: true,
    child: CustomPaint(size: widget.size, painter: widget.painter),
  );
}

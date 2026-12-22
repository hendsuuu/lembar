import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Shared timing. Charts draw once when opened, then stay still.
abstract final class Motion {
  static const settle = Cubic(.2, .8, .2, 1);
  static const draw = Cubic(.45, .05, .2, 1);
  static const stack = Cubic(.2, .85, .25, 1);

  static const quick = Duration(milliseconds: 200);
  static const page = Duration(milliseconds: 280);
  static const bars = Duration(milliseconds: 900);
  static const line = Duration(milliseconds: 1000);

  static bool reduced(BuildContext context) => MediaQuery.disableAnimationsOf(context);

  static Duration of(BuildContext context, Duration d) => reduced(context) ? Duration.zero : d;
}

/// Runs one 0 to 1 pass when first built. Jumps to 1 when the phone asks for
/// reduced motion. Change [replay] to run it again.
class Reveal extends StatefulWidget {
  const Reveal({
    super.key,
    required this.builder,
    this.duration = Motion.bars,
    this.delay = Duration.zero,
    this.curve = Curves.linear,
    this.replay,
  });

  final Widget Function(BuildContext context, double t) builder;
  final Duration duration;
  final Duration delay;
  final Curve curve;
  final Object? replay;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.delay + widget.duration,
  );
  bool _started = false;

  void _run() {
    if (Motion.reduced(context)) {
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _run();
  }

  @override
  void didUpdateWidget(Reveal old) {
    super.didUpdateWidget(old);
    if (old.replay != widget.replay) _run();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = (widget.delay + widget.duration).inMicroseconds;
    final start = total == 0 ? 0.0 : widget.delay.inMicroseconds / total;
    final curve = Interval(start, 1, curve: widget.curve);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => widget.builder(context, curve.transform(_controller.value)),
    );
  }
}

/// Progress of item [index] of [count] inside a staggered 0 to 1 pass.
double stagger(double t, int index, int count, {double span = .66}) {
  final step = count < 2 ? 0.0 : math.min(.045, (1 - span) / (count - 1));
  return Motion.settle.transform(((t - index * step) / span).clamp(0.0, 1.0));
}

/// Fades and lifts its child into place.
class RiseIn extends StatelessWidget {
  const RiseIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 500),
  });

  final Widget child;
  final Duration delay;
  final Duration duration;

  @override
  Widget build(BuildContext context) => Reveal(
    delay: delay,
    duration: duration,
    curve: Motion.settle,
    builder: (context, t) => Opacity(
      opacity: t.clamp(0, 1),
      child: Transform.translate(offset: Offset(0, 12 * (1 - t)), child: child),
    ),
  );
}

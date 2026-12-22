import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../core/motion.dart';
import '../data/models.dart';
import '../icons/icon_spec.dart';
import '../icons/icons.dart';
import '../icons/lembar_icon.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import 'pressable.dart';

/// Space above the first line of a screen, status bar included.
double topInset(BuildContext context, double design) => math.max(design, MediaQuery.paddingOf(context).top + 12);

double bottomInset(BuildContext context, double design) =>
    math.max(design, MediaQuery.viewPaddingOf(context).bottom + 12);

/// White rounded surface.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(color: context.colors.card, borderRadius: BorderRadius.circular(20)),
    child: child,
  );
}

/// Section heading inside a screen.
class Heading extends StatelessWidget {
  const Heading(this.text, {super.key, this.size = 17});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) =>
      Semantics(header: true, child: Text(text, style: AppType.text(size, weight: 700)));
}

/// Quiet supporting text.
class Muted extends StatelessWidget {
  const Muted(this.text, {super.key, this.size = 13, this.height, this.align, this.weight = 400});

  final String text;
  final double size;
  final double? height;
  final TextAlign? align;
  final int weight;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: align,
    style: AppType.text(size, weight: weight, color: context.colors.muted, height: height),
  );
}

/// Quiet sentence with one amount picked out in ink.
class MutedWithFigure extends StatelessWidget {
  const MutedWithFigure({super.key, required this.before, required this.figure, this.after = '', this.size = 13});

  final String before;
  final String figure;
  final String after;
  final double size;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      style: AppType.text(size, color: context.colors.muted, height: 1.5),
      children: [
        TextSpan(text: '$before '),
        TextSpan(
          text: figure,
          style: AppType.number(size, color: context.colors.ink),
        ),
        TextSpan(text: after),
      ],
    ),
  );
}

/// Large figure that never wraps; it shrinks on narrow phones instead.
class Figure extends StatelessWidget {
  const Figure(this.text, {super.key, required this.size, this.color, this.weight = 700});

  final String text;
  final double size;
  final Color? color;
  final int weight;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: Text(
      text,
      maxLines: 1,
      style: AppType.number(size, weight: weight, color: color),
    ),
  );
}

/// Hero amount with a small raised "Rp".
class HeroAmount extends StatelessWidget {
  const HeroAmount(
    this.text, {
    super.key,
    required this.size,
    required this.prefixSize,
    required this.lift,
    this.color,
  });

  final String text;
  final double size;
  final double prefixSize;
  final double lift;
  final Color? color;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Transform.translate(
          offset: Offset(0, -lift),
          child: Text('Rp', style: AppType.number(prefixSize, color: color)),
        ),
        const SizedBox(width: 6),
        Text(text, maxLines: 1, style: AppType.number(size, weight: 700, color: color, height: 1.1)),
      ],
    ),
  );
}

/// Counts from the last value to the new one.
class CountTo extends StatelessWidget {
  const CountTo(this.value, {super.key, required this.builder, this.from});

  final int value;

  /// First value shown. Defaults to 90% of [value].
  final double? from;
  final Widget Function(int value) builder;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: from ?? value * .9, end: value.toDouble()),
    duration: Motion.of(context, Motion.bars),
    curve: Curves.easeOutCubic,
    builder: (_, v, _) => builder(v.round()),
  );
}

class IconButton44 extends StatelessWidget {
  const IconButton44(
    this.icon, {
    super.key,
    required this.label,
    required this.onTap,
    this.size = 22,
    this.lineWidth = 1.8,
  });

  final IconSpec icon;
  final String label;
  final VoidCallback onTap;
  final double size;
  final double lineWidth;

  @override
  Widget build(BuildContext context) => Pressable(
    label: label,
    onTap: onTap,
    child: SizedBox.square(
      dimension: 44,
      child: Center(
        child: LembarIcon(icon, size: size, lineWidth: lineWidth),
      ),
    ),
  );
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton(
    this.label, {
    super.key,
    required this.onTap,
    this.height = 56,
    this.size = 16,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onTap;
  final double height;
  final double size;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = onTap != null;
    return Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Motion.of(context, Motion.quick),
        width: expand ? double.infinity : null,
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 28),
        decoration: BoxDecoration(color: enabled ? c.primary : c.soft, borderRadius: BorderRadius.circular(height / 2)),
        child: Center(
          widthFactor: expand ? null : 1,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppType.text(size, weight: 700, color: enabled ? c.onPrimary : c.muted),
          ),
        ),
      ),
    );
  }
}

/// Pill with two or three choices.
class Segmented<T> extends StatelessWidget {
  const Segmented({super.key, required this.options, required this.value, required this.onChanged});

  final List<(T, String)> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: c.soft, borderRadius: BorderRadius.circular(26)),
      child: Row(
        children: [
          for (final (id, label) in options)
            Expanded(
              child: Pressable(
                selected: id == value,
                onTap: () => onChanged(id),
                child: AnimatedContainer(
                  duration: Motion.of(context, Motion.quick),
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: id == value ? c.card : c.card.withValues(alpha: 0),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Text(label, style: AppType.text(14, weight: 700, color: id == value ? c.ink : c.muted)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Text link with an arrow, as used in card headers.
class TextLink extends StatelessWidget {
  const TextLink(this.label, {super.key, required this.onTap, this.arrow = false, this.size = 13, this.weight = 600});

  final String label;
  final VoidCallback onTap;
  final bool arrow;
  final double size;
  final int weight;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: AppType.text(size, weight: weight)),
          if (arrow) ...[const SizedBox(width: 2), const LembarIcon(LembarIcons.right, size: 16, lineWidth: 2)],
        ],
      ),
    ),
  );
}

/// Thin progress bar that grows once. Over-budget bars are hatched, so the
/// state does not rely on colour alone.
class Meter extends StatelessWidget {
  const Meter({super.key, required this.value, required this.color, this.hatched = false, this.delay = Duration.zero});

  final double value;
  final Color color;
  final bool hatched;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        height: 8,
        width: double.infinity,
        child: ColoredBox(
          color: c.soft,
          child: Reveal(
            delay: delay,
            duration: const Duration(milliseconds: 700),
            curve: Motion.settle,
            builder: (context, t) => TweenAnimationBuilder<double>(
              tween: Tween(end: value.clamp(0, 1)),
              duration: Motion.of(context, Motion.page),
              builder: (_, v, _) => CustomPaint(painter: _MeterPainter(v * t, color, hatched ? c.card : null)),
            ),
          ),
        ),
      ),
    );
  }
}

class _MeterPainter extends CustomPainter {
  _MeterPainter(this.value, this.color, this.hatch);

  final double value;
  final Color color;
  final Color? hatch;

  @override
  void paint(Canvas canvas, Size size) {
    final bar = RRect.fromLTRBR(0, 0, size.width * value, size.height, const Radius.circular(4));
    canvas.drawRRect(bar, Paint()..color = color);
    if (hatch case final h?) {
      canvas.clipRRect(bar);
      final paint = Paint()
        ..color = h.withValues(alpha: .55)
        ..strokeWidth = 4;
      for (var x = -size.height; x < size.width; x += 9 * math.sqrt2) {
        canvas.drawLine(Offset(x, size.height + 2), Offset(x + size.height + 4, -2), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_MeterPainter old) => old.value != value || old.color != color || old.hatch != hatch;
}

/// One ledger line.
class EntryTile extends StatelessWidget {
  const EntryTile(this.entry, {super.key, required this.onTap, this.caption, this.badgeSize = 44, this.padding = 12});

  final Entry entry;
  final VoidCallback onTap;

  /// Defaults to time and wallet.
  final String? caption;
  final double badgeSize;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: padding),
        child: Row(
          children: [
            SealBadge(entry.badge, color: entry.category.color(c), size: badgeSize),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppType.text(15, weight: 600)),
                  const SizedBox(height: 2),
                  Muted(caption ?? '${Fmt.time(entry.at)}, ${entry.wallet.label}', size: 12),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(Fmt.signed(entry.amount), style: AppType.number(15, color: entry.isIncome ? c.primary : c.ink)),
          ],
        ),
      ),
    );
  }
}

/// Centered title with a back button, for screens above the tabs.
class SubPage extends StatelessWidget {
  const SubPage({super.key, required this.title, required this.children, this.trailing, this.footer, this.top = 8});

  final String title;
  final List<Widget> children;
  final Widget? trailing;
  final Widget? footer;
  final double top;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(12, topInset(context, 52), 12, 8),
          child: Row(
            children: [
              IconButton44(
                LembarIcons.left,
                label: 'Kembali',
                size: 24,
                lineWidth: 2,
                onTap: () => Navigator.of(context).maybePop(),
              ),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.text(17, weight: 700),
                  ),
                ),
              ),
              trailing ?? const SizedBox(width: 44),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(20, top, 20, footer == null ? bottomInset(context, 28) : 28),
            children: children,
          ),
        ),
        ?footer,
      ],
    ),
  );
}

/// Title row and controls that stay put above a scrolling tab.
class TabPage extends StatelessWidget {
  const TabPage({super.key, required this.title, this.action, this.controls, required this.body});

  final String title;
  final Widget? action;
  final Widget? controls;
  final Widget body;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: EdgeInsets.fromLTRB(20, topInset(context, 56), 20, 12),
        child: Column(
          children: [
            SizedBox(
              height: 44,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Semantics(header: true, child: Text(title, style: AppType.number(28, weight: 700))),
                  ?action,
                ],
              ),
            ),
            if (controls case final controls?) ...[const SizedBox(height: 10), controls],
          ],
        ),
      ),
      Expanded(child: body),
    ],
  );
}

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/motion.dart';
import '../icons/icon_spec.dart';
import '../icons/icons.dart';
import '../icons/lembar_icon.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';

OverlayEntry? _current;

/// Short confirmation above the bottom menu. A new one replaces the old one.
void showToast(BuildContext context, String message, {IconSpec icon = LembarIcons.check}) {
  final overlay = Navigator.of(context, rootNavigator: true).overlay!;
  _current?.remove();
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _Toast(
      message: message,
      icon: icon,
      onDone: () {
        if (_current != entry) return;
        entry.remove();
        _current = null;
      },
    ),
  );
  _current = entry;
  overlay.insert(entry);
}

/// For controls that exist in the design but have nothing behind them yet.
void showNotInDemo(BuildContext context, String feature) =>
    showToast(context, '$feature belum ada di versi demo', icon: LembarIcons.alert);

class _Toast extends StatefulWidget {
  const _Toast({required this.message, required this.icon, required this.onDone});

  final String message;
  final IconSpec icon;
  final VoidCallback onDone;

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> {
  late final Timer _timer = Timer(const Duration(milliseconds: 2400), widget.onDone);

  @override
  void initState() {
    super.initState();
    _timer;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Positioned(
      left: 20,
      right: 20,
      bottom: 104 + MediaQuery.viewPaddingOf(context).bottom,
      child: IgnorePointer(
        child: RiseIn(
          duration: const Duration(milliseconds: 300),
          child: Semantics(
            liveRegion: true,
            child: Container(
              constraints: const BoxConstraints(minHeight: 50),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(color: c.primary, borderRadius: BorderRadius.circular(25)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  LembarIcon(widget.icon, size: 18, color: c.onPrimary, knockout: c.primary, lineWidth: 2.4),
                  const SizedBox(width: 8),
                  Flexible(
                    child: DefaultTextStyle(
                      style: AppType.text(14, weight: 600, color: c.onPrimary),
                      child: Text(widget.message),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

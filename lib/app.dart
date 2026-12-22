import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'data/store.dart';
import 'nav.dart';
import 'screens/splash_screen.dart';
import 'theme/theme.dart';
import 'theme/tokens.dart';
import 'theme/type.dart';

class LembarApp extends StatefulWidget {
  const LembarApp({super.key, required this.store, this.home = const SplashScreen()});

  final LembarStore store;
  final Widget home;

  @override
  State<LembarApp> createState() => _LembarAppState();
}

class _LembarAppState extends State<LembarApp> {
  final _tab = ValueNotifier(AppTab.home);

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StoreScope(
    store: widget.store,
    child: TabScope(
      tab: _tab,
      child: Builder(
        builder: (context) => MaterialApp(
          title: 'Lembar',
          debugShowCheckedModeBanner: false,
          theme: lembarTheme(Brightness.light),
          darkTheme: lembarTheme(Brightness.dark),
          themeMode: context.store.dark ? ThemeMode.dark : ThemeMode.light,
          home: widget.home,
          builder: (context, child) => _Frame(child: child!),
        ),
      ),
    ),
  );
}

/// Status bar colours, a sane text scale, and a phone-width column on wide
/// windows such as a desktop browser.
class _Frame extends StatelessWidget {
  const _Frame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final icons = context.isDark ? Brightness.light : Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: icons,
        statusBarBrightness: context.isDark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: icons,
        systemNavigationBarContrastEnforced: false,
      ),
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: ColoredBox(
          color: c.soft,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: DefaultTextStyle(
                style: AppType.text(14, color: c.ink),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

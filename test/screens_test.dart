import 'package:flutter_test/flutter_test.dart';
import 'package:lembar/data/models.dart';
import 'package:lembar/data/seed.dart';
import 'package:lembar/screens/analytics_screen.dart';
import 'package:lembar/screens/bills_screen.dart';
import 'package:lembar/screens/category_screen.dart';
import 'package:lembar/screens/entry_screen.dart';
import 'package:lembar/screens/goal_screen.dart';
import 'package:lembar/screens/home_screen.dart';
import 'package:lembar/screens/notices_screen.dart';
import 'package:lembar/screens/onboarding_screen.dart';
import 'package:lembar/screens/pin_screen.dart';
import 'package:lembar/screens/plan_screen.dart';
import 'package:lembar/screens/profile_screen.dart';
import 'package:lembar/screens/record_screen.dart';
import 'package:lembar/screens/shell.dart';
import 'package:lembar/screens/splash_screen.dart';
import 'package:lembar/screens/transactions_screen.dart';
import 'package:lembar/screens/wallets_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

final _coffee = Seed.entries().lastWhere((e) => e.name == 'Kopi Senja').id;

final _screens = <String, (Widget, double)>{
  'splash': (const SplashScreen(), 844),
  'onboarding': (const OnboardingScreen(), 844),
  'pin': (const PinScreen(), 844),
  'beranda': (const Scaffold(body: HomeScreen()), 1390),
  'transaksi': (const Scaffold(body: TransactionsScreen()), 1440),
  'detail_transaksi': (EntryScreen(id: _coffee), 844),
  'catat': (const RecordScreen(), 844),
  'analitik': (const Scaffold(body: AnalyticsScreen()), 1905),
  'kategori': (const CategoryScreen(category: Category.food), 970),
  'anggaran': (const Scaffold(body: PlanScreen()), 1050),
  'target': (const Scaffold(body: PlanScreen(showGoals: true)), 760),
  'detail_target': (const GoalScreen(id: 'labuan-bajo'), 980),
  'tagihan': (const BillsScreen(), 975),
  'dompet': (const WalletsScreen(), 985),
  'notifikasi': (const NoticesScreen(), 844),
  'profil': (const ProfileScreen(), 952),
};

void main() {
  setUpAll(loadFonts);

  testWidgets('the clock stays readable when the home screen scrolls', (tester) async {
    await pumpApp(tester, const Scaffold(body: HomeScreen()));
    tester.view.padding = const FakeViewPadding(top: 80);
    await tester.pump();
    final page = Scrollable.of(tester.element(find.text('Total saldo'))).position;
    page.jumpTo(180);
    await tester.pump();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/beranda_gulir_hijau.png'));
    page.jumpTo(530);
    await tester.pump();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/beranda_gulir.png'));
  });

  for (final MapEntry(key: name, value: (screen, height)) in _screens.entries) {
    for (final dark in [false, true]) {
      if (dark && name == 'splash') continue;
      testWidgets('$name${dark ? ', dark' : ''} matches its picture', (tester) async {
        await pumpApp(
          tester,
          screen,
          size: Size(390, height),
          dark: dark,
          settle: Duration(milliseconds: name == 'splash' ? 1200 : 2000),
        );
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name${dark ? '_dark' : ''}.png'));
        if (name == 'splash') await tester.pump(const Duration(seconds: 2));
      });
    }
  }

  testWidgets('shell with the bottom menu matches its picture', (tester) async {
    await pumpApp(tester, const Shell());
    expect(find.text('Beranda'), findsOneWidget);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/shell.png'));
  });

  // Small phone, large phone, and enlarged text: nothing may overflow.
  for (final (label, size, scale) in const [
    ('small phone', Size(340, 640), 1.0),
    ('large phone', Size(440, 956), 1.0),
    ('large text', Size(360, 760), 1.3),
  ]) {
    for (final MapEntry(key: name, value: (screen, _)) in _screens.entries) {
      testWidgets('$name fits on a $label', (tester) async {
        await pumpApp(tester, screen, size: size, textScale: scale);
        expect(tester.takeException(), isNull);
        final scrollables = find.byType(Scrollable);
        if (scrollables.evaluate().isNotEmpty) {
          await tester.drag(scrollables.last, const Offset(0, -500), warnIfMissed: false);
          await tester.pump(const Duration(seconds: 2));
          expect(tester.takeException(), isNull);
        }
        await tester.pump(const Duration(seconds: 3));
      });
    }
  }
}

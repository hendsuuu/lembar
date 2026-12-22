import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lembar/core/clock.dart';
import 'package:lembar/data/models.dart';
import 'package:lembar/screens/pin_screen.dart';
import 'package:lembar/screens/record_screen.dart';
import 'package:lembar/screens/shell.dart';
import 'package:lembar/screens/splash_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void main() {
  setUpAll(loadFonts);

  Future<void> settle(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 1200));
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder.first);
    await tester.pump();
    await tester.tap(finder.first);
    await settle(tester);
  }

  Future<void> tapText(WidgetTester tester, String text) => tap(tester, find.text(text));
  Future<void> tapLabel(WidgetTester tester, Pattern label) => tap(tester, find.bySemanticsLabel(label));

  /// Lets toasts and other short timers run out.
  Future<void> finish(WidgetTester tester) => tester.pump(const Duration(seconds: 4));

  testWidgets('splash, introduction and PIN lead to the home screen', (tester) async {
    await pumpApp(tester, const SplashScreen());
    await settle(tester);
    expect(find.text('Semua dompet, satu tumpukan'), findsOneWidget);
    await tapText(tester, 'Lanjut');
    expect(find.text('Tahu ke mana uang pergi'), findsOneWidget);
    await tapText(tester, 'Lanjut');
    expect(find.text('Isi target sampai penuh'), findsOneWidget);
    await tapText(tester, 'Mulai');
    expect(find.text('Halo, Raka'), findsOneWidget);
    for (final n in '123456'.split('')) {
      await tester.tap(find.text(n));
      await tester.pump(const Duration(milliseconds: 60));
    }
    await settle(tester);
    expect(find.byType(PinScreen), findsNothing);
    expect(find.text('42.395.500'), findsOneWidget);
  });

  testWidgets('a recorded expense shows up everywhere', (tester) async {
    final store = await pumpApp(tester, const Shell());
    await tapLabel(tester, 'Catat transaksi');
    for (final key in ['4', '5', '000']) {
      await tester.tap(find.text(key));
      await tester.pump();
    }
    await tapText(tester, 'Transport');
    await tapText(tester, 'Simpan');
    expect(find.text('Tersimpan, Rp 45.000'), findsOneWidget);
    expect(find.text('42.350.500'), findsOneWidget);
    expect(find.text('Rp 130.000'), findsOneWidget);
    expect(find.text('Rp 197.000'), findsOneWidget);
    expect(store.entries.first.category, Category.transport);
    await finish(tester);
    await tapText(tester, 'Analitik');
    expect(find.text('Rp 5.630.000'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('income uses its own sources and can be backdated', (tester) async {
    final store = await pumpApp(tester, const RecordScreen());
    await tapText(tester, 'Masuk');
    expect(find.text('Makan & minum'), findsNothing);
    await tapText(tester, 'Proyek');
    await tester.tap(find.text('9'));
    await tester.tap(find.text('000'));
    await tapText(tester, 'Hari ini');
    await tapText(tester, '20');
    expect(find.text('20 Des'), findsOneWidget);
    await tapText(tester, 'Simpan');
    final entry = store.entries.firstWhere((e) => e.name == 'Proyek');
    expect((entry.amount, entry.at.dateOnly), (9000, DateTime(2026, 12, 20)));
    await finish(tester);
  });

  testWidgets('spending more than the wallet holds is refused', (tester) async {
    final store = await pumpApp(tester, const RecordScreen());
    for (final key in ['9', '000', '000']) {
      await tester.tap(find.text(key));
      await tester.pump();
    }
    expect(find.text('Saldo Dompet digital sisa 845.500'), findsOneWidget);
    await tapText(tester, 'Saldo Dompet digital sisa 845.500');
    expect(store.total, 42395500);
  });

  testWidgets('editing a transaction updates its receipt', (tester) async {
    final store = await pumpApp(tester, const Shell());
    await tapText(tester, 'Transaksi');
    await tapText(tester, 'Kopi Senja');
    expect(find.text('6 kali ke sini bulan ini'), findsOneWidget);
    await tapLabel(tester, 'Ubah transaksi');
    await tapLabel(tester, 'Hapus satu angka');
    await tapText(tester, 'Simpan');
    expect(find.text('−3.200'), findsOneWidget);
    expect(store.balance(Wallet.digital), 845500 + 28800);
    await finish(tester);
  });

  testWidgets('search and filters narrow the list, and clearing restores it', (tester) async {
    await pumpApp(tester, const Shell());
    await tapText(tester, 'Transaksi');
    await tester.enterText(find.byType(TextField), 'senja');
    await settle(tester);
    expect(find.text('Kopi Senja'), findsWidgets);
    expect(find.text('Apotek Sehat'), findsNothing);
    await tapText(tester, 'Masuk');
    expect(find.text('Tidak ada yang cocok'), findsOneWidget);
    await tapText(tester, 'Hapus saringan');
    expect(find.text('Apotek Sehat'), findsOneWidget);
  });

  testWidgets('moving money, saving for a goal and paying a bill', (tester) async {
    final store = await pumpApp(tester, const Shell());
    await tapText(tester, 'Pindah dana');
    await tapLabel(tester, 'Tukar arah');
    expect(find.text('Saldo Tunai tidak cukup'), findsOneWidget);
    await tapLabel(tester, 'Tukar arah');
    await tapText(tester, 'Pindahkan Rp 500.000');
    expect((store.balance(Wallet.main), store.balance(Wallet.cash)), (11980000, 820000));

    await finish(tester);
    await tapText(tester, 'Target');
    await tapText(tester, 'Tambah setoran');
    expect(find.text('73%'), findsOneWidget);
    expect(find.text('22 Desember'), findsOneWidget);
    await finish(tester);
    await tapLabel(tester, 'Kembali');

    await tapText(tester, 'Tagihan');
    await tapLabel(tester, 'Tandai Air lunas');
    await tester.drag(find.byType(Scrollable).last, const Offset(0, 600));
    await settle(tester);
    expect(find.text('Rp 160.000'), findsOneWidget);
    expect(store.spent(category: Category.bills), 1204000);
    await finish(tester);
  });

  testWidgets('wallets come forward when tapped and balances can be hidden', (tester) async {
    await pumpApp(tester, const Shell());
    expect(find.bySemanticsLabel(RegExp('Tunai, saldo Rp 320.000, bawa ke depan')), findsOneWidget);
    await tapText(tester, 'Tunai');
    expect(find.bySemanticsLabel(RegExp('Tunai, saldo Rp 320.000, buka dompet')), findsOneWidget);
    await tapLabel(tester, 'Sembunyikan saldo');
    expect(find.text('42.395.500'), findsNothing);
    expect(find.text('••••••'), findsNWidgets(4));
  });

  testWidgets('dark mode, reading notifications and locking', (tester) async {
    final store = await pumpApp(tester, const Shell());
    await tapLabel(tester, 'Notifikasi, 2 belum dibaca');
    await tapLabel(tester, 'Tandai semua sudah dibaca');
    expect(store.unreadNotices, 0);
    await tapLabel(tester, 'Kembali');
    await tapLabel(tester, 'Profil Raka');
    await tapText(tester, 'Mode gelap');
    expect(Theme.of(tester.element(find.text('Mode gelap'))).brightness, Brightness.dark);
    await tapText(tester, 'Kunci aplikasi');
    expect(find.text('Halo, Raka'), findsOneWidget);
  });

  testWidgets('export copies every transaction as CSV', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
      return null;
    });
    final store = await pumpApp(tester, const Shell());
    await tapLabel(tester, 'Profil Raka');
    await tapText(tester, 'Ekspor data');
    expect(copied!.split('\n').length, store.entries.length + 1);
    expect(copied, contains('2026-12-20 15.10,"Bioskop, 2 tiket",Hiburan,Dompet digital,-110000'));
    await finish(tester);
  });

  testWidgets('back returns to the home tab before leaving the app', (tester) async {
    await pumpApp(tester, const Shell());
    await tapText(tester, 'Rencana');
    expect(find.text('Sisa anggaran Desember'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('Total saldo'), findsOneWidget);
  });

  testWidgets('chart ranges and slices respond', (tester) async {
    await pumpApp(tester, const Shell());
    await tapText(tester, 'Analitik');
    await tapText(tester, 'Minggu');
    expect(find.text('Rp 1.602.000'), findsOneWidget);
    await tapText(tester, 'Tahun');
    expect(find.text('Rp 81.465.000'), findsOneWidget);
    await tapText(tester, 'Hiburan');
    expect(find.text('7,6% dari total'), findsOneWidget);
    await tapText(tester, 'Rincian Hiburan');
    expect(find.text('Batas 600 rb'), findsOneWidget);
  });

  testWidgets('reduced motion shows finished charts at once', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpApp(tester, const Shell(), settle: Duration.zero);
    expect(find.text('42.395.500'), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });
}

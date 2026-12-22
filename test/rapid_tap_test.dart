import 'package:flutter_test/flutter_test.dart';
import 'package:lembar/data/models.dart';
import 'package:lembar/screens/shell.dart';

import 'support.dart';

void main() {
  setUpAll(loadFonts);

  // Fast typists can hit several keys between two frames.
  for (final gap in [1, 16, 30]) {
    testWidgets('taps $gap ms apart all count', (tester) async {
      final store = await pumpApp(tester, const Shell());
      await tester.tap(find.bySemanticsLabel('Catat transaksi'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      final keys = [find.text('4'), find.text('000'), find.text('Simpan')].map(tester.getCenter).toList();
      for (final at in keys) {
        await tester.tapAt(at);
        await tester.pump(Duration(milliseconds: gap));
      }
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(store.balance(Wallet.digital), 845500 - 4000);
      await tester.pump(const Duration(seconds: 4));
    });
  }
}

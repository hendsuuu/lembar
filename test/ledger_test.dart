import 'package:flutter_test/flutter_test.dart';
import 'package:lembar/core/clock.dart';
import 'package:lembar/core/format.dart';
import 'package:lembar/data/models.dart';
import 'package:lembar/data/seed.dart';
import 'package:lembar/data/store.dart';

void main() {
  late LembarStore store;
  setUp(() => store = LembarStore());

  group('Seed matches the approved design', () {
    test('balances and month totals', () {
      expect(store.total, 42395500);
      expect(store.incomeThisMonth(), 11250000);
      expect(store.spent(), 5585000);
      expect(store.savedThisMonth, 5665000);
      expect(store.goalsTotal, store.balance(Wallet.savings));
    });

    test('spending per day', () {
      expect(store.dailySpend.map((v) => v ~/ 1000), [
        185, 95, 140, 210, 480, 265, 120, 88, 155, 850, 190, 520, 240, 75, 370, 110, 132, 285, 465, 310, 148, 152, //
      ]);
    });

    test('spending per category', () {
      List<int> of(Span s) => [for (final c in Category.spending) store.spentInCategory(s, c) ~/ 1000];
      expect(of(Span.week), [612, 385, 54, 205, 265, 81]);
      expect(of(Span.month), [1845, 1290, 1120, 685, 430, 215]);
      expect(of(Span.year), [26100, 17400, 17900, 9800, 6200, 4065]);
    });

    test('comparisons with the stretch before', () {
      expect((store.spentIn(Span.week), store.spentBefore(Span.week)), (1602000, 2400000));
      expect((store.spentIn(Span.month), store.spentBefore(Span.month)), (5585000, 6010000));
      expect((store.spentIn(Span.year), store.spentBefore(Span.year)), (81465000, 86900000));
    });

    test('closed months add up across categories', () {
      expect(History.november.fold(0, (a, b) => a + b), History.monthlySpend.last);
      for (var m = 0; m < 5; m++) {
        final sum = History.recentByCategory.values.fold(0, (a, months) => a + months[m]);
        expect(sum, History.monthlySpend[6 + m], reason: Fmt.month(7 + m));
      }
      expect(History.yearByCategory.values.fold(0, (a, b) => a + b), History.monthlySpend.fold(0, (a, b) => a + b));
    });

    test('budget, food groups, coffee visits, weekday', () {
      expect((store.budgetTotal, store.budgetLeft, store.safePerDay), (6800000, 1215000, 135000));
      expect(store.groupsIn(Category.food).map((g) => (g.name, g.count, g.amount ~/ 1000)), [
        ('Warung', 24, 640),
        ('Makan bersama', 3, 520),
        ('Kopi', 12, 378),
        ('Pesan antar', 6, 307),
      ]);
      final visits = store.entries.where((e) => e.name == 'Kopi Senja').toList();
      expect((visits.length, visits.fold(0, (a, e) => a - e.amount)), (6, 198000));
      final top = store.priciestWeekday;
      expect(
        (top.weekday, (top.average / 1000).round(), Fmt.decimal(top.timesWorkday)),
        (DateTime.saturday, 488, '2,4'),
      );
      final week = store.entries.where((e) => e.wallet == Wallet.digital && !e.at.isBefore(LembarStore.weekStart));
      expect(week.length, 9);
    });
  });

  group('Changes', () {
    test('recording an expense moves the wallet, month and budget', () {
      store.record(category: Category.food, wallet: Wallet.digital, amount: -45000, at: DemoClock.now);
      expect(store.balance(Wallet.digital), 800500);
      expect(store.total, 42350500);
      expect(store.spent(category: Category.food), 1890000);
      expect(store.budgetLeft, 1170000);
      expect(store.entries.first.amount, -45000);
    });

    test('recording income leaves spending alone', () {
      store.record(category: Category.income, wallet: Wallet.cash, amount: 200000, at: DemoClock.now);
      expect(store.balance(Wallet.cash), 520000);
      expect(store.spent(), 5585000);
      expect(store.incomeThisMonth(), 11450000);
    });

    test('editing an entry moves money between wallets', () {
      final old = store.entries.firstWhere((e) => e.name == 'Apotek Sehat');
      store.replace(
        Entry(id: old.id, name: old.name, category: old.category, at: old.at, wallet: Wallet.cash, amount: -40000),
      );
      expect(store.balance(Wallet.digital), 887500);
      expect(store.balance(Wallet.cash), 280000);
      expect(store.entries.where((e) => e.id == old.id).length, 1);
    });

    test('transfer keeps the total and refuses to overdraw', () {
      store.transfer(Wallet.main, Wallet.cash, 500000);
      expect((store.balance(Wallet.main), store.balance(Wallet.cash), store.total), (11980000, 820000, 42395500));
      expect(() => store.transfer(Wallet.cash, Wallet.main, 1000000), throwsArgumentError);
      expect(store.balance(Wallet.cash), 820000);
    });

    test('a deposit fills the goal and stays inside the total', () {
      store.deposit('labuan-bajo', 720000);
      expect(store.goal('labuan-bajo').saved, 5840000);
      expect(store.goalsTotal, store.balance(Wallet.savings));
      expect(store.total, 42395500);
    });

    test('paying a bill records it, undoing restores everything', () {
      final water = store.bills[1];
      store.toggleBill(water);
      expect((store.unpaidBills.length, store.spent(category: Category.bills)), (3, 1204000));
      expect(store.settledBills.map((e) => e.name), isNot(contains('Air')));
      store.toggleBill(water);
      expect((store.unpaidBills.length, store.spent(), store.total), (4, 5585000, 42395500));
    });
  });

  test('Indonesian formats', () {
    expect(Fmt.rupiah(42395500), 'Rp 42.395.500');
    expect(Fmt.signed(-32000), '${Fmt.minus}32.000');
    expect(Fmt.signed(1750000), '+1.750.000');
    expect((Fmt.millions(5585000), Fmt.millions(8000000)), ('5,6 jt', '8 jt'));
    expect(Fmt.daySection(DateTime(2026, 12, 22)), 'Hari ini, Selasa 22 Des');
  });
}

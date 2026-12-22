import 'package:flutter/widgets.dart';

import '../core/clock.dart';
import '../core/format.dart';
import '../icons/icon_spec.dart';
import 'models.dart';
import 'seed.dart';

enum Span { week, month, year }

/// All app state, kept in memory. Restarting the app restores the dummy data.
class LembarStore extends ChangeNotifier {
  LembarStore() : _entries = Seed.entries(), _balances = Map.of(Seed.balances), _goals = Seed.goals() {
    _sort();
  }

  final List<Entry> _entries;
  final Map<Wallet, int> _balances;
  final List<Goal> _goals;

  /// Bill to the ledger entry that paid it.
  final Map<Bill, int> _paidBills = {};
  int _nextId = 1000;

  bool _balancesHidden = false;
  bool _noticesRead = false;
  bool _dark = false;
  bool _fingerprint = true;

  // Settings

  bool get balancesHidden => _balancesHidden;
  bool get noticesRead => _noticesRead;
  bool get dark => _dark;
  bool get fingerprint => _fingerprint;
  int get unreadNotices => _noticesRead ? 0 : Seed.notices.where((n) => n.fresh).length;

  void toggleBalances() => _change(() => _balancesHidden = !_balancesHidden);
  void toggleDark() => _change(() => _dark = !_dark);
  void toggleFingerprint() => _change(() => _fingerprint = !_fingerprint);
  void readNotices() => _change(() => _noticesRead = true);

  // Ledger

  /// Newest first.
  List<Entry> get entries => List.unmodifiable(_entries);
  Entry? entry(int id) => _entries.where((e) => e.id == id).firstOrNull;
  int balance(Wallet wallet) => _balances[wallet]!;
  int get total => _balances.values.fold(0, (a, b) => a + b);

  void record({
    required Category category,
    required Wallet wallet,
    required int amount,
    required DateTime at,
    String? name,
    IconSpec? icon,
    String? group,
  }) => _change(() {
    _add(
      Entry(
        id: _nextId++,
        name: name ?? category.label,
        category: category,
        at: at,
        wallet: wallet,
        amount: amount,
        group: group,
        icon: icon,
      ),
    );
  });

  /// Swaps an entry for an edited version and moves the balances with it.
  void replace(Entry updated) => _change(() {
    _remove(updated.id);
    _add(updated);
  });

  bool canSpend(Wallet wallet, int amount) => balance(wallet) >= amount;

  void transfer(Wallet from, Wallet to, int amount) => _change(() => _move(from, to, amount));

  void _add(Entry e) {
    _entries.add(e);
    _balances[e.wallet] = _balances[e.wallet]! + e.amount;
    _sort();
  }

  void _remove(int id) {
    final e = entry(id);
    if (e == null) return;
    _entries.remove(e);
    _balances[e.wallet] = _balances[e.wallet]! - e.amount;
  }

  void _move(Wallet from, Wallet to, int amount) {
    if (from == to || !canSpend(from, amount)) {
      throw ArgumentError('Cannot move $amount from ${from.name} to ${to.name}');
    }
    _balances[from] = _balances[from]! - amount;
    _balances[to] = _balances[to]! + amount;
  }

  // Goals

  List<Goal> get goals => List.unmodifiable(_goals);
  Goal goal(String id) => _goals.firstWhere((g) => g.id == id);
  int get goalsTotal => _goals.fold(0, (sum, g) => sum + g.saved);

  /// Moves money from the main account to savings and inks it into the goal.
  void deposit(String goalId, int amount) => _change(() {
    _move(Wallet.main, Wallet.savings, amount);
    final i = _goals.indexWhere((g) => g.id == goalId);
    _goals[i] = _goals[i].deposit(DemoClock.now, amount);
  });

  // Bills

  List<Bill> get bills => Seed.bills;
  bool isPaid(Bill bill) => _paidBills.containsKey(bill);
  List<Bill> get unpaidBills => [
    for (final b in bills)
      if (!isPaid(b)) b,
  ];

  /// December bills that were already settled before today's list.
  List<Entry> get settledBills => [
    for (final e in _entries)
      if (e.category == Category.bills && !_paidBills.containsValue(e.id)) e,
  ];

  /// Paying records an expense; undoing it removes that expense again.
  void toggleBill(Bill bill) => _change(() {
    final paid = _paidBills.remove(bill);
    if (paid != null) {
      _remove(paid);
      return;
    }
    final id = _paidBills[bill] = _nextId++;
    _add(
      Entry(
        id: id,
        name: bill.name,
        category: Category.bills,
        at: DemoClock.now,
        wallet: Wallet.main,
        amount: -bill.amount,
        group: 'Langganan dan iuran',
      ),
    );
  });

  // Totals, all in rupiah

  static DateTime get weekStart => DemoClock.today.subtract(const Duration(days: 6));

  int spent({DateTime? from, DateTime? to, Category? category}) {
    final start = from ?? DemoClock.monthStart;
    final end = (to ?? DemoClock.today).add(const Duration(days: 1));
    var sum = 0;
    for (final e in _entries) {
      if (e.isIncome || (category != null && e.category != category)) continue;
      if (!e.at.isBefore(start) && e.at.isBefore(end)) sum -= e.amount;
    }
    return sum;
  }

  int spentOn(DateTime day) => spent(from: day, to: day);

  int incomeThisMonth({Wallet? wallet}) =>
      _entries.where((e) => e.isIncome && (wallet == null || e.wallet == wallet)).fold(0, (sum, e) => sum + e.amount);

  int get savedThisMonth => incomeThisMonth() - spent();

  /// Spending for each December day so far.
  List<int> get dailySpend => [for (var d = 1; d <= DemoClock.today.day; d++) spentOn(DateTime(2026, 12, d))];

  int get budgetTotal => Category.spending.fold(0, (sum, c) => sum + c.budget);
  int get budgetLeft => budgetTotal - spent();

  /// What can still be spent each remaining day without passing the budget.
  int get safePerDay => budgetLeft <= 0 ? 0 : budgetLeft ~/ DemoClock.daysLeftInMonth;

  int spentIn(Span span) => switch (span) {
    Span.week => spent(from: weekStart),
    Span.month => spent(),
    Span.year => History.monthlySpend.fold(0, (a, b) => a + b) * 1000 + spent(),
  };

  /// The same stretch one step back: last week, 1 to 22 November, or 2025.
  int spentBefore(Span span) => switch (span) {
    Span.week => spent(
      from: weekStart.subtract(const Duration(days: 7)),
      to: weekStart.subtract(const Duration(days: 1)),
    ),
    Span.month => History.november.take(DemoClock.today.day).fold(0, (a, b) => a + b) * 1000,
    Span.year => History.lastYear * 1000,
  };

  int spentInCategory(Span span, Category c) => switch (span) {
    Span.week => spent(from: weekStart, category: c),
    Span.month => spent(category: c),
    Span.year => History.yearByCategory[c]! * 1000 + spent(category: c),
  };

  /// Category totals, largest first.
  List<(Category, int)> ranking(Span span) =>
      [for (final c in Category.spending) (c, spentInCategory(span, c))]..sort((a, b) => b.$2.compareTo(a.$2));

  /// December spending inside a category, by group, largest first.
  List<({String name, int count, int amount})> groupsIn(Category c) {
    final groups = <String, (int, int)>{};
    for (final e in _entries.where((e) => e.category == c)) {
      final key = e.group ?? 'Tanpa rincian';
      final (count, amount) = groups[key] ?? (0, 0);
      groups[key] = (count + 1, amount - e.amount);
    }
    return [for (final g in groups.entries) (name: g.key, count: g.value.$1, amount: g.value.$2)]
      ..sort((a, b) => b.amount.compareTo(a.amount));
  }

  /// Average spending per weekday so far this month: the priciest one, and how
  /// many times a normal working day it costs.
  ({int weekday, int average, double timesWorkday}) get priciestWeekday {
    final sums = List.filled(8, 0), counts = List.filled(8, 0);
    final daily = dailySpend;
    for (var i = 0; i < daily.length; i++) {
      final w = DateTime(2026, 12, i + 1).weekday;
      sums[w] += daily[i];
      counts[w]++;
    }
    var top = 1;
    for (var w = 2; w <= 7; w++) {
      if (sums[w] * counts[top] > sums[top] * counts[w]) top = w;
    }
    int sumTo5(List<int> list) => [for (var w = 1; w <= 5; w++) list[w]].fold(0, (a, b) => a + b);
    final average = sums[top] / counts[top];
    return (weekday: top, average: average.round(), timesWorkday: average * sumTo5(counts) / sumTo5(sums));
  }

  String get csv => [
    'tanggal,nama,kategori,dompet,jumlah',
    for (final e in _entries)
      [
        '${e.at.toIso8601String().substring(0, 10)} ${Fmt.time(e.at)}',
        '"${e.name.replaceAll('"', '""')}"',
        e.category.label,
        e.wallet.label,
        e.amount,
      ].join(','),
  ].join('\n');

  void _sort() => _entries.sort((a, b) => b.at.compareTo(a.at));

  void _change(VoidCallback edit) {
    edit();
    notifyListeners();
  }
}

class StoreScope extends InheritedNotifier<LembarStore> {
  const StoreScope({super.key, required LembarStore store, required super.child}) : super(notifier: store);
}

extension StoreContext on BuildContext {
  /// Rebuilds the caller when anything changes.
  LembarStore get store => dependOnInheritedWidgetOfExactType<StoreScope>()!.notifier!;

  /// For callbacks: reads without listening.
  LembarStore get readStore => getInheritedWidgetOfExactType<StoreScope>()!.notifier!;
}

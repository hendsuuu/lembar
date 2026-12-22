import 'dart:ui';

import '../icons/icon_spec.dart';
import '../icons/icons.dart';
import '../theme/tokens.dart';

enum Category {
  food('Makan & minum', 'Makan', LembarIcons.food, 2200000),
  shopping('Belanja', 'Belanja', LembarIcons.bag, 1200000),
  bills('Tagihan', 'Tagihan', LembarIcons.bolt, 1400000),
  transport('Transport', 'Transport', LembarIcons.car, 900000),
  fun('Hiburan', 'Hiburan', LembarIcons.ticket, 600000),
  other('Lainnya', 'Lainnya', LembarIcons.shapes, 500000),
  income('Pemasukan', 'Masuk', LembarIcons.income, 0);

  const Category(this.label, this.shortLabel, this.icon, this.budget);

  final String label;
  final String shortLabel;
  final IconSpec icon;

  /// Monthly limit in rupiah.
  final int budget;

  static const spending = [food, shopping, bills, transport, fun, other];

  Color color(LembarColors c) => switch (this) {
    food => c.food,
    shopping => c.shopping,
    bills => c.bills,
    transport => c.transport,
    fun => c.fun,
    other => c.other,
    income => c.primary,
  };
}

enum Wallet {
  main('Rekening utama', 'LMB 4417 0826'),
  cash('Tunai', 'LMB 0001 0320'),
  digital('Dompet digital', 'LMB 0812 7730'),
  savings('Tabungan', 'LMB 9920 1145');

  const Wallet(this.label, this.serial);

  final String label;
  final String serial;
}

/// One line in the ledger. [amount] is in rupiah: negative leaves, positive arrives.
class Entry {
  const Entry({
    required this.id,
    required this.name,
    required this.category,
    required this.at,
    required this.wallet,
    required this.amount,
    this.group,
    this.icon,
    this.note,
  });

  final int id;
  final String name;
  final Category category;
  final DateTime at;
  final Wallet wallet;
  final int amount;

  /// Finer bucket inside a category, such as "Kopi" inside food.
  final String? group;
  final IconSpec? icon;
  final String? note;

  bool get isIncome => amount > 0;
  IconSpec get badge => icon ?? category.icon;
}

class Deposit {
  const Deposit(this.at, this.amount);

  final DateTime at;
  final int amount;
}

class Goal {
  const Goal({
    required this.id,
    required this.name,
    required this.saved,
    required this.target,
    required this.caption,
    required this.tint,
    required this.petals,
    required this.amplitude,
    required this.monthly,
    required this.deposits,
  });

  final String id;
  final String name;
  final int saved;
  final int target;
  final String caption;

  /// Shares its colour with this category.
  final Category tint;
  final int petals;
  final double amplitude;

  /// Suggested monthly deposit.
  final int monthly;
  final List<Deposit> deposits;

  int get remaining => target - saved;
  bool get isFull => saved >= target;
  double get progress => (saved / target).clamp(0, 1);

  Goal deposit(DateTime at, int amount) => Goal(
    id: id,
    name: name,
    saved: saved + amount,
    target: target,
    caption: caption,
    tint: tint,
    petals: petals,
    amplitude: amplitude,
    monthly: monthly,
    deposits: [Deposit(at, amount), ...deposits],
  );
}

class Bill {
  const Bill({required this.name, required this.due, required this.amount, this.automatic = false});

  final String name;
  final DateTime due;
  final int amount;
  final bool automatic;
}

enum NoticeTarget { plan, bills, transactions, goal, analytics }

class Notice {
  const Notice(this.title, this.body, this.when, this.icon, this.tint, this.target, {this.fresh = false});

  final String title;
  final String body;
  final String when;
  final IconSpec icon;
  final Category tint;
  final NoticeTarget target;
  final bool fresh;
}

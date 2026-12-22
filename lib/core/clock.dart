/// The demo runs on a fixed moment so the seeded data always reads as "today".
abstract final class DemoClock {
  static final DateTime now = DateTime(2026, 12, 22, 14, 5);
  static final DateTime today = DateTime(2026, 12, 22);
  static final DateTime monthStart = DateTime(2026, 12);
  static final DateTime monthEnd = DateTime(2026, 12, 31);

  static int get daysLeftInMonth => monthEnd.day - today.day;
}

extension DateOnly on DateTime {
  DateTime get dateOnly => DateTime(year, month, day);
  bool isSameDay(DateTime other) => year == other.year && month == other.month && day == other.day;
}

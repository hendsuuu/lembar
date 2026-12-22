import 'clock.dart';

/// Indonesian number and date formatting.
abstract final class Fmt {
  static const minus = '\u2212';

  static const _days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
  static const _daysShort = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
  static const _months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];
  static const _monthsShort = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];

  /// 1234567 -> 1.234.567 (sign dropped)
  static String number(num value) {
    final digits = value.abs().round().toString();
    final out = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) out.write('.');
      out.write(digits[i]);
    }
    return out.toString();
  }

  static String rupiah(num value) => 'Rp ${number(value)}';

  /// +1.750.000 or −32.000
  static String signed(num value) => '${value > 0 ? '+' : minus}${number(value)}';

  /// 5585000 -> 5,6 jt
  static String millions(num value) {
    if (value.abs() >= 1000 && value.abs() < 999500) return '${(value / 1000).round()} rb';
    final text = (value / 1e6).toStringAsFixed(1).replaceAll('.', ',');
    return '${text.endsWith(',0') ? text.substring(0, text.length - 2) : text} jt';
  }

  /// 7.1 -> 7,1
  static String decimal(num value, [int digits = 1]) => value.toStringAsFixed(digits).replaceAll('.', ',');

  /// Percent of a share: one decimal below 10, none above.
  static String percent(double value) => '${value < 10 ? decimal(value) : value.round()}%';

  static String weekday(DateTime d) => _days[d.weekday - 1];
  static String weekdayShort(DateTime d) => _daysShort[d.weekday - 1];
  static String month(int month) => _months[month - 1];
  static String monthShort(int month) => _monthsShort[month - 1];
  static String dayMonth(DateTime d) => '${d.day} ${monthShort(d.month)}';
  static String dayMonthLong(DateTime d) => '${d.day} ${month(d.month)}';
  static String time(DateTime d) => '${d.hour.toString().padLeft(2, '0')}.${d.minute.toString().padLeft(2, '0')}';

  /// "Hari ini", "Kemarin" or "20 Des"
  static String relativeDay(DateTime d) {
    final days = DemoClock.today.difference(d.dateOnly).inDays;
    return switch (days) {
      0 => 'Hari ini',
      1 => 'Kemarin',
      _ => dayMonth(d),
    };
  }

  /// Section title in the transaction list.
  static String daySection(DateTime d) {
    final base = '${weekday(d)} ${dayMonth(d)}';
    return d.isSameDay(DemoClock.today) ? 'Hari ini, $base' : base;
  }
}

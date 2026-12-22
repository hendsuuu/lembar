import '../icons/icon_spec.dart';
import '../icons/icons.dart';
import 'models.dart';

/// Dummy data for the demo persona, Raka Pradana. Every December figure in the
/// app is computed from [entries]; test/ledger_test.dart checks the totals.
abstract final class Seed {
  static const balances = {
    Wallet.main: 12480000,
    Wallet.cash: 320000,
    Wallet.digital: 845500,
    Wallet.savings: 28750000,
  };

  static List<Entry> entries() {
    var id = 0;
    Entry e(
      int day,
      String time,
      String name,
      Category category,
      int thousands,
      Wallet wallet, {
      String? group,
      IconSpec? icon,
      String? note,
    }) {
      final [hour, minute] = time.split('.').map(int.parse).toList();
      return Entry(
        id: ++id,
        name: name,
        category: category,
        at: DateTime(2026, 12, day, hour, minute),
        wallet: wallet,
        amount: thousands * 1000,
        group: group,
        icon: icon,
        note: note,
      );
    }

    Entry stall(int day, String time, String name, int k, [Wallet w = Wallet.cash]) =>
        e(day, time, name, Category.food, -k, w, group: 'Warung');
    Entry coffee(int day, String time, String name, int k, {Wallet w = Wallet.digital, String? note}) =>
        e(day, time, name, Category.food, -k, w, group: 'Kopi', icon: LembarIcons.coffee, note: note);
    Entry delivery(int day, String time, String name, int k) =>
        e(day, time, name, Category.food, -k, Wallet.digital, group: 'Pesan antar');
    Entry dinner(int day, String time, String name, int k) =>
        e(day, time, name, Category.food, -k, Wallet.main, group: 'Makan bersama', icon: LembarIcons.restaurant);
    Entry train(int day, String time, int k, [Wallet w = Wallet.main]) =>
        e(day, time, 'KRL dan ojek', Category.transport, -k, w, group: 'KRL dan ojek', icon: LembarIcons.train);
    Entry shop(int day, String time, String name, int k, String group, IconSpec icon) =>
        e(day, time, name, Category.shopping, -k, Wallet.main, group: group, icon: icon);
    Entry bill(int day, String time, String name, int k, String group, [IconSpec? icon]) =>
        e(day, time, name, Category.bills, -k, Wallet.main, group: group, icon: icon);
    Entry fun(int day, String time, String name, int k, String group, {IconSpec? icon, Wallet w = Wallet.main}) =>
        e(day, time, name, Category.fun, -k, w, group: group, icon: icon);
    Entry other(int day, String time, String name, int k, String group, {IconSpec? icon, Wallet w = Wallet.cash}) =>
        e(day, time, name, Category.other, -k, w, group: group, icon: icon);

    const padang = 'Nasi Padang Uda Rizal', noodles = 'Mi ayam Pak Kumis', porridge = 'Bubur ayam depan gang';
    const canteen = 'Warteg Bahari', soup = 'Soto Bu Yati', senja = 'Kopi Senja', station = 'Kopi stasiun';

    return [
      e(1, '09.00', 'Gaji Desember', Category.income, 9500, Wallet.main, group: 'Gaji'),
      e(1, '07.20', 'Isi kartu tol', Category.transport, -100, Wallet.main, group: 'Tol dan parkir'),
      stall(1, '12.15', canteen, 25),
      coffee(1, '08.05', station, 30),
      other(1, '17.30', 'Potong rambut', 30, 'Perawatan diri'),
      coffee(2, '08.10', senja, 30),
      stall(2, '12.20', soup, 25),
      train(2, '07.50', 40),
      stall(3, '07.10', porridge, 22),
      stall(3, '12.25', canteen, 26),
      delivery(3, '19.15', 'Ayam geprek', 52),
      train(3, '07.45', 40),
      shop(4, '18.40', 'Perlengkapan mandi', 130, 'Kebutuhan rumah', LembarIcons.basket),
      stall(4, '12.05', noodles, 24),
      stall(4, '07.05', porridge, 21),
      train(4, '07.50', 35),
      bill(5, '10.00', 'Pulsa', 66, 'Pulsa'),
      coffee(5, '10.30', senja, 36),
      shop(5, '09.15', 'Belanja mingguan', 290, 'Kebutuhan rumah', LembarIcons.basket),
      stall(5, '13.00', soup, 23),
      stall(5, '19.00', canteen, 25),
      e(5, '15.20', 'Parkir dan tol', Category.transport, -40, Wallet.cash, group: 'Tol dan parkir'),
      dinner(6, '12.40', 'Makan siang keluarga', 140),
      fun(6, '08.00', 'Sewa lapangan badminton', 95, 'Olahraga', icon: LembarIcons.ball),
      coffee(6, '16.10', 'Kopi taman', 30, w: Wallet.cash),
      stall(7, '12.10', padang, 24),
      stall(7, '07.00', porridge, 21),
      e(7, '07.35', 'Isi bensin', Category.transport, -45, Wallet.cash, group: 'Bensin', icon: LembarIcons.fuel),
      coffee(7, '15.05', station, 30),
      stall(8, '12.15', noodles, 23),
      stall(8, '19.20', canteen, 25),
      train(8, '07.50', 40),
      coffee(9, '08.15', senja, 32),
      delivery(9, '19.40', 'Bakmi goreng', 53),
      stall(9, '12.30', soup, 25),
      train(9, '07.45', 45),
      bill(10, '09.00', 'Listrik', 485, 'Rumah'),
      bill(10, '09.05', 'Internet rumah', 365, 'Rumah'),
      shop(11, '18.20', 'Toko buku', 85, 'Buku', LembarIcons.book),
      stall(11, '12.10', noodles, 22),
      stall(11, '07.05', canteen, 23),
      train(11, '07.50', 30),
      coffee(11, '15.30', station, 30),
      dinner(12, '19.10', 'Makan malam teman kuliah', 180),
      shop(12, '14.30', 'Sepatu lari', 270, 'Pakaian', LembarIcons.bag),
      fun(12, '21.00', 'Karaoke', 70, 'Nonton dan musik', icon: LembarIcons.music),
      shop(13, '09.40', 'Belanja mingguan', 130, 'Kebutuhan rumah', LembarIcons.basket),
      delivery(13, '18.50', 'Nasi goreng', 56),
      other(13, '10.20', 'Vitamin', 54, 'Kesehatan', icon: LembarIcons.pill),
      coffee(14, '08.10', senja, 28),
      stall(14, '12.20', padang, 22),
      stall(14, '19.05', canteen, 25),
      bill(15, '09.00', 'Asuransi kesehatan', 150, 'Kesehatan'),
      other(15, '11.00', 'Donasi', 50, 'Donasi', w: Wallet.main),
      e(15, '17.10', 'Servis motor', Category.transport, -65, Wallet.cash, group: 'Perawatan motor'),
      delivery(15, '19.30', 'Ayam geprek', 49),
      stall(15, '12.15', soup, 26),
      coffee(15, '15.00', station, 30),
      stall(16, '12.10', canteen, 24),
      delivery(16, '19.25', 'Bakmi goreng', 47),
      train(16, '07.50', 39),
      stall(17, '12.20', noodles, 23),
      coffee(17, '15.10', station, 30, w: Wallet.cash),
      train(17, '07.45', 40),
      other(17, '18.00', 'Penatu', 39, 'Rumah'),
      e(18, '14.02', 'Desain logo, klien', Category.income, 1750, Wallet.main, group: 'Proyek'),
      coffee(18, '08.20', senja, 40, note: 'Dua es kopi susu'),
      stall(18, '12.15', soup, 25),
      delivery(18, '19.00', 'Nasi goreng', 50),
      shop(18, '17.15', 'Kado teman', 50, 'Hadiah', LembarIcons.bag),
      train(18, '07.50', 40),
      fun(18, '20.10', 'Tiket pameran', 80, 'Pameran'),
      shop(19, '09.20', 'Belanja mingguan', 245, 'Kebutuhan rumah', LembarIcons.basket),
      stall(19, '20.15', 'Sate Madura', 91),
      fun(19, '16.00', 'Patungan futsal', 75, 'Olahraga', icon: LembarIcons.ball, w: Wallet.digital),
      bill(19, '06.00', 'Langganan musik', 54, 'Langganan', LembarIcons.music),
      dinner(20, '19.40', 'Makan malam keluarga', 200),
      fun(20, '15.10', 'Bioskop, 2 tiket', 110, 'Nonton dan musik', w: Wallet.digital),
      shop(21, '17.25', 'Toko buku', 90, 'Buku', LembarIcons.book),
      train(21, '08.05', 36, Wallet.digital),
      stall(21, '12.10', noodles, 22),
      coffee(22, '08.12', senja, 32, note: 'Es kopi susu, sebelum rapat'),
      stall(22, '12.30', padang, 28, Wallet.digital),
      e(22, '07.40', 'Isi bensin', Category.transport, -50, Wallet.cash, group: 'Bensin', icon: LembarIcons.fuel),
      other(22, '13.05', 'Apotek Sehat', 42, 'Kesehatan', icon: LembarIcons.pill, w: Wallet.digital),
    ];
  }

  static List<Goal> goals() => [
    Goal(
      id: 'labuan-bajo',
      name: 'Labuan Bajo',
      saved: 5120000,
      target: 8000000,
      caption: 'dari 8 juta, Maret 2027',
      tint: Category.shopping,
      petals: 22,
      amplitude: 11,
      monthly: 720000,
      deposits: [
        for (final m in [11, 10, 9]) Deposit(DateTime(2026, m, 25), 720000),
      ],
    ),
    Goal(
      id: 'dana-darurat',
      name: 'Dana darurat',
      saved: 21000000,
      target: 30000000,
      caption: 'dari 30 juta, 6 bulan biaya hidup',
      tint: Category.income,
      petals: 16,
      amplitude: 13,
      monthly: 1500000,
      deposits: [
        for (final m in [11, 10, 9]) Deposit(DateTime(2026, m, 26), 1500000),
      ],
    ),
    Goal(
      id: 'laptop',
      name: 'Laptop baru',
      saved: 2630000,
      target: 15000000,
      caption: 'dari 15 juta, tanpa tenggat',
      tint: Category.transport,
      petals: 28,
      amplitude: 9,
      monthly: 600000,
      deposits: [
        for (final m in [11, 10]) Deposit(DateTime(2026, m, 27), 600000),
      ],
    ),
  ];

  static final bills = [
    Bill(name: 'Langganan film', due: DateTime(2026, 12, 25), amount: 65000, automatic: true),
    Bill(name: 'Air', due: DateTime(2026, 12, 27), amount: 84000),
    Bill(name: 'Iuran lingkungan', due: DateTime(2026, 12, 28), amount: 50000),
    Bill(name: 'Penyimpanan foto', due: DateTime(2026, 12, 30), amount: 45000, automatic: true),
  ];

  static const notices = [
    Notice(
      'Anggaran Belanja lewat Rp\u00a090.000',
      'Sisa anggaran Hiburan 170.000 bisa digeser ke sini.',
      'Hari ini, 08.15',
      LembarIcons.alert,
      Category.bills,
      NoticeTarget.plan,
      fresh: true,
    ),
    Notice(
      '3 hari lagi: Langganan film',
      'Rp 65.000 dibayar otomatis dari Rekening utama.',
      'Hari ini, 07.00',
      LembarIcons.receipt,
      Category.shopping,
      NoticeTarget.bills,
      fresh: true,
    ),
    Notice(
      'Rp 1.750.000 masuk',
      'Desain logo, klien. Dicatat ke Rekening utama.',
      '18 Des, 14.02',
      LembarIcons.income,
      Category.income,
      NoticeTarget.transactions,
    ),
    Notice(
      'Labuan Bajo lewat 60%',
      'Dengan setoran sekarang, target tercapai Maret 2027.',
      '25 Nov, 09.00',
      LembarIcons.flag,
      Category.transport,
      NoticeTarget.goal,
    ),
    Notice(
      'Laporan November siap',
      'Keluar Rp 7.180.000, paling banyak untuk makan.',
      '1 Des, 08.00',
      LembarIcons.analytics,
      Category.food,
      NoticeTarget.analytics,
    ),
  ];
}

/// Closed months. Only totals are kept, in thousands of rupiah.
abstract final class History {
  /// Spending per day in November 2026.
  static const november = [
    220, 130, 95, 180, 310, 240, 520, 410, 110, 860, 125, 160, 230, 540, 330, //
    140, 175, 120, 205, 260, 480, 170, 110, 95, 130, 160, 215, 290, 120, 50,
  ];

  /// Spending per month, January to November 2026.
  static const monthlySpend = [6400, 6100, 7900, 6700, 6300, 6850, 6900, 7450, 6800, 7300, 7180];

  /// Income per month, July to November 2026.
  static const recentIncome = [9500, 9500, 10700, 9500, 11000];

  /// Spending in all of 2025.
  static const lastYear = 86900;

  /// Spending per category, January to November 2026.
  static const yearByCategory = {
    Category.food: 24255,
    Category.shopping: 16110,
    Category.bills: 16780,
    Category.transport: 9115,
    Category.fun: 5770,
    Category.other: 3850,
  };

  /// Spending per category, July to November 2026.
  static const recentByCategory = {
    Category.food: [1900, 2100, 1950, 2160, 2050],
    Category.shopping: [1420, 1680, 1310, 1560, 1500],
    Category.bills: [1510, 1535, 1490, 1520, 1545],
    Category.transport: [880, 905, 840, 890, 870],
    Category.fun: [560, 640, 590, 610, 655],
    Category.other: [630, 590, 620, 560, 560],
  };
}

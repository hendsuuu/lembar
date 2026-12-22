import 'package:material_ui/material_ui.dart';

import 'core/motion.dart';
import 'data/models.dart';
import 'screens/bills_screen.dart';
import 'screens/category_screen.dart';
import 'screens/entry_screen.dart';
import 'screens/goal_screen.dart';
import 'screens/notices_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/pin_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/record_screen.dart';
import 'screens/shell.dart';
import 'screens/wallets_screen.dart';

enum AppTab { home, transactions, analytics, plan }

class TabScope extends InheritedNotifier<ValueNotifier<AppTab>> {
  const TabScope({super.key, required ValueNotifier<AppTab> tab, required super.child}) : super(notifier: tab);

  static ValueNotifier<AppTab> read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<TabScope>()!.notifier!;

  static AppTab watch(BuildContext context) => context.dependOnInheritedWidgetOfExactType<TabScope>()!.notifier!.value;
}

/// Every move between screens goes through here.
extension Go on BuildContext {
  /// Closes whatever is open on top and shows a tab.
  void goTab(AppTab tab) {
    TabScope.read(this).value = tab;
    Navigator.of(this).popUntil((route) => route.isFirst);
  }

  void openOnboarding() => _replace(const OnboardingScreen());
  void openPin() => _replace(const PinScreen());
  void openShell() {
    TabScope.read(this).value = AppTab.home;
    _replace(const Shell());
  }

  void openEntry(Entry entry) => _push(EntryScreen(id: entry.id));
  void openRecord({Entry? editing}) => _push(RecordScreen(editing: editing));
  void openCategory(Category category) => _push(CategoryScreen(category: category));
  void openGoal(String id) => _push(GoalScreen(id: id));
  void openBills() => _push(const BillsScreen());
  void openWallets() => _push(const WalletsScreen());
  void openNotices() => _push(const NoticesScreen());
  void openProfile() => _push(const ProfileScreen());

  /// Used by notifications, which may point at a tab or a screen.
  void openNotice(NoticeTarget target) => switch (target) {
    NoticeTarget.plan => goTab(AppTab.plan),
    NoticeTarget.transactions => goTab(AppTab.transactions),
    NoticeTarget.analytics => goTab(AppTab.analytics),
    NoticeTarget.bills => openBills(),
    NoticeTarget.goal => openGoal('labuan-bajo'),
  };

  void _push(Widget page) => Navigator.of(this).push(_fade(page));
  void _replace(Widget page) => Navigator.of(this).pushAndRemoveUntil(_fade(page), (_) => false);

  Route<void> _fade(Widget page) => PageRouteBuilder(
    transitionDuration: Motion.of(this, Motion.page),
    reverseTransitionDuration: Motion.of(this, Motion.quick),
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (_, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: child,
    ),
  );
}

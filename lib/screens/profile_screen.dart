import 'package:material_ui/material_ui.dart';

import '../core/motion.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../guilloche/guilloche.dart';
import '../guilloche/rosette.dart';
import '../icons/icon_spec.dart';
import '../icons/icons.dart';
import '../icons/lembar_icon.dart';
import '../nav.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import '../widgets/pressable.dart';
import '../widgets/toast.dart';
import '../widgets/ui.dart';
import 'analytics_screen.dart' show copyCsv;

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final store = context.store;
    final read = context.readStore;
    final waiting = store.unpaidBills.length;
    return SubPage(
      title: 'Profil',
      children: [
        Row(
          children: [
            Rosette(
              size: 84,
              rings: [(ringSpec(34, 6, 18, 5), c.primary)],
              strokeWidth: .8,
              progress: (_) => 1,
              child: CircleAvatar(
                radius: 25,
                backgroundColor: c.primary,
                child: Text('RP', style: AppType.text(17, weight: 700, color: c.onPrimary)),
              ),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [Heading('Raka Pradana', size: 20), SizedBox(height: 4), Muted('Mencatat sejak Juni 2024')],
              ),
            ),
          ],
        ),
        _Group('Keuangan', [
          _Row(LembarIcons.wallet, 'Dompet', detail: '${Wallet.values.length}', onTap: context.openWallets),
          _Row(
            LembarIcons.tag,
            'Kategori',
            detail: '${Category.spending.length}',
            onTap: () => context.goTab(AppTab.plan),
          ),
          _Row(
            LembarIcons.receipt,
            'Tagihan',
            detail: waiting > 0 ? '$waiting menunggu' : 'Lunas',
            onTap: context.openBills,
          ),
          _Row(LembarIcons.download, 'Ekspor data', onTap: () => copyCsv(context)),
        ]),
        _Group('Aplikasi', [
          _Row(LembarIcons.moon, 'Mode gelap', toggled: store.dark, onTap: read.toggleDark),
          _Row(LembarIcons.globe, 'Bahasa', detail: 'Indonesia', onTap: () => showNotInDemo(context, 'Pilihan bahasa')),
          _Row(LembarIcons.bell, 'Notifikasi', onTap: context.openNotices),
        ]),
        _Group('Keamanan', [
          _Row(
            LembarIcons.fingerprint,
            'Masuk dengan sidik jari',
            toggled: store.fingerprint,
            onTap: read.toggleFingerprint,
          ),
          _Row(LembarIcons.lock, 'Ganti PIN', onTap: () => showNotInDemo(context, 'Ganti PIN')),
        ]),
        const SizedBox(height: 20),
        Pressable(
          onTap: context.openPin,
          child: SizedBox(
            height: 54,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                LembarIcon(LembarIcons.logout, size: 20, lineWidth: 2, color: c.danger),
                const SizedBox(width: 10),
                Text('Kunci aplikasi', style: AppType.text(15, weight: 700, color: c.danger)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Group extends StatelessWidget {
  const _Group(this.title, this.rows);

  final String title;
  final List<_Row> rows;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 0, 8),
          child: Semantics(header: true, child: Muted(title, weight: 600)),
        ),
        Panel(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          child: Column(
            children: [
              for (final (i, row) in rows.indexed) ...[
                if (i > 0) Divider(height: 1, thickness: 1, color: context.colors.line),
                row,
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

/// Setting row: opens something, or flips a switch when [toggled] is set.
class _Row extends StatelessWidget {
  const _Row(this.icon, this.label, {required this.onTap, this.detail, this.toggled});

  final IconSpec icon;
  final String label;
  final VoidCallback onTap;
  final String? detail;
  final bool? toggled;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    toggled: toggled,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Row(
        children: [
          LembarIcon(icon, size: 25, color: context.colors.primary),
          const SizedBox(width: 14),
          Expanded(child: Text(label, style: AppType.text(15, weight: 500))),
          if (detail case final detail?) ...[Muted(detail), const SizedBox(width: 14)],
          if (toggled case final on?) _Switch(on) else const LembarIcon(LembarIcons.right, size: 17, lineWidth: 2),
        ],
      ),
    ),
  );
}

class _Switch extends StatelessWidget {
  const _Switch(this.on);

  final bool on;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AnimatedContainer(
      duration: Motion.of(context, const Duration(milliseconds: 250)),
      curve: Motion.settle,
      width: 48,
      height: 28,
      padding: const EdgeInsets.all(3),
      alignment: on ? Alignment.centerRight : Alignment.centerLeft,
      decoration: BoxDecoration(color: on ? c.primary : c.reference, borderRadius: BorderRadius.circular(14)),
      child: Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(color: c.card, shape: BoxShape.circle),
      ),
    );
  }
}

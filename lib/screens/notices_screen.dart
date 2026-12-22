import 'package:material_ui/material_ui.dart';

import '../core/motion.dart';
import '../data/models.dart';
import '../data/seed.dart';
import '../data/store.dart';
import '../icons/icons.dart';
import '../icons/lembar_icon.dart';
import '../nav.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import '../widgets/pressable.dart';
import '../widgets/ui.dart';

class NoticesScreen extends StatelessWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context) => SubPage(
    title: 'Notifikasi',
    trailing: IconButton44(LembarIcons.check, label: 'Tandai semua sudah dibaca', onTap: context.readStore.readNotices),
    children: [
      for (final n in Seed.notices) ...[_NoticeCard(n), const SizedBox(height: 8)],
    ],
  );
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard(this.notice);

  final Notice notice;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fresh = notice.fresh && !context.store.noticesRead;
    const fade = Duration(milliseconds: 250);
    return Pressable(
      onTap: () => context.openNotice(notice.target),
      child: AnimatedContainer(
        duration: Motion.of(context, fade),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: fresh ? c.card : c.card.withValues(alpha: 0),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SealBadge(notice.icon, color: notice.tint.color(c), size: 46),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(notice.title, style: AppType.text(15, weight: fresh ? 700 : 600, height: 1.35)),
                  const SizedBox(height: 4),
                  Muted(notice.body, height: 1.45),
                  const SizedBox(height: 6),
                  Muted(notice.when, size: 12),
                ],
              ),
            ),
            const SizedBox(width: 14),
            AnimatedOpacity(
              opacity: fresh ? 1 : 0,
              duration: Motion.of(context, fade),
              child: Semantics(
                label: fresh ? 'Belum dibaca' : null,
                child: Container(
                  width: 9,
                  height: 9,
                  margin: const EdgeInsets.only(top: 6),
                  decoration: BoxDecoration(color: c.food, shape: BoxShape.circle),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

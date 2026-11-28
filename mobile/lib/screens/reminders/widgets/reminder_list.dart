import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../constants/routes.dart';
import '../../../core/clock/clock_providers.dart';
import '../../../core/format/date_labels.dart';
import '../../../core/widgets/reminder_card.dart';
import '../../../core/timezone/device_timezone.dart';
import '../../../core/reminders/reminder.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../helpers/group_reminders.dart';
import 'next_up_banner.dart';
import 'swipe_to_delete.dart';
import 'reminder_actions.dart';

/// Banner việc kế tiếp và các nhóm lịch, trả về dạng danh sách con.
class ReminderList extends ConsumerWidget {
  const ReminderList({super.key, required this.reminders});

  final List<Reminder> reminders;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clock = ref.watch(wallClockProvider);
    final now = ref.watch(nowProvider);
    final today = clock.wallTimeOf(now);
    final groups = groupReminders(reminders, now: now, clock: clock);
    final next = groups.next;

    Widget card(ReminderEntry entry) {
      final id = entry.reminder.id;
      final repeat = repeatLabel(entry.reminder.repeat);
      return SwipeToDelete(
        key: ValueKey(id),
        entry: entry,
        child: ReminderCard(
          wall: entry.wall,
          today: today,
          title: entry.reminder.title,
          caption: entry.missed ? 'Đã lỡ · $repeat' : repeat,
          warning: entry.missed,
          onTap: () => context.push(Routes.reminderEdit(id)),
          // Chỉ lịch đã lỡ mới có nút "Xong"
          onDone: entry.missed
              ? () => markReminderDone(context, ref, id)
              : null,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.s8,
      children: [
        if (next != null) NextUpBanner(entry: next, now: now, today: today),
        for (final (title, entries) in [
          ('Hôm nay', groups.today),
          ('Sắp tới', groups.upcoming),
          (groups.lastTitle, groups.repeatingOrMissed),
        ])
          if (entries.isNotEmpty) ...[
            _SectionTitle(title),
            for (final entry in entries) card(entry),
          ],
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSizes.s12),
      child: Semantics(
        header: true,
        child: Text(
          title.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: AppColors.inkMuted),
        ),
      ),
    );
  }
}

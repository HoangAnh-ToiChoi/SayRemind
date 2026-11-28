import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../constants/routes.dart';
import '../../../core/clock/clock_providers.dart';
import '../../../core/format/date_labels.dart';
import '../../../core/reminders/reminder.dart';
import '../../../core/timezone/device_timezone.dart';
import '../../../core/widgets/slide_in.dart';
import '../../../theme/app_sizes.dart';
import '../helpers/group_reminders.dart';
import 'next_up_card.dart';
import 'reminder_actions.dart';
import 'swipe_to_delete.dart';
import 'timeline_tile.dart';

/// Ô việc kế tiếp và các nhóm lịch trên trục thời gian.
class ReminderList extends ConsumerWidget {
  const ReminderList({
    super.key,
    required this.reminders,
    required this.compact,
  });

  final List<Reminder> reminders;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clock = ref.watch(wallClockProvider);
    final now = ref.watch(nowProvider);
    final today = clock.wallTimeOf(now);
    final groups = groupReminders(reminders, now: now, clock: clock);
    final next = groups.next;
    void edit(String id) => context.push(Routes.reminderEdit(id));

    Widget tile(ReminderEntry entry, TimelineKind kind, bool last) {
      final id = entry.reminder.id;
      final repeat = repeatLabel(entry.reminder.repeat);
      return TimelineTile(
        entry: entry,
        today: today,
        kind: kind,
        last: last,
        child: SwipeToDelete(
          key: ValueKey(id),
          entry: entry,
          radius: AppSizes.rCard,
          child: TimelineCard(
            title: entry.reminder.title,
            caption: entry.missed ? 'Đã lỡ · $repeat' : repeat,
            warning: entry.missed,
            onTap: () => edit(id),
            // Chỉ lịch đã lỡ mới có nút "Xong"
            onDone: entry.missed
                ? () => markReminderDone(context, ref, id)
                : null,
          ),
        ),
      );
    }

    final parts = <(Key, Widget)>[
      if (next != null)
        (
          // Khóa theo lịch: trạng thái nút không lây sang việc kế sau
          ValueKey('next-${next.reminder.id}'),
          SwipeToDelete(
            key: ValueKey(next.reminder.id),
            entry: next,
            radius: AppSizes.rPanel,
            child: NextUpCard(
              entry: next,
              now: now,
              today: today,
              compact: compact,
              onTap: () => edit(next.reminder.id),
              onDone: () => markReminderDone(context, ref, next.reminder.id),
            ),
          ),
        ),
      for (final (title, kind, entries) in [
        ('Còn lại hôm nay', TimelineKind.today, groups.today),
        ('Đã lỡ', TimelineKind.missed, groups.missed),
        ('Sắp tới', TimelineKind.later, groups.upcoming),
      ])
        if (entries.isNotEmpty) ...[
          (ValueKey('title-$title'), _GroupTitle(title)),
          for (final (index, entry) in entries.indexed)
            (
              ValueKey('slide-${entry.reminder.id}'),
              tile(entry, kind, index == entries.length - 1),
            ),
        ],
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Khóa theo nội dung: xóa một lịch thì các thẻ còn lại không trượt lại
        for (final (index, (key, part)) in parts.indexed)
          SlideIn(key: key, order: index, child: part),
      ],
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSizes.s16, bottom: AppSizes.s8),
      child: Semantics(
        header: true,
        child: Text(title, style: Theme.of(context).textTheme.titleSmall),
      ),
    );
  }
}

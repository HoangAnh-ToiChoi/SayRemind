import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../helpers/group_reminders.dart';
import 'reminder_actions.dart';
import '../../../theme/app_icons.dart';

/// Vuốt sang trái để xóa, có hỏi lại.
class SwipeToDelete extends ConsumerWidget {
  const SwipeToDelete({
    super.key,
    required this.entry,
    required this.radius,
    required this.child,
  });

  /// Bo góc của nền đỏ, khớp với thẻ bên trên.
  final double radius;

  final ReminderEntry entry;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Dismissible(
      key: ValueKey('swipe-${entry.reminder.id}'),
      direction: DismissDirection.endToStart,
      // Luôn trả false: xóa thành công thì thẻ tự biến khỏi danh sách, còn
      // thất bại thì thẻ phải ở lại
      confirmDismiss: (_) async {
        await deleteReminderWithConfirm(context, ref, entry);
        return false;
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.s24),
        decoration: BoxDecoration(
          color: AppColors.danger,
          borderRadius: BorderRadius.circular(radius),
        ),
        child: const Icon(
          AppIcons.delete,
          color: AppColors.surface,
          semanticLabel: 'Xóa',
        ),
      ),
      child: child,
    );
  }
}

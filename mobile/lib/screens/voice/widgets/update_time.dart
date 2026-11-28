import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_text.dart';
import '../helpers/diff_rows.dart';

/// Ngày giờ của thẻ sửa. Không đổi thì chỉ một ô, để khỏi tưởng là đã đổi.
class UpdateTime extends StatelessWidget {
  const UpdateTime({super.key, required this.date, required this.time});

  final DiffRow date;
  final DiffRow time;

  @override
  Widget build(BuildContext context) {
    final changed = date.changed || time.changed;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.s8,
      children: [
        if (changed) _Before('${time.before} · ${date.before}'),
        _After(
          heading: changed ? 'Đổi thành' : 'Giờ nhắc · không đổi',
          time: time.after,
          date: date.after,
          changed: changed,
        ),
      ],
    );
  }
}

class _Before extends StatelessWidget {
  const _Before(this.value);

  final String value;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: AppColors.inkMuted);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.s16,
        vertical: AppSizes.s12,
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppSizes.rField),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: AppSizes.s12,
        children: [
          Text('Đang là', style: muted),
          Text(
            value,
            style: muted?.copyWith(decoration: TextDecoration.lineThrough),
          ),
        ],
      ),
    );
  }
}

class _After extends StatelessWidget {
  const _After({
    required this.heading,
    required this.time,
    required this.date,
    required this.changed,
  });

  final String heading;
  final String time;
  final String date;
  final bool changed;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final ink = changed ? AppColors.brandStrong : AppColors.ink;
    return Container(
      padding: const EdgeInsets.all(AppSizes.s16),
      decoration: BoxDecoration(
        color: changed ? AppColors.brandSoft : AppColors.background,
        borderRadius: BorderRadius.circular(AppSizes.rPanel),
      ),
      child: Column(
        spacing: AppSizes.s4,
        children: [
          Text(
            heading,
            textAlign: TextAlign.center,
            style: text.labelMedium?.copyWith(color: ink),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              time,
              style: AppText.cardTime.copyWith(
                color: changed ? AppColors.brand : AppColors.ink,
              ),
            ),
          ),
          Text(
            date,
            textAlign: TextAlign.center,
            style: text.titleSmall?.copyWith(color: ink),
          ),
        ],
      ),
    );
  }
}

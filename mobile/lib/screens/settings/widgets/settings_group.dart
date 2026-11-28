import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_icons.dart';
import '../../../theme/app_sizes.dart';

/// Thẻ trắng bo tròn gom các dòng cài đặt, ngăn nhau bằng đường kẻ.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSizes.rPanel),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0)
              const Divider(
                height: 1,
                indent: AppSizes.s16,
                endIndent: AppSizes.s16,
                color: AppColors.rowLine,
              ),
            child,
          ],
        ],
      ),
    );
  }
}

/// Một dòng: tên bên trái, giá trị bên phải (không đủ chỗ thì xuống dòng).
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.label,
    required this.onTap,
    this.value,
    this.warning = false,
  });

  final String label;
  final String? value;
  final bool warning;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final detail = value;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSizes.buttonHeightBottom,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.s16,
              vertical: AppSizes.s12,
            ),
            child: Row(
              spacing: AppSizes.s8,
              children: [
                Expanded(
                  child: SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSizes.s12,
                      runSpacing: AppSizes.s4,
                      children: [
                        Text(label, style: text.titleSmall),
                        if (detail != null)
                          Text(
                            detail,
                            style: text.bodySmall?.copyWith(
                              color: warning
                                  ? AppColors.warning
                                  : AppColors.inkMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const Icon(
                  AppIcons.next,
                  size: AppSizes.s20,
                  color: AppColors.inkMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../helpers/problem_content.dart';
import '../providers/voice_state.dart';
import 'voice_buttons.dart';
import 'voice_page.dart';

class ProblemView extends StatelessWidget {
  const ProblemView({
    super.key,
    required this.issue,
    required this.onClose,
    required this.onType,
    required this.onAction,
  });

  final VoiceIssue issue;
  final VoidCallback onClose;
  final VoidCallback onType;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final content = problemContent(issue);
    return VoicePage(
      onClose: onClose,
      footer: VoiceButtons(
        secondaryLabel: 'Gõ tay',
        onSecondary: onType,
        primaryLabel: content.actionLabel,
        onPrimary: onAction,
      ),
      children: [
        CircleAvatar(
          radius: AppSizes.s32,
          backgroundColor: AppColors.warningSoft,
          child: Icon(content.icon, color: AppColors.warning),
        ),
        Text(
          content.title,
          textAlign: TextAlign.center,
          style: text.titleLarge,
        ),
        Text(
          content.message,
          textAlign: TextAlign.center,
          style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
      ],
    );
  }
}

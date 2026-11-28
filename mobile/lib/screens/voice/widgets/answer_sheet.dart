import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import 'voice_buttons.dart';
import 'voice_sheet.dart';

/// Câu trả lời của AI, đã được đọc to.
class AnswerSheet extends StatelessWidget {
  const AnswerSheet({
    super.key,
    required this.heard,
    required this.answer,
    required this.onClose,
    required this.onTalkAgain,
  });

  final String heard;
  final String answer;
  final VoidCallback onClose;
  final VoidCallback onTalkAgain;

  @override
  Widget build(BuildContext context) {
    return VoiceSheet(
      heard: heard,
      buttons: VoiceButtons(
        secondaryLabel: 'Đóng',
        onSecondary: onClose,
        primaryLabel: 'Nói tiếp',
        onPrimary: onTalkAgain,
      ),
      children: [
        Semantics(
          liveRegion: true,
          child: Container(
            padding: const EdgeInsets.all(AppSizes.s20),
            decoration: BoxDecoration(
              color: AppColors.brandSoft,
              borderRadius: BorderRadius.circular(AppSizes.rPanel),
            ),
            child: Text(answer, style: Theme.of(context).textTheme.titleMedium),
          ),
        ),
      ],
    );
  }
}

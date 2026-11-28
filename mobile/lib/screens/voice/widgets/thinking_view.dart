import 'package:flutter/material.dart';

import '../../../core/widgets/speech_bubble.dart';
import 'voice_page.dart';

/// Chờ AI; máy chủ có thể đang thức dậy nên vẫn đóng được.
class ThinkingView extends StatelessWidget {
  const ThinkingView({super.key, required this.heard, required this.onClose});

  final String heard;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return VoicePage(
      onClose: onClose,
      children: [
        const CircularProgressIndicator(semanticsLabel: 'Đang gửi'),
        Text('Đang sắp xếp lịch cho bạn…', style: text.titleMedium),
        SpeechBubble(heard),
      ],
    );
  }
}

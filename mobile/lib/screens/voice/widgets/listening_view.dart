import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../providers/voice_state.dart';
import 'sound_wave.dart';
import 'voice_buttons.dart';
import 'voice_page.dart';

const _example = 'Ví dụ: "Chiều mai 3 giờ nhắc tôi đi nha sĩ"';

class ListeningView extends StatelessWidget {
  const ListeningView({
    super.key,
    required this.state,
    required this.onClose,
    required this.onType,
    required this.onFinish,
  });

  final VoiceListening state;
  final VoidCallback onClose;
  final VoidCallback onType;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return VoicePage(
      onClose: onClose,
      footer: VoiceButtons(
        secondaryLabel: 'Gõ tay',
        onSecondary: onType,
        primaryLabel: 'Xong',
        onPrimary: onFinish,
      ),
      children: [
        SoundWave(level: state.level),
        Text('Đang nghe…', style: text.titleMedium),
        if (state.text.isEmpty)
          Text(
            _example,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
          )
        else
          Semantics(
            liveRegion: true,
            child: Text(
              state.text,
              textAlign: TextAlign.center,
              style: text.headlineMedium,
            ),
          ),
      ],
    );
  }
}

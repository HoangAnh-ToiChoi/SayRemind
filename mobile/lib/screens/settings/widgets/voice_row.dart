import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/slide_in.dart';
import '../providers/voice_settings_provider.dart';
import 'settings_group.dart';
import 'voice_dialog.dart';

/// Dòng "Giọng đọc"; chạm vào mở hộp chọn.
class VoiceRow extends ConsumerWidget {
  const VoiceRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chosen = ref.watch(chosenVoiceProvider).value;
    return SettingsRow(
      label: 'Giọng đọc',
      value: chosen == null ? 'Giọng mặc định' : 'Giọng riêng',
      onTap: () => showDialog<void>(
        context: context,
        builder: (_) => const SlideIn(child: VoiceDialog()),
      ),
    );
  }
}

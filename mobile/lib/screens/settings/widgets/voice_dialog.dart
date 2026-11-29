import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tts/speaker.dart';
import '../../../core/tts/tts_providers.dart';
import '../../../core/tts/tts_voice.dart';
import '../../../core/widgets/skeleton_card.dart';
import '../../../core/widgets/status_banner.dart';
import '../../../theme/app_sizes.dart';
import '../providers/voice_settings_provider.dart';
import 'voice_option.dart';

const _sampleText = 'Tới giờ: Đi ăn tối';

/// Hộp giữa màn hình chọn giọng đọc. Chạm một giọng là chọn và nghe thử luôn.
class VoiceDialog extends ConsumerStatefulWidget {
  const VoiceDialog({super.key});

  @override
  ConsumerState<VoiceDialog> createState() => _VoiceDialogState();
}

class _VoiceDialogState extends ConsumerState<VoiceDialog> {
  late final Speaker _speaker = ref.read(speakerProvider);
  var _sampled = false;
  var _saveFailed = false;

  Future<void> _choose(TtsVoice? voice) async {
    final saved = await ref.read(chosenVoiceProvider.notifier).choose(voice);
    if (!mounted) return;
    setState(() => _saveFailed = !saved);
    if (!saved) return;
    _sampled = true;
    await _speaker.sample(_sampleText, voice);
  }

  @override
  void dispose() {
    // Đóng hộp giữa lúc đang đọc thử thì im luôn
    if (_sampled) unawaited(_speaker.stop());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Dialog(
      insetPadding: const EdgeInsets.all(AppSizes.s24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.modalMaxWidth),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.s16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSizes.s8,
            children: [
              Text('Giọng đọc', style: text.titleLarge),
              Text(
                'Chạm vào một giọng để nghe thử và chọn.',
                style: text.bodySmall,
              ),
              ..._options(),
              if (_saveFailed)
                const StatusBanner(message: 'Không lưu được. Hãy chọn lại.'),
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Xong'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _options() {
    final chosen = ref.watch(chosenVoiceProvider).value;
    return switch (ref.watch(availableVoicesProvider)) {
      AsyncValue(isLoading: true) => [
        Semantics(label: 'Đang tải', child: const SkeletonCard()),
      ],
      AsyncValue(:final value?) => _list(value, chosen),
      _ => [
        StatusBanner(
          message: 'Không lấy được danh sách giọng của máy.',
          onAction: () => ref.invalidate(availableVoicesProvider),
        ),
      ],
    };
  }

  // Giọng đã chọn mà bị gỡ khỏi máy thì máy đang đọc bằng giọng mặc định
  List<Widget> _list(List<TtsVoice> voices, TtsVoice? chosen) => [
    VoiceOption(
      label: 'Mặc định của máy',
      selected: !voices.contains(chosen),
      onTap: () => _choose(null),
    ),
    for (final (index, voice) in voices.indexed)
      VoiceOption(
        // Tên mã của máy không đọc được nên đánh số
        label: 'Giọng ${index + 1}',
        selected: voice == chosen,
        onTap: () => _choose(voice),
      ),
    if (voices.isEmpty)
      const Text(
        'Máy chưa có giọng tiếng Việt nào khác. Muốn tải thêm, vào Cài đặt '
        'điện thoại, mục chuyển văn bản thành giọng nói.',
      ),
  ];
}

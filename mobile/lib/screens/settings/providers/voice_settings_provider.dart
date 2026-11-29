import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tts/tts_providers.dart';
import '../../../core/tts/tts_voice.dart';

/// Giọng tiếng Việt máy đang có; hỏi lại mỗi lần mở vì người dùng có thể vừa
/// tải thêm.
final availableVoicesProvider = FutureProvider.autoDispose<List<TtsVoice>>(
  (ref) => ref.watch(speakerProvider).voices(),
);

final chosenVoiceProvider =
    AsyncNotifierProvider<ChosenVoiceNotifier, TtsVoice?>(
      ChosenVoiceNotifier.new,
    );

class ChosenVoiceNotifier extends AsyncNotifier<TtsVoice?> {
  @override
  Future<TtsVoice?> build() => ref.watch(voiceStoreProvider).read();

  /// false khi máy không ghi được; lựa chọn cũ giữ nguyên.
  Future<bool> choose(TtsVoice? voice) async {
    try {
      await ref.read(voiceStoreProvider).write(voice);
    } on PlatformException catch (error) {
      debugPrint('Không lưu được giọng đọc: ${error.code}');
      return false;
    }
    state = AsyncData(voice);
    return true;
  }
}

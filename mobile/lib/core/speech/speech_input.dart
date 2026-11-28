/// Vì sao không nghe được.
enum SpeechFailure { permissionDenied, unavailable, network, noSpeech, failed }

/// Những gì máy báo về trong một lượt nghe.
sealed class SpeechEvent {
  const SpeechEvent();
}

/// Chữ nghe được từ đầu lượt tới giờ. [isFinal] là bản chốt, không đổi nữa.
final class SpeechWords extends SpeechEvent {
  const SpeechWords(this.text, {this.isFinal = false});

  final String text;
  final bool isFinal;
}

/// Độ to của tiếng, từ 0 tới 1, để vẽ sóng âm.
final class SpeechLevel extends SpeechEvent {
  const SpeechLevel(this.level);

  final double level;
}

/// Máy đã ngừng nghe.
final class SpeechDone extends SpeechEvent {
  const SpeechDone();
}

final class SpeechError extends SpeechEvent {
  const SpeechError(this.failure);

  final SpeechFailure failure;
}

/// Giọng nói thành chữ (tiếng Việt). Là interface để test và bản xem thử dùng
/// bản giả. Mọi lỗi đi qua [SpeechError], các hàm không ném.
abstract interface class SpeechInput {
  Future<void> start(void Function(SpeechEvent event) onEvent);

  /// Ngừng thu, bản chữ cuối vẫn được gửi về.
  Future<void> stop();

  /// Bỏ lượt đang nghe, sau đó không còn sự kiện nào.
  Future<void> cancel();
}

/// Mã lỗi của Android trong gói speech_to_text.
SpeechFailure speechFailureFor(String code) => switch (code) {
  'error_no_match' || 'error_speech_timeout' => SpeechFailure.noSpeech,
  'error_network' ||
  'error_network_timeout' ||
  'error_server' => SpeechFailure.network,
  'error_permission' => SpeechFailure.permissionDenied,
  'error_language_not_supported' ||
  'error_language_unavailable' => SpeechFailure.unavailable,
  _ => SpeechFailure.failed,
};

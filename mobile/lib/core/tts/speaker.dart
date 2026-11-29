import 'tts_voice.dart';

/// Đọc to tiếng Việt.
abstract interface class Speaker {
  /// Đọc bằng giọng người dùng đã chọn.
  Future<void> speak(String text);

  /// Đọc thử bằng [voice] (null là giọng mặc định), không đụng lựa chọn đã lưu.
  Future<void> sample(String text, TtsVoice? voice);

  /// Các giọng tiếng Việt chọn được. Ném khi không hỏi được máy.
  Future<List<TtsVoice>> voices();

  Future<void> stop();
}

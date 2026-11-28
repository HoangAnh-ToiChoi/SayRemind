import 'speech_input.dart';

/// Bấm mic xong, chờ ít nhất chừng này cho chữ đầu tiên.
const waitForFirstWords = Duration(seconds: 10);

/// Android tự ngắt sau vài giây im lặng và app không chỉnh được đồng hồ đó.
/// Lớp này quyết định cú ngắt nào phải giữ lại để mở micro nghe tiếp.
class FirstWordsWait {
  FirstWordsWait({this._now = DateTime.now}) {
    _openedAt = _now();
  }

  final DateTime Function() _now;
  late final DateTime _openedAt;

  bool heardWords = false;

  /// true: chưa nghe được chữ nào và còn trong thời gian chờ, đừng báo cho màn.
  bool swallows(SpeechEvent event) {
    if (event is SpeechWords && event.text.trim().isNotEmpty) heardWords = true;
    if (heardWords || _now().difference(_openedAt) >= waitForFirstWords) {
      return false;
    }
    return switch (event) {
      SpeechWords() || SpeechDone() => true,
      SpeechError(:final failure) => failure == SpeechFailure.noSpeech,
      SpeechLevel() => false,
    };
  }
}

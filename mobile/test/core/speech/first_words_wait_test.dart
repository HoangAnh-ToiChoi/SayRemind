import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/speech/first_words_wait.dart';
import 'package:sayremind/core/speech/speech_input.dart';

void main() {
  const timedOut = SpeechError(SpeechFailure.noSpeech);
  var now = DateTime(2026, 11, 28, 20);
  late FirstWordsWait wait;

  setUp(() => wait = FirstWordsWait(now: () => now));

  void pass(Duration time) => now = now.add(time);

  test('chưa nói gì mà máy tự ngắt sớm: chờ tiếp', () {
    pass(const Duration(seconds: 5));

    expect(wait.swallows(const SpeechDone()), isTrue);
    expect(wait.swallows(timedOut), isTrue);
    expect(wait.swallows(const SpeechWords(' ', isFinal: true)), isTrue);
  });

  test('chờ đủ lâu mà vẫn im: để lượt nghe kết thúc', () {
    pass(waitForFirstWords);

    expect(wait.swallows(const SpeechDone()), isFalse);
    expect(wait.swallows(timedOut), isFalse);
  });

  test('đã nghe được chữ: máy báo xong là xong, không mở lại micro', () {
    const words = SpeechWords('mai ba giờ');

    expect(wait.swallows(words), isFalse);
    expect(wait.heardWords, isTrue);
    expect(wait.swallows(const SpeechDone()), isFalse);
    expect(wait.swallows(timedOut), isFalse);
  });

  test('lỗi thật (mất mạng, mất quyền) và độ to thì không giữ lại', () {
    for (final failure in SpeechFailure.values) {
      if (failure == SpeechFailure.noSpeech) continue;
      expect(wait.swallows(SpeechError(failure)), isFalse, reason: '$failure');
    }
    expect(wait.swallows(const SpeechLevel(0.5)), isFalse);
    expect(wait.heardWords, isFalse);
  });
}

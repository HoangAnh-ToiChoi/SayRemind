import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/speech/speech_input.dart';
import 'package:sayremind/screens/voice/helpers/voice_text.dart';
import 'package:sayremind/screens/voice/providers/voice_state.dart';

void main() {
  test('câu gửi đi: bỏ khoảng trắng thừa, tối đa 500 ký tự', () {
    expect(clipSpoken('  mai họp '), 'mai họp');
    expect(clipSpoken('a' * 600), hasLength(spokenMaxLength));
    expect(clipSpoken('   '), isEmpty);
  });

  test('lỗi nghe đổi thành loại màn lỗi', () {
    expect(
      issueFor(SpeechFailure.permissionDenied),
      VoiceIssue.permissionDenied,
    );
    expect(issueFor(SpeechFailure.network), VoiceIssue.offline);
    expect(issueFor(SpeechFailure.failed), VoiceIssue.failed);
  });
}

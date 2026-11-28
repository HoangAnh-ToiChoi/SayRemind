import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/screens/voice/helpers/problem_content.dart';
import 'package:sayremind/screens/voice/providers/voice_state.dart';

void main() {
  test('mỗi loại lỗi có tiêu đề, lời giải thích và nút chính', () {
    for (final issue in VoiceIssue.values) {
      final content = problemContent(issue);

      expect(content.title, isNotEmpty, reason: issue.name);
      expect(content.message, isNotEmpty, reason: issue.name);
      expect(content.actionLabel, isNotEmpty, reason: issue.name);
    }
    expect(
      problemContent(VoiceIssue.permissionDenied).actionLabel,
      'Cho phép micro',
    );
    expect(problemContent(VoiceIssue.nothingHeard).actionLabel, 'Nói lại');
  });
}

import '../../../core/speech/speech_input.dart';
import '../providers/voice_state.dart';

/// Giới hạn `text` của /ai/command.
const spokenMaxLength = 500;

String clipSpoken(String text) {
  final trimmed = text.trim();
  return trimmed.length > spokenMaxLength
      ? trimmed.substring(0, spokenMaxLength)
      : trimmed;
}

/// "Không nghe thấy gì" và "máy không có bộ nghe" được xử lý riêng.
VoiceIssue issueFor(SpeechFailure failure) => switch (failure) {
  SpeechFailure.permissionDenied => VoiceIssue.permissionDenied,
  SpeechFailure.network => VoiceIssue.offline,
  SpeechFailure.noSpeech => VoiceIssue.nothingHeard,
  SpeechFailure.unavailable || SpeechFailure.failed => VoiceIssue.failed,
};

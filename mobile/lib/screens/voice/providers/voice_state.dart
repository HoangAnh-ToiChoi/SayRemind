import '../../../core/reminders/manual_entry.dart';
import '../helpers/voice_card.dart';

enum VoiceIssue {
  permissionDenied,
  nothingHeard,

  /// Bộ nhận giọng nói cần mạng mà không có.
  offline,
  failed,
  sessionExpired,
}

sealed class VoiceState {
  const VoiceState();

  /// Chữ đã nghe được, để đem sang form tay.
  String get heardSoFar => switch (this) {
    VoiceListening(:final text) => text,
    VoiceThinking(:final heard) ||
    VoiceProblem(:final heard) ||
    VoiceProposal(:final heard) => heard,
    VoiceFallback(:final entry) => entry.text,
  };
}

final class VoiceListening extends VoiceState {
  const VoiceListening({this.text = '', this.level = 0});

  final String text;

  /// Độ to của tiếng, 0 tới 1.
  final double level;
}

/// Đã gửi câu nói, đang chờ AI.
final class VoiceThinking extends VoiceState {
  const VoiceThinking(this.heard);

  final String heard;
}

/// Không đi tiếp được, người dùng chọn thử lại hoặc gõ tay.
final class VoiceProblem extends VoiceState {
  const VoiceProblem(this.issue, {this.heard = ''});

  final VoiceIssue issue;
  final String heard;
}

/// Đề xuất của AI đang chờ người dùng.
final class VoiceProposal extends VoiceState {
  const VoiceProposal(this.heard, this.card);

  final String heard;
  final VoiceCard card;
}

/// Phải chuyển sang form tay.
final class VoiceFallback extends VoiceState {
  const VoiceFallback(this.entry);

  final ManualEntry entry;
}

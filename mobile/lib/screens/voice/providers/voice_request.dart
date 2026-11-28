// Gửi câu đã nghe tới AI rồi quyết định hiện gì. Chỉ đọc, không sửa dữ liệu.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/reminders/reminder.dart';
import '../../../core/reminders/reminders_provider.dart';
import '../../../core/timezone/device_timezone.dart';
import '../../../services/ai_service.dart';
import '../../../services/api_exception.dart';
import '../helpers/fallback_entry.dart';
import '../helpers/voice_card.dart';
import 'voice_state.dart';

/// null: [isCurrent] báo người dùng đã rời lượt này, bỏ kết quả.
Future<VoiceState?> requestProposal(
  Ref ref,
  String heard,
  bool Function() isCurrent,
) async {
  try {
    final proposal = await ref
        .read(aiServiceProvider)
        .command(heard, ref.read(timezoneProvider));
    if (!isCurrent()) return null;
    final id = targetId(proposal);
    final target = id == null ? null : await _lookUp(ref, id);
    if (!isCurrent()) return null;
    // Chưa tải lại được thì không dám nói là không tìm thấy
    final syncError = id == null || target != null ? null : _syncError(ref);
    if (syncError != null) {
      return syncError.statusCode == 401
          ? _failed(heard, syncError)
          : VoiceProposal(heard, AnswerCard(syncError.message));
    }
    return VoiceProposal(heard, toVoiceCard(proposal, find: (_) => target));
  } on ApiException catch (error) {
    return isCurrent() ? _failed(heard, error) : null;
  } on FormatException {
    return isCurrent() ? _failed(heard, ApiException.invalidResponse) : null;
  }
}

// Router tự đưa về đăng nhập khi hết phiên, không mở form tay
VoiceState _failed(String heard, ApiException error) => error.statusCode == 401
    ? VoiceProblem(VoiceIssue.sessionExpired, heard: heard)
    : VoiceFallback(fallbackEntry(heard, error));

ApiException? _syncError(Ref ref) {
  final list = ref.read(remindersProvider);
  final error = list.value?.syncError ?? list.error;
  return error is ApiException ? error : null;
}

/// Chưa thấy thì tải lại một lần: lịch có thể vừa tạo ở nơi khác.
Future<Reminder?> _lookUp(Ref ref, String id) async {
  final shown = ref.read(remindersProvider).value?.find(id);
  if (shown != null) return shown;
  await ref.read(remindersProvider.notifier).refresh();
  return ref.mounted ? ref.read(remindersProvider).value?.find(id) : null;
}

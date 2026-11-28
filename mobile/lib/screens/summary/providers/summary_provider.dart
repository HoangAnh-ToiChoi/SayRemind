import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock/clock_providers.dart';
import '../../../core/format/date_labels.dart';
import '../../../core/local_db/local_db_providers.dart';
import '../../../core/reminders/reminder.dart';
import '../../../core/summary/day_agenda.dart';
import '../../../core/summary/summary_text.dart';
import '../../../core/timezone/device_timezone.dart';
import '../../../core/tts/speaker.dart';
import '../../../core/tts/tts_providers.dart';
import '../../../services/ai_service.dart';
import '../../../services/api_exception.dart';

/// Một việc trên màn; [wall] là giờ treo tường.
typedef SummaryLine = ({String title, DateTime wall, String? caption});

class SummaryState {
  const SummaryState({required this.text, required this.lines, this.aiError});

  /// Câu hiện trên màn và đọc to.
  final String text;
  final List<SummaryLine> lines;

  /// Khác null: AI không dùng được, đang là danh sách lưu trên máy.
  final ApiException? aiError;
}

final summaryProvider =
    AsyncNotifierProvider.autoDispose<SummaryNotifier, SummaryState>(
      SummaryNotifier.new,
    );

class SummaryNotifier extends AsyncNotifier<SummaryState> {
  late Speaker _speaker;
  // Người dùng đã chuyển sang nói: câu về muộn không được đọc đè lên
  bool _silenced = false;

  @override
  Future<SummaryState> build() async {
    final speaker = ref.watch(speakerProvider);
    _speaker = speaker;
    _silenced = false;
    ref.onDispose(() => unawaited(speaker.stop()));
    final summary = await _load();
    if (ref.mounted && !_silenced) unawaited(speaker.speak(summary.text));
    return summary;
  }

  Future<SummaryState> _load() async {
    final cache = ref.read(reminderCacheProvider);
    final service = ref.read(aiServiceProvider);
    final clock = ref.read(wallClockProvider);
    final today = clock.wallTimeOf(ref.read(clockProvider)());
    final cached = await cache.readAll();
    try {
      final summary = await service.summary(clock.timezone);
      return SummaryState(
        text: summary.text,
        lines: [
          for (final item in summary.items)
            (
              title: item.title,
              wall: clock.wallTimeOf(item.time),
              caption: _repeatOf(cached, item.id),
            ),
        ],
      );
    } on ApiException catch (error) {
      final agenda = agendaOn(cached, today, clock);
      // Máy không có gì để đọc thì không dám nói là hôm nay rảnh: báo lỗi
      if (agenda.isEmpty) rethrow;
      final lines = [
        for (final entry in agenda)
          (
            title: entry.reminder.title,
            wall: entry.wall,
            caption: repeatLabel(entry.reminder.repeat),
          ),
      ];
      return SummaryState(
        text: spokenAgenda([
          for (final line in lines) (title: line.title, wall: line.wall),
        ]),
        lines: lines,
        aiError: error,
      );
    }
  }

  String? _repeatOf(List<Reminder> cached, String id) {
    for (final reminder in cached) {
      if (reminder.id == id) return repeatLabel(reminder.repeat);
    }
    return null;
  }

  void replay() {
    final text = state.value?.text;
    if (text == null) return;
    _silenced = false;
    unawaited(_speaker.speak(text));
  }

  void silence() {
    _silenced = true;
    unawaited(_speaker.stop());
  }

  /// Tải lại từ đầu; mỗi lần là một lượt AI.
  void retry() => ref.invalidateSelf();
}

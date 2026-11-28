// Câu chữ của thông báo tóm tắt buổi sáng.
import '../format/date_labels.dart';
import 'day_agenda.dart';

const emptyDayText = 'Hôm nay bạn không có lịch nào.';

/// Thông báo mở rộng cũng chỉ hiện được vài dòng.
const _maxLines = 5;

({String title, String body}) summaryNotificationContent(
  List<AgendaEntry> agenda,
) {
  if (agenda.isEmpty) return (title: 'Lịch hôm nay', body: emptyDayText);
  final rest = agenda.length - _maxLines;
  final lines = [
    for (final entry in agenda.take(_maxLines))
      '${timeLabel(entry.wall)} ${entry.reminder.title}',
    if (rest > 0) 'và $rest việc khác',
  ];
  return (title: 'Hôm nay có ${agenda.length} việc', body: lines.join('\n'));
}

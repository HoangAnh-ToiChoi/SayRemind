// Câu chữ của tóm tắt buổi sáng: thông báo và câu đọc khi AI không dùng được.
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

/// Câu đọc danh sách thô.
String spokenAgenda(List<({String title, DateTime wall})> items) {
  if (items.isEmpty) return emptyDayText;
  final lines = [
    for (final item in items) 'Lúc ${timeLabel(item.wall)}, ${item.title}.',
  ];
  return 'Hôm nay bạn có ${items.length} việc. ${lines.join(' ')}';
}

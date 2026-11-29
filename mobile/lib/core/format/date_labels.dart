// Chữ ngày giờ tiếng Việt. Nhận "giờ treo tường" (WallClock.wallTimeOf).
import '../recurrence/next_occurrence.dart';

const _longDays = [
  'Thứ Hai',
  'Thứ Ba',
  'Thứ Tư',
  'Thứ Năm',
  'Thứ Sáu',
  'Thứ Bảy',
  'Chủ Nhật',
];
const _shortDays = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

String _two(int value) => value.toString().padLeft(2, '0');

String timeLabel(DateTime wall) => '${_two(wall.hour)}:${_two(wall.minute)}';

/// "Thứ Bảy"
String weekdayLabel(DateTime wall) => _longDays[wall.weekday - 1];

String dayMonthLabel(DateTime wall) => '${_two(wall.day)}/${_two(wall.month)}';

/// "29/11/2026"
String dateLabel(DateTime wall) => '${dayMonthLabel(wall)}/${wall.year}';

/// "Thứ Bảy, 28 tháng 11"
String headerDateLabel(DateTime wall) =>
    '${_longDays[wall.weekday - 1]}, ${wall.day} tháng ${wall.month}';

/// "CN 29/11"; khác năm của [today] thì "CN 29/11/2027". Luôn có thứ và ngày.
String weekdayDateLabel(DateTime wall, DateTime today) =>
    '${_shortDays[wall.weekday - 1]} '
    '${wall.year == today.year ? dayMonthLabel(wall) : dateLabel(wall)}';

/// "CN 29/11, 15:00"
String fullDateTimeLabel(DateTime wall) =>
    '${_shortDays[wall.weekday - 1]} ${dayMonthLabel(wall)}, ${timeLabel(wall)}';

/// Ngày ghi trên thẻ lịch: "Hôm nay", "T2 30/11" trong 6 ngày tới, xa hơn thì
/// "05/12"; khác năm thì ghi đủ năm.
String cardDayLabel(DateTime wall, DateTime today) {
  final days = DateTime.utc(
    wall.year,
    wall.month,
    wall.day,
  ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
  if (days == 0) return 'Hôm nay';
  if (days > 0 && days < DateTime.daysPerWeek) {
    return '${_shortDays[wall.weekday - 1]} ${dayMonthLabel(wall)}';
  }
  return wall.year == today.year ? dayMonthLabel(wall) : dateLabel(wall);
}

String repeatLabel(Repeat repeat) => switch (repeat) {
  Repeat.none => 'Một lần',
  Repeat.daily => 'Hằng ngày',
  Repeat.weekly => 'Hằng tuần',
  Repeat.monthly => 'Hằng tháng',
};

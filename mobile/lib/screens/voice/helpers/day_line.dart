import '../../../core/format/date_labels.dart';

/// Dòng ngày trên ô giờ của thẻ chốt lịch: "Ngày mai · CN 29/11". Luôn có thứ
/// và ngày để người dùng đối chiếu.
String dayLine(DateTime wall, DateTime today) {
  final date = weekdayDateLabel(wall, today);
  final days = DateTime.utc(
    wall.year,
    wall.month,
    wall.day,
  ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
  return switch (days) {
    0 => 'Hôm nay · $date',
    1 => 'Ngày mai · $date',
    _ => date,
  };
}

import '../../../core/recurrence/wall_clock.dart';

/// Đổi giờ một dòng của thẻ nhiều lịch: giữ nguyên thứ, lấy lần gần nhất còn ở
/// phía trước. [remindAt] và kết quả là mốc thời gian thật.
DateTime retime(
  DateTime remindAt,
  int hour,
  int minute, {
  required WallClock clock,
  required DateTime now,
}) {
  final weekday = clock.wallTimeOf(remindAt).weekday;
  final today = clock.wallTimeOf(now);
  final ahead = (weekday - today.weekday) % DateTime.daysPerWeek;
  DateTime at(int days) => clock.toUtc(
    DateTime.utc(today.year, today.month, today.day + days, hour, minute),
  );
  final soonest = at(ahead);
  return soonest.isAfter(now) ? soonest : at(ahead + DateTime.daysPerWeek);
}

String saveManyLabel(int count) => count == 0 ? 'Lưu lịch' : 'Lưu $count lịch';

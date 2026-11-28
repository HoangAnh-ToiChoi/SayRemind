// Bản Dart của backend/src/utils/recurrence.js. Hai bên phải cho cùng kết quả
// (bộ ca chung ở shared/recurrenceCases.json): sửa một bên thì sửa cả hai.
import 'dart:math';

import 'wall_clock.dart';

/// Kiểu lặp của lịch nhắc; tên trùng giá trị backend.
enum Repeat { none, daily, weekly, monthly }

/// Số lần kêu tối đa trả về từ một lần gọi (chặn vòng lặp quá dài).
const maxOccurrences = 100;

const _daysPerWeek = 7;

/// Lần kêu đầu tiên sau [after], hoặc null nếu lịch không lặp đã qua.
/// [timezone] là tên IANA. Kết quả luôn là UTC.
DateTime? nextOccurrence({
  required DateTime remindAt,
  required Repeat repeat,
  required DateTime after,
  required String timezone,
}) {
  if (remindAt.isAfter(after)) return remindAt.toUtc();
  if (repeat == Repeat.none) return null;
  final series = _Series(remindAt.toUtc(), repeat, WallClock(timezone));
  return series.at(series.firstIndexAfter(after));
}

/// Các lần kêu trong khoảng [from, to), tối đa [limit] phần tử.
List<DateTime> occurrencesBetween({
  required DateTime remindAt,
  required Repeat repeat,
  required DateTime from,
  required DateTime to,
  required String timezone,
  int limit = maxOccurrences,
}) {
  if (repeat == Repeat.none) {
    final inRange = !remindAt.isBefore(from) && remindAt.isBefore(to);
    return [if (inRange) remindAt.toUtc()];
  }
  final series = _Series(remindAt.toUtc(), repeat, WallClock(timezone));
  // Lần kêu đúng bằng from vẫn được tính: tìm lần kêu sau mốc ngay trước from
  var k = series.firstIndexAfter(
    from.subtract(const Duration(microseconds: 1)),
  );
  final result = <DateTime>[];
  var at = series.at(k);
  while (at.isBefore(to) && result.length < limit) {
    result.add(at);
    at = series.at(++k);
  }
  return result;
}

/// Chuỗi lần kêu của một lịch lặp, đánh số từ 0 (chính là giờ gốc).
class _Series {
  _Series(this.remindAt, this.repeat, this.clock)
    : base = clock.wallTimeOf(remindAt);

  final DateTime remindAt;
  final Repeat repeat;
  final WallClock clock;

  /// Giờ treo tường của lần gốc; mọi lần sau neo vào đây.
  final DateTime base;

  // Lần 0 trả nguyên để không lệch khi giờ gốc là giờ mơ hồ
  DateTime at(int k) => k == 0 ? remindAt : clock.toUtc(_wallTimeAt(k));

  // Cộng ngày lịch (không cộng 24 giờ) để giữ giờ địa phương qua đợt đổi giờ
  DateTime _wallTimeAt(int k) => switch (repeat) {
    Repeat.monthly => _monthlyWallTime(k),
    Repeat.weekly => _onDay(base.month, base.day + k * _daysPerWeek),
    Repeat.daily || Repeat.none => _onDay(base.month, base.day + k),
  };

  // Luôn neo ngày gốc; tháng thiếu ngày thì lấy ngày cuối tháng
  DateTime _monthlyWallTime(int k) {
    final month = base.month + k;
    // Ngày 0 của tháng sau là ngày cuối của tháng này
    final lastDay = DateTime.utc(base.year, month + 1, 0).day;
    return _onDay(month, min(base.day, lastDay));
  }

  // DateTime.utc tự chuyển tháng / ngày vượt giới hạn sang kỳ sau
  DateTime _onDay(int month, int day) =>
      DateTime.utc(base.year, month, day, base.hour, base.minute, base.second);

  // Ước lượng bằng phép chia để không phải lặp từng ngày khi máy tắt lâu
  int _estimateCycles(DateTime instant) {
    final local = clock.wallTimeOf(instant);
    if (repeat == Repeat.monthly) {
      return (local.year - base.year) * DateTime.monthsPerYear +
          local.month -
          base.month;
    }
    final days = DateTime.utc(
      local.year,
      local.month,
      local.day,
    ).difference(DateTime.utc(base.year, base.month, base.day)).inDays;
    return repeat == Repeat.weekly ? (days / _daysPerWeek).floor() : days;
  }

  /// Chỉ số đầu tiên có lần kêu sau [instant].
  int firstIndexAfter(DateTime instant) {
    // Lùi 1 chu kỳ cho chắc không vượt quá, rồi chỉnh tiến vài bước
    var k = max(0, _estimateCycles(instant) - 1);
    while (!at(k).isAfter(instant)) {
      k++;
    }
    return k;
  }
}

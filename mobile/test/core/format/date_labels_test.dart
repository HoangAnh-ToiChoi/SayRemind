import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/format/date_labels.dart';

void main() {
  final today = DateTime.utc(2026, 11, 28, 12);

  test('tiêu đề ngày và giờ đủ tiếng Việt', () {
    expect(headerDateLabel(today), 'Thứ Bảy, 28 tháng 11');
    expect(
      headerDateLabel(DateTime.utc(2026, 11, 29)),
      'Chủ Nhật, 29 tháng 11',
    );
    expect(
      fullDateTimeLabel(DateTime.utc(2026, 11, 29, 15)),
      'CN 29/11, 15:00',
    );
    expect(dateLabel(DateTime.utc(2027, 1, 5)), '05/01/2027');
    expect(timeLabel(DateTime.utc(2026, 1, 1, 8, 5)), '08:05');
  });

  test('ngày trên thẻ lịch', () {
    expect(cardDayLabel(DateTime.utc(2026, 11, 28, 23), today), 'Hôm nay');
    expect(cardDayLabel(DateTime.utc(2026, 11, 30), today), 'T2 30/11');
    expect(cardDayLabel(DateTime.utc(2026, 12, 5), today), '05/12');
    expect(cardDayLabel(DateTime.utc(2026, 11, 20), today), '20/11');
    expect(cardDayLabel(DateTime.utc(2027, 1, 5), today), '05/01/2027');
  });

  test('ngày trên thẻ chốt luôn có thứ; khác năm thì ghi đủ', () {
    final today = DateTime.utc(2026, 11, 28);

    expect(weekdayDateLabel(today, today), 'T7 28/11');
    expect(weekdayDateLabel(DateTime.utc(2027, 1, 3), today), 'CN 03/01/2027');
  });
}

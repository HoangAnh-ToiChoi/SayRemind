import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/recurrence/wall_clock.dart';
import 'package:sayremind/screens/voice/helpers/multi_slots.dart';

void main() {
  final clock = WallClock('Asia/Ho_Chi_Minh');
  // 12:00 thứ Bảy 28/11/2026 giờ Việt Nam
  final now = DateTime.utc(2026, 11, 28, 5);

  DateTime retimed(DateTime wall, int hour, int minute) => clock.wallTimeOf(
    retime(clock.toUtc(wall), hour, minute, clock: clock, now: now),
  );

  test('đổi giờ vẫn đúng thứ đó, lần gần nhất tính từ bây giờ', () {
    // Thứ Tư tuần sau
    expect(
      retimed(DateTime.utc(2026, 12, 2, 7), 8, 30),
      DateTime.utc(2026, 12, 2, 8, 30),
    );
    // Lần đầu đang là tuần sau nữa vẫn kéo về lần gần nhất
    expect(
      retimed(DateTime.utc(2026, 12, 9, 7), 7, 0),
      DateTime.utc(2026, 12, 2, 7),
    );
  });

  test('hôm nay đúng thứ đó: giờ còn trước mặt thì là hôm nay', () {
    expect(
      retimed(DateTime.utc(2026, 12, 5, 9), 13, 0),
      DateTime.utc(2026, 11, 28, 13),
    );
  });

  test('hôm nay đúng thứ đó mà giờ đã qua hoặc đúng bây giờ: tuần sau', () {
    expect(
      retimed(DateTime.utc(2026, 11, 28, 13), 9, 0),
      DateTime.utc(2026, 12, 5, 9),
    );
    expect(
      retimed(DateTime.utc(2026, 11, 28, 13), 12, 0),
      DateTime.utc(2026, 12, 5, 12),
    );
  });

  test('chữ trên nút lưu theo số dòng đang chọn', () {
    expect(saveManyLabel(0), 'Lưu lịch');
    expect(saveManyLabel(1), 'Lưu 1 lịch');
    expect(saveManyLabel(3), 'Lưu 3 lịch');
  });
}

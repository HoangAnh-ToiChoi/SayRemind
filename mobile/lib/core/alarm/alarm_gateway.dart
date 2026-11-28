import 'scheduled_alarm.dart';

/// Phần chạm máy của báo thức. Là interface để test và bản xem thử dùng bản giả.
abstract interface class AlarmGateway {
  /// Khởi động và trả danh sách đã lưu TRƯỚC khi hệ thống dọn báo thức quá
  /// giờ; nhờ vậy mới biết lịch nào đã lỡ. Chỉ gọi một lần.
  Future<List<ScheduledAlarm>> start();

  Future<List<ScheduledAlarm>> scheduled();
  Future<Set<int>> ringingIds();

  /// Đặt báo thức theo âm và kiểu báo đang chọn; cùng mã thì thay cái cũ.
  Future<void> set(ScheduledAlarm alarm);

  /// File âm báo mà các báo thức đang đặt còn trỏ tới.
  Future<Set<String>> soundPaths();
  Future<void> stop(int id);
  Future<void> stopAll();

  /// Phát mỗi khi một báo thức bắt đầu kêu, kể cả cái đang kêu lúc mở app.
  Stream<ScheduledAlarm> get onRing;
}

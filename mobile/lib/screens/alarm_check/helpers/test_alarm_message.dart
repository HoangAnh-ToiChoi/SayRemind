import '../../../core/alarm/alarm_prefs.dart';

/// Câu báo sau khi đặt chuông thử, đúng với kiểu báo đang chọn.
String testAlarmMessage(AlarmStyle style) {
  final what = style.rings ? 'Chuông sẽ kêu' : 'Máy sẽ rung';
  return '$what sau 10 giây. Thử khóa màn hình để kiểm tra.';
}

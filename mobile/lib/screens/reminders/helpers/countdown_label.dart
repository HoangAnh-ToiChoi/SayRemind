/// "còn 2 giờ 15 phút". Làm tròn phút lên để không báo "còn 0 phút".
String countdownLabel(Duration left) {
  if (left < const Duration(minutes: 1)) return 'còn dưới 1 phút';
  final minutes = (left.inMicroseconds / Duration.microsecondsPerMinute).ceil();
  if (minutes < Duration.minutesPerHour) return 'còn $minutes phút';
  if (minutes < Duration.minutesPerDay) {
    final hours = minutes ~/ Duration.minutesPerHour;
    final rest = minutes % Duration.minutesPerHour;
    return rest == 0 ? 'còn $hours giờ' : 'còn $hours giờ $rest phút';
  }
  return 'còn ${minutes ~/ Duration.minutesPerDay} ngày';
}

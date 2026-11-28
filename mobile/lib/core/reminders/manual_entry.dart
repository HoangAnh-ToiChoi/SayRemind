/// Dữ liệu mở form tay thay cho đường giọng nói: câu đã nói và lý do (nếu có).
class ManualEntry {
  const ManualEntry({this.text = '', this.notice});

  final String text;
  final ({String title, String message})? notice;
}

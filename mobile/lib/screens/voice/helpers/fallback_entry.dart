import '../../../core/reminders/manual_entry.dart';
import '../../../services/api_exception.dart';

const _filled = 'Câu bạn nói đã được điền sẵn vào ô nội dung.';

/// AI không dùng được: mở form tay, giữ nguyên câu đã nói.
ManualEntry fallbackEntry(String heard, ApiException error) {
  final (title, message) = switch (error.code) {
    'AI_UNAVAILABLE' => ('Trợ lý AI đang lỗi', 'Bạn nhập tay nhé. $_filled'),
    'AI_QUOTA_EXCEEDED' => (
      'Hết lượt AI hôm nay',
      'Mai lại dùng được. $_filled',
    ),
    ApiException.networkCode => (
      'Không có mạng',
      '$_filled Cần có mạng để lưu lịch.',
    ),
    _ => ('AI chưa xử lý được', '${error.message} $_filled'),
  };
  return ManualEntry(text: heard, notice: (title: title, message: message));
}

const speechUnavailableEntry = ManualEntry(
  notice: (
    title: 'Máy không nhận được giọng nói',
    message: 'Máy chưa có dịch vụ nhận giọng nói tiếng Việt. Bạn nhập tay nhé.',
  ),
);

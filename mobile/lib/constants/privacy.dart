/// Trang chính sách đầy đủ, truyền bằng
/// `--dart-define=PRIVACY_POLICY_URL=...`. Trang được làm ở bước phát hành.
const privacyPolicyUrl = String.fromEnvironment('PRIVACY_POLICY_URL');

/// Tóm tắt theo spec mục 15.
const privacyPoints = [
  'App lấy email, tên và ảnh tài khoản Google để đăng nhập và hiện trong '
      'app. Ảnh đại diện được tải từ máy chủ của Google.',
  'Lịch nhắc và cài đặt được lưu trên máy chủ của SayRemind.',
  'Chữ chuyển từ giọng nói và lịch liên quan được gửi tới Gemini của Google '
      'để hiểu câu nói và tóm tắt.',
  'Nhận dạng giọng nói do dịch vụ trên điện thoại thực hiện; âm thanh bạn nói '
      'có thể được gửi tới nhà cung cấp dịch vụ đó.',
  'App không bán dữ liệu của bạn.',
  'Xóa tài khoản trong Cài đặt sẽ xóa toàn bộ dữ liệu.',
];

# Hướng dẫn cài đặt (phần người dùng tự làm)

Claude không tự tạo tài khoản, khóa API hay dịch vụ trả phí (CLAUDE.md mục 0.2). Các mục dưới sẽ được bổ sung chi tiết dần.

## Supabase

- Project đang dùng: ref `bufjlatphgwlslvtljqk` (`SUPABASE_URL=https://bufjlatphgwlslvtljqk.supabase.co`). Chạy migration trong SQL Editor của project này. Backend chỉ cần URL + service_role key, không cần mật khẩu DB.
Tạo project, lấy URL và service role key (chỉ để ở biến môi trường backend), chạy các file trong `backend/scripts/migrations/` theo thứ tự số.

**Trạng thái:** `001_init.sql` chưa chạy trên DB thật; chạy trong SQL Editor của Supabase, chạy 2 lần để chắc không lỗi.

## Google OAuth
Tạo 2 OAuth client trong Google Cloud Console:
- **Web client ID**: dùng làm `serverClientId` của `google_sign_in` trên Android, để idToken có audience là client này.
- **Android client**: nhập package name (applicationId đã chốt) và SHA-1 của khóa ký debug và release (thêm một client cho mỗi SHA-1).

Backend: đặt `GOOGLE_CLIENT_IDS` = các client ID chấp nhận, cách nhau bằng dấu phẩy (tối thiểu Web client ID; thêm Android client ID nếu muốn chấp nhận cả hai). idToken có audience ngoài danh sách này bị từ chối 401 `GOOGLE_TOKEN_INVALID`.

## Gemini API key
1. Vào Google AI Studio (https://aistudio.google.com/apikey), đăng nhập Google, bấm **Create API key**.
2. Đặt vào `backend/.env` (máy mình) và biến môi trường Railway: `GEMINI_API_KEY=<khóa>`. Không commit khóa, không đưa khóa vào app.
3. `GEMINI_MODEL` (tùy chọn): mặc định `gemini-2.5-flash`; đổi biến này nếu muốn model khác hoặc Google ngừng model đó.
4. Thử prompt: trong `backend/` chạy `npm run test:aiPrompts`. Lệnh gửi 20 câu tiếng Việt trong `scripts/aiPromptCases.json` tới Gemini thật (giờ giả lập cố định, không đụng database), giãn 7 giây mỗi câu nên mất khoảng 3 phút, in ĐÚNG/SAI từng câu kèm lý do. Có tính vào hạn mức của khóa. Model không tất định nên vài câu có thể đổi kết quả giữa các lần chạy.

Nếu mọi câu đều báo `AI_UNAVAILABLE`, đọc dòng lý do đi kèm: khóa sai, model không tồn tại, hết hạn mức, hoặc quá 10 giây. SDK `@google/genai` 3.6.1 mặc định gọi API bản `v1`; nếu Google báo không nhận trường `tools` / `systemInstruction`, đặt thêm `GOOGLE_GENAI_API_VERSION=v1beta` (SDK tự đọc biến này).

## Railway và biến môi trường
Tạo service từ `backend/`, đặt biến môi trường (Supabase, JWT secret, Gemini, Google client id) trong Railway; lấy URL HTTPS dán vào cấu hình app.

## Android SDK
Cài Android Studio hoặc command-line tools, chấp nhận license (`flutter doctor --android-licenses`) để chạy `flutter build apk --debug`.

## Chốt package id
Chọn applicationId cuối cùng (dạng `com.xxx.sayremind`) trước khi tạo client OAuth và Play Console; đổi sau sẽ phải làm lại các bước đó.

## Play Console
Tạo tài khoản nhà phát triển, tạo app, tạo khóa upload (`key.properties`, `*.jks` giữ ngoài git).

## Thử tay báo thức
Trên máy thật: cấp quyền thông báo, báo thức chính xác, tắt tối ưu pin; đặt lịch sau 2 phút, khóa màn hình, kiểm tra chuông + rung + đọc to + nút Hoãn / Xong.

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
Tạo khóa ở Google AI Studio, đặt vào `GEMINI_API_KEY` của backend. Không commit khóa.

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

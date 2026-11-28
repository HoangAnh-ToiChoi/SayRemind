# Tiến độ

Cập nhật: 2026-11-28 · Mã nguồn và tài liệu phát hành đã nằm trên `dev`.

## Đã xong

- Task 0 (harness), 1–8 (backend và tài liệu API), D (thiết kế): đã merge vào `dev`.
- Task 9–12 (khung Flutter, đăng nhập, recurrence Dart, danh sách, form, bản lưu tạm): đã merge vào `dev`.
- Task 13–16 (báo thức, quyền và kiểm tra báo thức, giọng nói và thẻ xác nhận, tóm tắt sáng, cài đặt, đăng xuất, xóa tài khoản): đã merge vào `dev`.
- Task 17, phần tài liệu: `README.md`, `docs/privacy.md` (bản nháp), `docs/security/`, `docs/setupGuide.md`, `docs/backlog.md`. Đã merge vào `dev`, kèm bản sửa log lỗi 5xx của backend (contract test hiện 243/243). PR `dev → main` chờ chủ dự án duyệt.

## Kết quả kiểm tra tại `0779b97`

Backend lint sạch, contract test 241/241; `flutter analyze` 0 issue, `flutter test` 741 qua; test hook 19/19; `npm audit --omit=dev` 0, `npm audit` còn 2 mức moderate (dev). Chi tiết: `docs/security/scanResults.md`.

## Chưa làm

- Duyệt và merge PR `dev → main` (chủ dự án quyết).
- `flutter build apk --debug`: **đã build được** ngày 2026-11-28 (`mobile/build/app/outputs/flutter-apk/app-debug.apk`). Manifest trong APK: `AlarmReceiver` `exported=false`, `allowBackup=false`. Chưa cài hay chạy trên máy nào.
- Gemini thật: ngày 2026-11-28 `test:aiPrompts` đúng 25/25 câu với `gemini-3.5-flash-lite` (phần hiểu câu lệnh; chưa thử tóm tắt buổi sáng). `gemini-2.5-flash` đã bị Google chặn với khóa mới; `gemini-3.8-flash` lúc thử bị quá tải, chậm hơn giới hạn 10 giây và hết hạn mức khóa.
- Chưa chạy: migration trên Supabase thật, đăng nhập Google thật, deploy Railway, thử trên máy Android. Giao diện mới thử trên bản xem thử web với dữ liệu giả.
- Semgrep, Gitleaks, OSV-Scanner: không cài, không chạy.

Việc chủ dự án phải làm: `docs/setupGuide.md`. Chỗ còn hở: `docs/backlog.md`, `docs/security/threatModel.md`. `docs/blockers.md` không có mục nào.

## Ghi nhớ khi làm tiếp

- Mỗi tính năng làm trên nhánh riêng từ `dev`, merge `--no-ff`. Vào `main` qua PR.
- `go_router` đang ghim `^17`; `alarm` 5.15.0: nâng bản thì đọc lại mã gói (receiver, màn khóa, `androidStaleAfter`).
- `/alarm/:id` được miễn redirect đăng nhập, nên đăng xuất phải hủy báo thức.
- Backend đọc `backend/.env` (tên biến xem `backend/src/configs/`). File này do người dùng tự quản lý, git bỏ qua, Claude không đọc.
- App không dùng `.env`: truyền `--dart-define`. Không đưa khóa bí mật của backend vào app.

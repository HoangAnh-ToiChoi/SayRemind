# Backlog

Ý tưởng nằm ngoài phạm vi v1 (CLAUDE.md mục 0.2). Mỗi ý một dòng: ngày, ý tưởng, lý do chưa làm.

- 2026-11-28 · Chặn access token của session đã logout (middleware auth kiểm session còn tồn tại) · v1 chấp nhận rủi ro token sống tối đa 15 phút sau logout.
- 2026-11-28 · Phát hiện dùng lại refresh token bị trộm (family_id hoặc bảng token đã dùng) để thu hồi cả chuỗi phiên · v1 chỉ xoay vòng, dùng lại thì 401.
- 2026-11-28 · aiLimiter đang chặn theo IP, có thể đổi keyGenerator sang user id · v1 đã có quota theo user mỗi ngày; theo IP có thể chặn nhầm nhiều người chung mạng.
- 2026-11-28 · Không trừ lượt AI khi Gemini lỗi (hoàn lượt khi 502) · v1 trừ trước khi gọi nên lượt hỏng vẫn tính, đổi lại không lách được quota bằng request lỗi.
- 2026-11-28 · Thêm note vào payload.current của /ai/command · v1 không gửi note cho AI; app lấy note cũ từ dữ liệu trên máy.
- Harness: `guardBash` đọc nhánh ở `CLAUDE_PROJECT_DIR`, không phải thư mục chạy lệnh, nên sai khi dùng git worktree (chặn nhầm, hoặc bỏ lọt commit thẳng trên `dev`).
- 2026-11-28 · Ký bản release bằng key riêng (key.properties + signingConfig trong build.gradle.kts) · hiện release còn ký bằng key debug, cần người dùng tạo keystore.
- 2026-11-28 · Nhúng font Be Vietnam Pro (các bước trong docs/setupGuide.md) · chưa có file font trong repo, app đang dùng font hệ thống.
- 2026-11-28 · guardBash đọc nhầm thư mục khi phiên đổi working directory/worktree → vừa chặn nhầm vừa có thể bỏ lọt commit trên dev; cần dùng cwd của lệnh · chưa làm: ngoài phạm vi task mobile, không sửa .claude/.
- 2026-11-28 · Dòng "Chính sách quyền riêng tư" ở màn đăng nhập bấm được để mở trang chính sách · chưa có URL trang công khai (làm ở giai đoạn phát hành).
- 2026-11-28 · Logo "G" nhiều màu trên nút Google như artboard Login · cần file logo chính thức theo hướng dẫn thương hiệu Google; hiện nút chỉ có chữ.
- 2026-11-28 · Test SqfliteReminderStore bằng SQLite thật (thêm dev dependency sqflite_common_ffi): giữ alarm_id khi replaceAll, clear xóa cả pending_done · chưa thêm gói mới, hiện chỉ bản trong bộ nhớ có test.
- 2026-11-28 · Khởi động lại máy trễ hơn 15 phút thì gói alarm bỏ báo thức, chỉ biết khi mở app (androidStaleAfter) · giữ nguyên vì spec cho phép báo "lỡ hẹn" lúc mở app; chủ dự án có thể đổi.
- 2026-11-28 · Thông báo của chuông đang kêu không có nút tắt · cố ý để lịch lặp được đặt lần kế tiếp từ màn báo thức.
- 2026-11-28 · Thông báo trên màn khóa hiện tên lịch và ghi chú · chưa có tùy chọn ẩn nội dung riêng tư.
- 2026-11-28 · Mở chính sách quyền riêng tư bằng trình duyệt từ màn Cài đặt (cần thêm gói url_launcher) · chưa có trang công khai; hiện app hiện bản tóm tắt và cho sao chép địa chỉ.

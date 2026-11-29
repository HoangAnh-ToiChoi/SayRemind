# Backlog

Ý tưởng nằm ngoài phạm vi v1 (CLAUDE.md mục 0.2). Mỗi ý một dòng: ngày, ý tưởng, lý do chưa làm.

- 2026-11-28 · Chặn access token của session đã logout (middleware auth kiểm session còn tồn tại) · v1 chấp nhận rủi ro token sống tối đa 30 phút sau logout.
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
- 2026-11-28 · Màn giọng nói bị che lúc đang chờ AI: lời gọi vẫn chạy tiếp, về sau vẫn có thể đọc to câu trả lời hoặc thay màn bằng form tay (`voice_provider.dart`, pause chỉ xử lý trạng thái đang nghe) · phát hiện khi viết tài liệu, chưa sửa code.
- 2026-11-28 · Log lỗi database thành `Server error: undefined` vì lỗi supabase-js là object thường, không có stack (`errorHandle.controller.js`) · suy ra từ code, chưa chạy với DB thật.
- 2026-11-28 · Gói alarm ghi tiêu đề, ghi chú ra logcat khi đặt lại sau khởi động (`BootReceiver.kt`) · nằm trong gói ngoài, cần cân nhắc cách xử lý.
- 2026-11-28 · App khác mở được MainActivity với intent giả thông báo buổi sáng (đưa app về màn danh sách) hoặc extra `route` · suy ra từ code, cần thử trên máy.
- 2026-11-28 · `/auth/google` và `/auth/refresh` chung bộ đếm 10 lượt/15 phút theo IP, người dùng chung IP dễ bị 429 · cần tách hoặc nới.
- 2026-11-28 · Không giới hạn số lịch mỗi user khi tạo; danh sách cắt ở 1000 nên lịch sau đó không được đặt chuông · v1 chưa cần.
- 2026-11-28 · Không dọn `user_sessions` hết hạn và `ai_usage` cũ; lịch đã xong giữ tới khi xóa tài khoản · cần quyết định thời gian giữ.
- 2026-11-28 · Trang web hướng dẫn xóa tài khoản (spec mục 15) chưa có · cần trước khi nộp CH Play.
- 2026-11-28 · Câu "xóa toàn bộ dữ liệu" trong `privacy.dart` rộng hơn thực tế (log, sao lưu, dữ liệu đã gửi Google) · sửa cùng lúc làm trang chính sách.
- 2026-11-28 · Gỡ quyền `ACCESS_NOTIFICATION_POLICY` do gói alarm gộp vào nếu không cần · cần build và thử máy.
- 2026-11-28 · Chuông không kêu được trước lần mở khóa đầu tiên sau khởi động lại (cần receiver directBootAware nhận LOCKED_BOOT_COMPLETED và lưu báo thức, âm báo ở vùng device-protected) · nằm trong gói `alarm`, v1 chấp nhận.
- 2026-11-28 · Âm báo chỉ được kiểm tra lúc đặt báo thức; gói `alarm` không tự đổi sang âm khác nếu lúc kêu không mở được (ví dụ người dùng đổi chuông mặc định của máy thành "Không có" sau khi đặt) · app đặt lại mỗi lần đồng bộ nên cửa sổ hở là từ lúc đổi tới lần mở app kế tiếp; muốn kín cần sửa gói.
- 2026-11-29 · Chụp ảnh thời khóa biểu → AI đọc ra danh sách lịch, người dùng sửa / bỏ tick rồi mới lưu (người dùng đề xuất) · hoãn sau tính năng chọn nhiều thứ. Cần giải trước: đổi "tiết" ra giờ; ngày hết học kỳ (lịch tuần đang lặp mãi); nhắc trước giờ học; bước xem lại vì AI có thể đọc sai; ảnh có tên, MSSV gửi sang Google (xin đồng ý, không lưu ảnh, sửa chính sách riêng tư, đọc điều khoản dữ liệu Gemini); body API giới hạn 1 MB; cần gói chọn / chụp ảnh. Nên thử vài ảnh thật trước khi làm giao diện.
- 2026-11-29 · Gom các lịch tạo cùng một câu "nhiều thứ" thành một nhóm để sửa / xóa một lần · bản đầu lưu thành các lịch tuần riêng, không đổi database.

# Nghiên cứu thị trường — app nhắc hẹn bằng giọng nói

Ngày: 2026-11-28. Nguồn: tìm kiếm web (trang CH Play / App Store của nhà phát triển, bài tổng hợp, blog kỹ thuật, diễn đàn). Đây là khảo sát nhanh để định hướng UI, chưa phải khảo sát người dùng.

## App tham khảo

| App | Nền tảng | Điểm đáng học | Điểm yếu / người dùng chê |
|---|---|---|---|
| Google Assistant / Google Keep | Android | Hiểu câu nói tự nhiên tốt; Keep có ghi chú bằng giọng | Không rõ hỗ trợ đặt nhắc hẹn bằng giọng tiếng Việt; nhắc là thông báo thường, dễ lỡ |
| Microsoft To Do | Android | Có trang hướng dẫn bỏ tối ưu pin theo từng hãng máy | Nhắc phụ thuộc cài đặt hệ thống, có thể bị Android chặn |
| TaskPeer: Voice To Do Planner | Android | Nói như nói chuyện ("mai gọi ngân hàng") | Lệnh giọng cần mạng |
| Voice Task Reminder | Android | Đọc to lời nhắc (TTS), nhập bằng giọng | Giao diện cũ, chỉ có mô tả của nhà phát triển |
| Voxminder | Android | Tập trung vào lịch tạo bằng giọng, gõ được khi offline | Thông tin chỉ từ bài tổng hợp |
| Nhắc lịch AI | iOS | Tiếng Việt, gọi điện nhắc bằng giọng tổng hợp | Chỉ có iOS |
| Google Clock (Pixel) | Android | Màn báo thức chuẩn | Có báo cáo lỗi lỡ báo thức trên Pixel từ 2021 chưa được sửa |

## Phát hiện chính

1. **Độ tin cậy quan trọng hơn tính năng giọng nói.** Bài viết duy nhất có mô tả cách đánh giá dùng tiêu chí "thông báo có kêu đúng giờ không". Lời chê lớn nhất của cả nhóm app này là nhắc trễ hoặc không kêu.
2. **Pin là thủ phạm số 1.** Không có quyền báo thức chính xác, Android gom nhắc lại và có thể trễ hàng giờ. Samsung, Xiaomi, OnePlus, Vivo, OPPO còn có tối ưu pin riêng chồng lên. Microsoft phải viết hẳn hướng dẫn cho từng hãng.
3. **Chưa có app Android tiếng Việt nổi bật** kết hợp nói tự nhiên, AI hiểu ngày giờ và báo thức toàn màn hình. Các app tiếng Việt tìm thấy đều là iOS hoặc app ghi chú chung.
4. **"Nói như nói chuyện"** là cách mô tả mà các app giọng nói đều dùng: người dùng không muốn học cú pháp lệnh.

## Quyết định thiết kế rút ra

| Phát hiện | Quyết định trong SayRemind |
|---|---|
| Lỡ nhắc là lỗi chí mạng | Báo thức toàn màn hình, không dùng thông báo thường; màn **Kiểm tra báo thức** có nút "Thử kêu sau 10 giây" |
| Tối ưu pin theo hãng | Màn hướng dẫn quyền từng bước, có bước bỏ tối ưu pin; Cài đặt hiện "1 việc cần bật" khi thiếu quyền |
| Nói tự nhiên | Màn Đang nghe có ví dụ câu nói thật; không có cú pháp lệnh |
| AI có thể hiểu sai | Thẻ xác nhận luôn hiện "Bạn nói: …" để đối chiếu; sửa từng ô trước khi lưu; sửa lịch hiện bảng cũ → mới |
| Mất mạng / AI lỗi | Form tay điền sẵn câu nói, banner nói rõ lý do; danh sách lỗi mạng vẫn hiện bản lưu và trấn an "báo thức vẫn kêu đúng giờ" |
| Người hay quên đọc nhanh | Danh sách có thẻ "Việc kế tiếp · còn X giờ"; giờ in đậm cỡ 18 bên trái mỗi thẻ |
| Đọc to lời nhắc | Màn báo thức hiện dòng "Đang đọc: …"; màn tóm tắt có nút Nghe lại |

## Nguồn

- [AudioTask: Notes & Reminders — Google Play](https://play.google.com/store/apps/details?id=com.audiotask)
- [TaskPeer: Voice To Do Planner — Google Play](https://play.google.com/store/apps/details?id=app.taskpeer)
- [Voice Task Reminder — AppBrain](https://www.appbrain.com/app/voice-task-reminder/com.faridgem.voicetaskreminder)
- [The Best Voice Note Apps in 2026 — iTechGuides](https://www.itechguides.com/best/voice-note-apps/)
- [Voice reminder app — yougot.ai](https://www.yougot.ai/blog/reminders/general-reminders/voice-reminder-app)
- [Why your Android reminder app is silently failing you — DEV Community](https://dev.to/amit_raz_4280cb3a49bb4086/why-your-android-reminder-app-is-silently-failing-you-and-how-to-fix-it-2ff2)
- [Troubleshoot reminder issues in Microsoft To Do for Android](https://support.microsoft.com/en-us/todo/troubleshoot-reminder-issues-in-microsoft-to-do-for-android)
- [My reminder app's one job was to remind you — Indie Hackers](https://www.indiehackers.com/post/growbook-my-reminder-apps-one-job-was-to-remind-you-it-didn-t-d131f99db7)
- [Google Pixel missing alarms poll — Android Authority](https://www.androidauthority.com/google-pixel-missing-alarms-poll-3575639)
- [Alarms don't go off on Vivo, OPPO because of doze mode — GitHub discussion](https://github.com/WrichikBasu/ShakeAlarmClock/discussions/61)
- [9 ứng dụng nhắc nhở tốt nhất cho Android — FPT Shop](https://fptshop.com.vn/tin-tuc/for-gamers/8-ung-dung-nhac-nho-tot-nhat-cho-android-34738)
- [Ứng dụng nhắc nhở — Di Động Việt](https://didongviet.vn/dchannel/ung-dung-nhac-nho/)
- [Nhắc lịch AI — App Store](https://apps.apple.com/vn/app/id6499468129)

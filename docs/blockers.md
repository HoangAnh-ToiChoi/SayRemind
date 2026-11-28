# Blockers

Lỗi đã thử đủ 3 lần mà chưa qua (CLAUDE.md mục 0.4). Mỗi mục ghi: task, lỗi, 3 giả thuyết đã thử, log cuối.

## 2026-11-28 · Ghép nối adb qua Wi-Fi (realme C100x, adb 37.0.3, Windows)

Lỗi: `adb pair` trả `error: protocol fault (couldn't read status message): No error`; `adb connect` thất bại.

| Lần | Giả thuyết và cách thử | Kết quả |
|---|---|---|
| 1 | Ghép thẳng bằng mã và cổng trong ảnh | `protocol fault` |
| 2 | Dịch vụ adb trên máy tính bị kẹt: `kill-server` rồi ghép lại | `protocol fault`; lúc này cổng ghép nối cũ đã đóng |
| 3 | Mã đã hết hạn: lấy mã mới, cổng khớp với `adb mdns services` | `protocol fault`, sau đó điện thoại phát cổng ghép nối khác |

Log cuối: `mdns services` vẫn thấy điện thoại, cổng `_adb-tls-connect` mở. Chưa rõ nguyên nhân. Chưa thử: `adb pair` do người dùng tự gõ trong terminal, bản platform-tools khác, tường lửa, USB.

Không chặn việc cài app: dùng link tải APK trong mạng Wi-Fi.

**Đã qua (2026-11-28, người dùng gửi mã mới và yêu cầu thử lại):** đặt `ADB_MDNS_OPENSCREEN=0`, `adb kill-server`, `adb start-server`, rồi `adb pair` và `adb connect` thành công. Lần này đổi cả mã lẫn biến môi trường nên chưa chắc chắn biến đó là nguyên nhân. App đã cài (bản profile arm64) và mở được trên realme C100x, Android 16.

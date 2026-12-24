# Thiết kế: nói một câu, đặt lịch cho nhiều thứ trong tuần

Ngày 2026-11-29. Trạng thái: **đã duyệt và đã code**. Đổi so với bản đầu theo yêu cầu người dùng: mỗi thứ được một giờ riêng (`slots` thay cho `weekdays`), tối đa 14 lịch một lần, thẻ cho đổi giờ từng dòng. Mục 3–6 dưới đây đã sửa theo.

## 1. Để làm gì

Câu "Đặt báo thức 5:30 sáng thứ ba, thứ năm, thứ bảy" hiện bị trả lời là chưa hỗ trợ. Sau thay đổi này, app hiện một thẻ liệt kê 3 thứ, bấm một lần là lưu cả 3.

Cách làm: mỗi thứ là **một lịch `weekly` bình thường**. Database, cách tính lặp, báo thức, bản lưu tạm và danh sách giữ nguyên.

## 2. Luồng

```
câu nói → /ai/command → Gemini gọi create_reminder, kèm weekdays [2,4,6]
        → server tự tính ngày đầu tiên của từng thứ
        → { action: "create_many", payload: { items: [3 lịch weekly] } }
        → thẻ xác nhận (bỏ chọn được từng thứ)
        → POST /api/reminders/batch → lưu một lượt
        → app ghi bản lưu tạm, đặt báo thức như lịch thường
```

## 3. AI (không thêm tool thứ 5)

- `create_reminder` nhận thêm `slots`: mảng `{ weekday: tên thứ (`thu_hai` … `chu_nhat`, đổi từ số ngày 2026-12-24 vì model nhầm thứ Bảy), time: "HH:mm" }`, tối đa 14. Có `slots` thì không cần `remind_at`, `repeat`.
- **Model chỉ chọn thứ và giờ, server tính ngày** (`aiWeekly.service.js`): lần gần nhất của thứ đó, đúng hoặc trước giờ hiện tại thì sang tuần sau.

| Server nhận | Trả về |
|---|---|
| Không có `slots` | `create` như trước |
| 1 cặp (sau khi bỏ trùng) | `create`, lặp `weekly` |
| Từ 2 cặp | `create_many`, xếp từ thứ Hai rồi theo giờ |
| Đủ 7 thứ cùng một giờ | `create`, lặp `daily` |
| Thứ ngoài 1–7, giờ sai dạng, quá 14 | 502 `AI_UNAVAILABLE`, app mở form tay |

Vẫn chưa hỗ trợ: hai việc khác nội dung trong một câu (`nhieu_viec`); cách tuần, "thứ Hai đầu tiên của tháng", lặp đến một ngày, đổi lịch có sẵn sang nhiều thứ (`lap_chua_ho_tro`).

## 4. API lưu một lượt

`POST /api/reminders/batch`, 1–14 phần tử, cùng luật kiểm như tạo một lịch, ghi bằng một lệnh insert. Không tốn lượt AI, không cần migration.

## 5. Thẻ xác nhận trên app

```
Bạn nói: "…"
Chốt các lịch này nhé?
  [ Việc cần nhắc ]            (một tên cho cả bộ)
Lặp hằng tuần vào
  [x] Thứ Tư    · Lần đầu 02/12      07:00
  [x] Thứ Bảy   · Lần đầu 05/12      11:00
  + Thêm ghi chú
[ Hủy ]          [ Lưu 2 lịch ]
```

- Chạm dòng để bỏ hoặc chọn lại; chạm giờ để đổi giờ riêng dòng đó (giữ nguyên thứ).
- Bỏ hết thì nút lưu mờ đi. Đang lưu thì khóa thẻ; lỗi thì giữ thẻ, có nút thử lại.

## 6. Chấp nhận ở bản đầu

- Danh sách hiện mỗi lịch một dòng; muốn bỏ cả bộ phải xóa từng dòng (gom nhóm ở backlog).
- Form gõ tay chưa có ô chọn nhiều thứ.
- Thẻ không đổi được thứ hay thêm dòng mới; cần thì nói lại.
- Mất mạng đúng lúc server vừa lưu xong, bấm thử lại có thể bị trùng.
- App bản cũ gặp `create_many` sẽ mở form gõ tay.

## 7. Thứ tự làm và kiểm

1. Backend, viết test trước: tính ngày theo thứ (qua nửa đêm, đúng thứ hôm nay, múi giờ khác), bảng ở mục 3, route batch (đúng, sai đầu vào, quá 7 phần tử, giờ đã qua).
2. Mobile, viết test trước: đọc `create_many`, hàm chọn / bỏ thứ, thẻ mới, lưu một lượt và đặt báo thức.
3. Tài liệu `docs/api.md`, thêm câu mẫu vào `scripts/aiPromptCases.json`.
4. Review (kèm bảo mật: thêm STRIDE cho route mới, quét lại), merge vào `dev`, build APK.
5. Thử trên máy thật bằng câu thật. Test tự động giả lập Gemini nên không chứng minh được AI hiểu đúng.

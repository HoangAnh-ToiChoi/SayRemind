# Thiết kế: nói một câu, đặt lịch cho nhiều thứ trong tuần

Ngày 2026-11-29. Trạng thái: **chờ duyệt, chưa code**.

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

- `create_reminder` thêm tham số tùy chọn `weekdays`: mảng số 1–7, thứ Hai là 1, Chủ nhật là 7.
- Prompt dạy: "thứ 3, 5, 7" → `[2,4,6]`; "từ thứ 2 đến thứ 6" → `[1,2,3,4,5]`; "cuối tuần nào cũng…" → `[6,7]`. Chỉ dùng khi người dùng muốn nhắc đều hằng tuần.
- **Model chỉ chọn thứ và giờ, server tính ngày.** Server lấy giờ trong `remind_at` (theo múi giờ người dùng), rồi tìm lần kế tiếp của từng thứ tính từ bây giờ. Hôm nay đúng thứ đó mà giờ đã qua thì sang tuần sau.

| Server nhận | Trả về |
|---|---|
| Không có `weekdays` | `create` như hiện nay |
| 1 thứ (sau khi bỏ trùng) | `create`, lặp `weekly` |
| 2–6 thứ | `create_many`, xếp từ thứ Hai |
| Đủ 7 thứ | `create`, lặp `daily` |
| Số ngoài 1–7 hoặc sai kiểu | 502 `AI_UNAVAILABLE`, app mở form tay như hiện nay |

Vẫn trả lời "chưa hỗ trợ": cách tuần, "thứ Hai đầu tiên của tháng", lặp đến một ngày nào đó, đổi lịch có sẵn sang nhiều thứ. Mỗi thứ một giờ khác nhau hoặc một việc khác nhau vẫn là `nhieu_viec`. Câu "chưa hỗ trợ" đổi lại để nhắc rằng chọn được thứ trong tuần.

## 4. API lưu một lượt

`POST /api/reminders/batch`, body `{ items: [...] }`, từ 1 đến 7 phần tử.

- Có `auth`; `user_id` lấy từ token. Mỗi phần tử kiểm bằng đúng schema của `POST /api/reminders`, kể cả luật không đặt giờ đã qua.
- Ghi bằng **một lệnh insert nhiều dòng**: được hết hoặc không được gì. Không có cảnh lưu nửa chừng.
- Trả 201 kèm danh sách lịch đã tạo, có `next_at`.
- Không tốn lượt AI. Không cần migration.

## 5. Thẻ xác nhận trên app

```
Bạn nói: "…"
Chốt các lịch này nhé?
  [ Tên việc            ]
  Giờ        05:30        (bấm để đổi, áp cho cả bộ)
  Lặp hằng tuần vào
  [T3] [T5] [T7]          (bấm để bỏ hoặc chọn lại)
  Lần đầu: Thứ Ba 01/12
[ Hủy ]          [ Lưu 3 lịch ]
```

- Chỉ hiện các thứ AI đề xuất; muốn thêm thứ khác thì nói lại.
- Bỏ chọn hết thì nút lưu mờ đi.
- Đang lưu thì khóa thẻ. Lỗi thì giữ nguyên thẻ và có nút thử lại.
- Câu báo sau khi lưu: "Đã lưu 3 lịch."
- Không đủ mạng thì không tạo được, như quy ước v1.

## 6. Chấp nhận ở bản đầu

- Danh sách hiện mỗi thứ **một dòng riêng**. Muốn bỏ cả bộ phải xóa từng dòng; nói "xóa báo thức 5:30" thì app hỏi lại muốn xóa cái nào. Gom nhóm đã ghi vào backlog.
- Form gõ tay chưa có ô chọn nhiều thứ.
- Mất mạng đúng lúc server vừa lưu xong, bấm thử lại có thể bị trùng (tạo một lịch hiện nay cũng vậy).
- App bản cũ chưa hiểu `create_many` nên sẽ mở form gõ tay. Thứ tự phát hành: server trước hay sau đều không làm app cũ sập, nhưng phải cài APK mới mới dùng được tính năng.

## 7. Thứ tự làm và kiểm

1. Backend, viết test trước: tính ngày theo thứ (qua nửa đêm, đúng thứ hôm nay, múi giờ khác), bảng ở mục 3, route batch (đúng, sai đầu vào, quá 7 phần tử, giờ đã qua).
2. Mobile, viết test trước: đọc `create_many`, hàm chọn / bỏ thứ, thẻ mới, lưu một lượt và đặt báo thức.
3. Tài liệu `docs/api.md`, thêm câu mẫu vào `scripts/aiPromptCases.json`.
4. Review (kèm bảo mật: thêm STRIDE cho route mới, quét lại), merge vào `dev`, build APK.
5. Thử trên máy thật bằng câu thật. Test tự động giả lập Gemini nên không chứng minh được AI hiểu đúng.

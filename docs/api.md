# API backend SayRemind

Viết theo code trong `backend/src/`. Tài liệu lệch code thì code là đúng.

## Danh sách endpoint

| Method | Đường dẫn | Auth | Rate limit (ngoài mức chung) |
|---|---|---|---|
| GET | `/api/health` | không | – |
| POST | `/api/auth/google` | không | auth |
| POST | `/api/auth/refresh` | không | auth |
| POST | `/api/auth/logout` | có | – |
| GET | `/api/auth/me` | có | – |
| DELETE | `/api/auth/me` | có | – |
| GET | `/api/reminders` | có | – |
| POST | `/api/reminders` | có | – |
| PATCH | `/api/reminders/:id/done` | có | – |
| PATCH | `/api/reminders/:id` | có | – |
| DELETE | `/api/reminders/:id` | có | – |
| GET | `/api/settings` | có | – |
| PATCH | `/api/settings` | có | – |
| POST | `/api/ai/command` | có | ai (và quota 50 lượt/ngày) |
| POST | `/api/ai/summary` | có | ai (không gọi AI, không tính quota) |

## Quy ước chung

### Request

- Mọi đường dẫn có tiền tố `/api`.
- Body là JSON, gửi kèm `Content-Type: application/json`, tối đa 1 MB. Thiếu header này thì server coi như body rỗng `{}`.
- Trường lạ trong body / query bị bỏ qua (không báo lỗi).

### Thời gian

`from`, `to`, `remind_at` phải là ISO 8601 **có giây** và có `Z` hoặc offset dạng `+07:00`. Hợp lệ: `2026-12-01T09:00:00+07:00`, `2026-12-01T02:00:00.000Z`. Bị từ chối: thiếu giây, thiếu múi giờ, `+0700`, `+07`.

**Trong query string phải `encodeURIComponent` từng giá trị** (Dart: `Uri.encodeComponent`, hoặc truyền qua `queryParameters` của dio). Dấu `+` viết trần trong URL bị hiểu là dấu cách, server trả 400 `VALIDATION_ERROR`.

```
Sai : /api/reminders?from=2026-12-01T00:00:00+07:00&to=2026-12-02T00:00:00+07:00
Đúng: /api/reminders?from=2026-12-01T00%3A00%3A00%2B07%3A00&to=2026-12-02T00%3A00%3A00%2B07%3A00
```

Thời gian trong response có thể ở hai cách viết: cột đọc từ DB (`remind_at`, `created_at`, `updated_at`) giữ dạng Supabase trả về (ví dụ `2026-12-01T02:00:00+00:00`); trường do server tính (`next_at`, `items[].time`) có dạng `2026-12-01T02:00:00.000Z`. Client nên parse thành thời điểm, không so sánh chuỗi.

`timezone` là tên IANA, tối đa 64 ký tự (ví dụ `Asia/Ho_Chi_Minh`). Chuỗi offset như `+07:00` bị từ chối.

### Response thành công

```json
{ "success": true, "data": { "status": "ok" }, "message": "OK" }
```

- `message` mặc định là `"OK"`.
- Không có dữ liệu thì **không có khóa `data`** (đăng xuất, xóa tài khoản).
- Khung có hỗ trợ `meta` nhưng v1 chưa endpoint nào trả.
- Status 200; riêng tạo lịch là 201.

### Response lỗi

```json
{
  "success": false,
  "message": "Dữ liệu không hợp lệ",
  "code": 400,
  "error": "VALIDATION_ERROR",
  "errors": [{ "field": "title", "message": "title là bắt buộc" }]
}
```

- **`error`** là mã chuỗi ổn định. **Client chỉ nên rẽ nhánh theo `error`** (kèm HTTP status).
- **`code` không cùng kiểu:** lỗi nghiệp vụ (các nhóm xác thực, tài khoản, lịch, AI) trả `code` là **chuỗi** giống `error`; lỗi chung, lỗi DB và rate limit trả `code` là **số** bằng HTTP status.
- `errors` chỉ có ở `VALIDATION_ERROR`. `field` là tên trường (`""` khi lỗi áp cho cả body).

Ví dụ lỗi nghiệp vụ:

```json
{ "success": false, "message": "Phiên đăng nhập đã hết hạn.", "code": "ACCESS_TOKEN_EXPIRED", "error": "ACCESS_TOKEN_EXPIRED" }
```

### Mã lỗi (nguồn: `backend/src/constants/errors.js`)

| Status | `error` | Kiểu `code` | Khi nào |
|---|---|---|---|
| 401 | `ACCESS_TOKEN_MISSING` | chuỗi | Thiếu header `Authorization: Bearer …` |
| 401 | `ACCESS_TOKEN_EXPIRED` | chuỗi | Access token hết hạn |
| 401 | `ACCESS_TOKEN_INVALID` | chuỗi | Token sai chữ ký / sai dạng / không có `sub` |
| 401 | `GOOGLE_TOKEN_INVALID` | chuỗi | idToken sai, hết hạn, sai audience hoặc không kiểm được với Google |
| 401 | `GOOGLE_EMAIL_UNVERIFIED` | chuỗi | Email Google chưa xác minh |
| 401 | `REFRESH_TOKEN_INVALID` | chuỗi | Refresh token sai, đã dùng, hết hạn, đã đăng xuất, hoặc user không còn |
| 404 | `USER_NOT_FOUND` | chuỗi | Tài khoản không còn |
| 404 | `REMINDER_NOT_FOUND` | chuỗi | Lịch không tồn tại hoặc của người khác |
| 400 | `REMINDER_IN_PAST` | chuỗi | Lịch không lặp có giờ nhắc không ở tương lai |
| 400 | `REMINDER_REPEATING_CANNOT_DONE` | chuỗi | Đánh dấu xong lịch lặp |
| 502 | `AI_UNAVAILABLE` | chuỗi | Gemini lỗi, quá 10 giây hoặc trả sai dạng |
| 429 | `AI_QUOTA_EXCEEDED` | chuỗi | Hết 50 lượt AI trong ngày |
| 500 | `INTERNAL_SERVER_ERROR` | số | Lỗi không nhận diện được (DB, thiếu cấu hình…) |
| 400 | `VALIDATION_ERROR` | số | Body / query / params không qua zod |
| 400 | `MALFORMED_JSON` | số | Body không phải JSON hợp lệ |
| 413 | `PAYLOAD_TOO_LARGE` | số | Body vượt 1 MB |
| 404 | `ROUTE_NOT_FOUND` | số | Không có route (`message`: `Endpoint not found`) |
| 429 | `TOO_MANY_REQUESTS` | số | Vượt rate limit theo IP |
| 409 | `DUPLICATE_ENTRY` | số | DB trùng khóa duy nhất (SQLSTATE 23505) |
| 400 | `INVALID_REFERENCE` | số | DB sai khóa ngoại (23503), ví dụ ghi dữ liệu cho tài khoản đã xóa |
| 400 | `INVALID_DATA_FORMAT` | số | DB sai định dạng dữ liệu (22P02) |

**Lỗi có thể gặp ở mọi endpoint:** `TOO_MANY_REQUESTS`, `INTERNAL_SERVER_ERROR`. Request có body JSON thêm `MALFORMED_JSON` và `PAYLOAD_TOO_LARGE`.

**Mọi endpoint cần auth** thêm 3 mã: `ACCESS_TOKEN_MISSING`, `ACCESS_TOKEN_EXPIRED`, `ACCESS_TOKEN_INVALID`. Các mục bên dưới gọi chung là "lỗi auth".

Đường dẫn lạ dưới `/api/reminders`, `/api/settings`, `/api/ai` mà không có token sẽ nhận 401 chứ không phải 404, vì auth gắn cho cả nhóm.

### Rate limit (theo IP)

| Tên | Giới hạn | Áp cho |
|---|---|---|
| chung | 100 request / 60 giây | mọi request `/api/*`, kể cả health |
| auth | 10 request / 15 phút | `/auth/google` và `/auth/refresh`, **dùng chung một bộ đếm** |
| ai | 20 request / 60 giây | `/ai/command` và `/ai/summary`, dùng chung; chỉ đếm request đã qua auth |

Các mức cộng dồn. Response kèm header `RateLimit-Policy`, `RateLimit-Limit`, `RateLimit-Remaining`, `RateLimit-Reset`; khi bị chặn có thêm `Retry-After`. Server tin 1 lớp proxy (`trust proxy = 1`) để lấy IP thật.

```json
{ "success": false, "message": "Quá nhiều yêu cầu, vui lòng thử lại sau.", "code": 429, "error": "TOO_MANY_REQUESTS" }
```

### Xác thực và refresh xoay vòng

- Gửi `Authorization: Bearer <accessToken>` (đúng chữ `Bearer` và một dấu cách). Không dùng cookie.
- Access token: JWT HS256, sống **15 phút**. Refresh token: chuỗi ngẫu nhiên, sống **30 ngày**, server chỉ lưu hash.
- **Mỗi refresh token dùng đúng một lần.** `/auth/refresh` hủy token cũ và trả cặp mới; client phải lưu ngay cả hai. Token mới có hạn 30 ngày tính từ lúc đổi.
- Client chỉ nên chạy **một** lệnh refresh tại một thời điểm: hai request cùng dùng một token thì tối đa một bên thành công.
- Luồng khuyên dùng: nhận 401 `ACCESS_TOKEN_EXPIRED` → refresh một lần → gửi lại request. Nhận `REFRESH_TOKEN_INVALID` → xóa token, về màn đăng nhập. Lỗi mạng, 429 hoặc 500 khi refresh chưa chắc là token hỏng. Nếu server đã đổi token mà client không nhận được response, lần thử lại sẽ nhận `REFRESH_TOKEN_INVALID` và phải đăng nhập lại.
- Đăng xuất hủy refresh token của phiên, nhưng access token đã phát vẫn qua được auth tới khi hết hạn (tối đa 15 phút). Client phải tự xóa.

---

## Health

### GET /api/health

Không auth. Chỉ cho biết tiến trình đang chạy, **không** kiểm DB hay biến môi trường.

200:

```json
{ "success": true, "data": { "status": "ok" }, "message": "OK" }
```

---

## Auth

Đối tượng `user`: `{ id, email, full_name, avatar_url }` (`full_name`, `avatar_url` có thể `null`).

### POST /api/auth/google

Không auth. Rate limit: chung + auth.

| Body | Kiểu | Giới hạn |
|---|---|---|
| `idToken` | string, bắt buộc | 20–4096 ký tự |

Tạo user nếu chưa có; nếu có thì cập nhật email / tên / ảnh theo Google. Mỗi lần đăng nhập tạo một phiên mới.

200:

```json
{
  "success": true,
  "data": {
    "accessToken": "<jwt>",
    "refreshToken": "<chuỗi base64url 64 ký tự>",
    "user": {
      "id": "7f0c1f2e-1111-4c22-9a33-123456789abc",
      "email": "an@example.com",
      "full_name": "Nguyễn An",
      "avatar_url": "https://example.com/an.png"
    }
  },
  "message": "Đăng nhập thành công"
}
```

Lỗi: 400 `VALIDATION_ERROR` · 401 `GOOGLE_TOKEN_INVALID` · 401 `GOOGLE_EMAIL_UNVERIFIED` · 429 `TOO_MANY_REQUESTS`.

### POST /api/auth/refresh

Không auth (không cần access token). Rate limit: chung + auth.

| Body | Kiểu | Giới hạn |
|---|---|---|
| `refreshToken` | string, bắt buộc | 20–200 ký tự |

200: `data` cùng dạng `/api/auth/google` (`accessToken`, `refreshToken` mới, `user`), `message` là `"OK"`.

Lỗi: 400 `VALIDATION_ERROR` · 401 `REFRESH_TOKEN_INVALID` · 429 `TOO_MANY_REQUESTS`.

### POST /api/auth/logout

Cần auth. Không body. Hủy phiên gắn với access token đang dùng; gọi lại vẫn 200.

200:

```json
{ "success": true, "message": "Đã đăng xuất" }
```

Lỗi: lỗi auth.

### GET /api/auth/me

Cần auth.

200:

```json
{
  "success": true,
  "data": { "id": "7f0c1f2e-1111-4c22-9a33-123456789abc", "email": "an@example.com", "full_name": "Nguyễn An", "avatar_url": null },
  "message": "OK"
}
```

Lỗi: lỗi auth · 404 `USER_NOT_FOUND`.

### DELETE /api/auth/me

Cần auth. Không body. Xóa user và (cascade) mọi phiên, lịch, cài đặt, lượt AI. Gọi lại vẫn 200. Client phải xóa token ngay.

200:

```json
{ "success": true, "message": "Đã xóa tài khoản" }
```

Lỗi: lỗi auth.

---

## Reminders

Đối tượng lịch (mọi endpoint trừ xóa):

```json
{
  "id": "3b1d9a40-2222-4d55-8e66-abcdefabcdef",
  "user_id": "7f0c1f2e-1111-4c22-9a33-123456789abc",
  "title": "Đi nha sĩ",
  "note": null,
  "remind_at": "2026-12-01T08:00:00+00:00",
  "repeat": "none",
  "done": false,
  "created_at": "2026-11-28T03:00:00.123456+00:00",
  "updated_at": "2026-11-28T03:00:00.123456+00:00",
  "next_at": "2026-12-01T08:00:00.000Z"
}
```

- `remind_at`: lần nhắc đầu tiên. `repeat`: `none` | `daily` | `weekly` | `monthly`.
- `next_at`: lần kêu kế tiếp sau thời điểm hiện tại, tính theo `timezone` trong cài đặt của user (chưa có hoặc hỏng thì `Asia/Ho_Chi_Minh`). `null` khi lịch không lặp đã qua giờ. Server tính theo giờ nhắc, không xét `done`: lịch đã xong nhưng giờ còn ở tương lai vẫn có `next_at`.

| Trường body | Kiểu | Giới hạn |
|---|---|---|
| `title` | string | cắt khoảng trắng hai đầu, còn 1–120 ký tự |
| `note` | string hoặc `null` | tối đa 500 ký tự |
| `remind_at` | string | ISO có giây và múi giờ |
| `repeat` | string | một trong 4 giá trị trên |

`:id` phải là UUID, sai dạng trả 400 `VALIDATION_ERROR` (`field: "id"`).

### GET /api/reminders

Cần auth.

| Query | Kiểu | Giới hạn |
|---|---|---|
| `from` | ISO, tùy chọn | phải đi cùng `to` |
| `to` | ISO, tùy chọn | sau `from`, cách nhau tối đa 366 ngày |

Nhớ encode (xem mục "Thời gian").

- Chỉ trả lịch `done = false` (lịch lặp luôn nằm trong nhóm này).
- Không có `from`/`to`: trả tất cả, **kể cả lịch không lặp đã lỡ** (`next_at: null`).
- Có `from`/`to`: giữ lịch có ít nhất một lần kêu trong khoảng `[from, to)`. `next_at` vẫn tính từ hiện tại nên có thể nằm ngoài khoảng.
- Sắp theo `next_at` tăng dần, `null` xếp cuối.
- Không phân trang. Server đọc tối đa 1000 lịch chưa xong (lấy theo `remind_at` tăng dần) rồi mới lọc.

200: `data` là mảng đối tượng lịch (rỗng là `[]`).

```json
{
  "success": true,
  "data": [
    {
      "id": "3b1d9a40-2222-4d55-8e66-abcdefabcdef",
      "user_id": "7f0c1f2e-1111-4c22-9a33-123456789abc",
      "title": "Uống thuốc",
      "note": "Sau ăn",
      "remind_at": "2026-11-01T00:00:00+00:00",
      "repeat": "daily",
      "done": false,
      "created_at": "2026-10-31T03:00:00+00:00",
      "updated_at": "2026-10-31T03:00:00+00:00",
      "next_at": "2026-11-29T00:00:00.000Z"
    }
  ],
  "message": "OK"
}
```

Lỗi: lỗi auth · 400 `VALIDATION_ERROR`.

### POST /api/reminders

Cần auth. Body: `title` (bắt buộc), `remind_at` (bắt buộc), `note` (tùy chọn, mặc định `null`), `repeat` (tùy chọn, mặc định `none`).

201:

```json
{
  "success": true,
  "data": {
    "id": "3b1d9a40-2222-4d55-8e66-abcdefabcdef",
    "user_id": "7f0c1f2e-1111-4c22-9a33-123456789abc",
    "title": "Đi nha sĩ",
    "note": null,
    "remind_at": "2026-12-01T08:00:00+00:00",
    "repeat": "none",
    "done": false,
    "created_at": "2026-11-28T03:00:00+00:00",
    "updated_at": "2026-11-28T03:00:00+00:00",
    "next_at": "2026-12-01T08:00:00.000Z"
  },
  "message": "Đã tạo lịch nhắc"
}
```

Lỗi: lỗi auth · 400 `VALIDATION_ERROR` · 400 `REMINDER_IN_PAST` (`repeat = none` và `remind_at` không sau hiện tại) · 400 `INVALID_REFERENCE`.

### PATCH /api/reminders/:id/done

Cần auth. Không body. Chỉ cho lịch `repeat = none`; gọi lại trên lịch đã xong vẫn 200.

200: `{ "success": true, "data": <lịch, done = true>, "message": "Đã đánh dấu xong" }`

Lỗi: lỗi auth · 400 `VALIDATION_ERROR` · 400 `REMINDER_REPEATING_CANNOT_DONE` · 404 `REMINDER_NOT_FOUND`.

### PATCH /api/reminders/:id

Cần auth. Body: `title`, `note`, `remind_at`, `repeat` đều tùy chọn nhưng phải có **ít nhất một** (không thì `VALIDATION_ERROR`, `field: ""`). `note: null` để xóa ghi chú. Không sửa được `done` trực tiếp.

- Chỉ kiểm quá khứ khi body có `remind_at` hoặc `repeat`; sửa `title` / `note` của lịch đã lỡ vẫn được.
- `done` được đặt lại `false` khi lịch sau khi sửa là lịch lặp, hoặc `remind_at` mới ở tương lai.

200: `{ "success": true, "data": <lịch sau khi sửa>, "message": "Đã cập nhật lịch nhắc" }`

Lỗi: lỗi auth · 400 `VALIDATION_ERROR` · 400 `REMINDER_IN_PAST` · 404 `REMINDER_NOT_FOUND`.

### DELETE /api/reminders/:id

Cần auth.

200:

```json
{ "success": true, "data": { "id": "3b1d9a40-2222-4d55-8e66-abcdefabcdef" }, "message": "Đã xóa lịch nhắc" }
```

Lỗi: lỗi auth · 400 `VALIDATION_ERROR` · 404 `REMINDER_NOT_FOUND`.

---

## Settings

### GET /api/settings

Cần auth. Chưa có cài đặt thì server tạo dòng mặc định rồi trả.

200:

```json
{ "success": true, "data": { "summary_time": "07:00", "summary_enabled": true, "timezone": "Asia/Ho_Chi_Minh" }, "message": "OK" }
```

Lỗi: lỗi auth · 400 `INVALID_REFERENCE` (tài khoản đã xóa mà access token còn hạn).

### PATCH /api/settings

Cần auth. Cần ít nhất một trường.

| Body | Kiểu | Giới hạn |
|---|---|---|
| `summary_time` | string | `HH:MM`, 00:00–23:59 |
| `summary_enabled` | boolean | không nhận chuỗi `"true"` |
| `timezone` | string | tên múi giờ mà `Intl` của Node nhận, tối đa 64 ký tự, không bắt đầu bằng `+` / `-` |

200:

```json
{ "success": true, "data": { "summary_time": "06:30", "summary_enabled": true, "timezone": "Asia/Ho_Chi_Minh" }, "message": "Đã cập nhật cài đặt" }
```

Lỗi: lỗi auth · 400 `VALIDATION_ERROR` · 400 `INVALID_REFERENCE`.

---

## AI

AI **chỉ đề xuất**, không ghi lịch, và không viết chữ trả lời: mọi câu người dùng đọc do server ghép. Người dùng xác nhận xong, client gọi `/api/reminders`.

Quota: **50 lượt / user / ngày**, chỉ tính cho `/ai/command`, ngày theo giờ Việt Nam ở server (reset 00:00), không theo `timezone` client gửi. Lượt bị trừ **trước** khi gọi Gemini, nên request trả 502 vẫn mất lượt. Request không qua validation không mất lượt.

Khi nhận `AI_UNAVAILABLE` hoặc `AI_QUOTA_EXCEEDED`, app chuyển sang form tay.

### POST /api/ai/command

Cần auth. Rate limit: chung + ai.

| Body | Kiểu | Giới hạn |
|---|---|---|
| `text` | string, bắt buộc | cắt khoảng trắng hai đầu, còn 1–500 ký tự |
| `timezone` | string, bắt buộc | tên múi giờ, tối đa 64 ký tự |

Giờ hiện tại do server lấy; client gửi `now` cũng bị bỏ qua. Server gửi cho model tối đa 100 lịch chưa xong có lần kêu kế tiếp (hoặc giờ gốc nếu đã lỡ) trong khoảng từ 7 ngày trước tới 31 ngày tới.

200: `data` là `{ action, payload }`, `message` là `"OK"`.

| `action` | `payload` |
|---|---|
| `create` | `title`, `remind_at`, `repeat`, `note` (có thể vắng hoặc `null`) |
| `update` | `id`, chỉ các trường đổi (`title`, `note`, `remind_at`, `repeat`; ít nhất một), và `current` |
| `delete` | `id`, `current` |
| `answer` | `text` do server ghép (câu mẫu hoặc danh sách lịch), cắt ở 1000 ký tự. Không hiểu hoặc ngoài phạm vi: `"Mình chưa nghe rõ lịch của bạn, bạn có thể nói lại với mình không?"` |

`current` = `{ id, title, remind_at, repeat, next_at }` (không có `note`). `payload.remind_at` là chuỗi ISO có offset do model sinh (đã qua kiểm dạng); server **không** kiểm quá khứ ở đây, app phải cảnh báo trước khi lưu.

```json
{ "success": true, "data": { "action": "create", "payload": { "title": "Đi nha sĩ", "remind_at": "2026-11-29T15:00:00+07:00", "repeat": "none" } }, "message": "OK" }
```

```json
{
  "success": true,
  "data": {
    "action": "update",
    "payload": {
      "id": "3b1d9a40-2222-4d55-8e66-abcdefabcdef",
      "remind_at": "2026-12-01T16:00:00+07:00",
      "current": {
        "id": "3b1d9a40-2222-4d55-8e66-abcdefabcdef",
        "title": "Đi nha sĩ",
        "remind_at": "2026-12-01T08:00:00+00:00",
        "repeat": "none",
        "next_at": "2026-12-01T08:00:00.000Z"
      }
    }
  },
  "message": "OK"
}
```

```json
{
  "success": true,
  "data": {
    "action": "delete",
    "payload": {
      "id": "3b1d9a40-2222-4d55-8e66-abcdefabcdef",
      "current": { "id": "3b1d9a40-2222-4d55-8e66-abcdefabcdef", "title": "Đi nha sĩ", "remind_at": "2026-12-01T08:00:00+00:00", "repeat": "none", "next_at": "2026-12-01T08:00:00.000Z" }
    }
  },
  "message": "OK"
}
```

```json
{ "success": true, "data": { "action": "answer", "payload": { "text": "Bạn muốn được nhắc lúc mấy giờ? Nói lại cả câu giúp nhé." } }, "message": "OK" }
```

Model đề xuất sửa / xóa với `id` không nằm trong danh sách đã gửi → `action: "answer"`, `text` là câu hỏi lại về tên lịch.

Lỗi: lỗi auth · 400 `VALIDATION_ERROR` · 429 `AI_QUOTA_EXCEEDED` · 429 `TOO_MANY_REQUESTS` · 502 `AI_UNAVAILABLE` · 400 `INVALID_REFERENCE` (tài khoản đã xóa mà token còn hạn). Hai loại 429 phân biệt bằng `error`.

### POST /api/ai/summary

Cần auth. Rate limit: chung + ai.

| Body | Kiểu | Giới hạn |
|---|---|---|
| `date` | string, tùy chọn | `YYYY-MM-DD`, ngày có thật; mặc định hôm nay theo `timezone` |
| `timezone` | string, bắt buộc | tên múi giờ, tối đa 64 ký tự |

Lấy mọi lần kêu của lịch chưa xong trong ngày đó (00:00–24:00 theo `timezone`).

200: `items` sắp theo giờ; `text` do server ghép (đọc tối đa 10 lịch đầu, cắt ở 1000 ký tự). Không gọi AI.

```json
{
  "success": true,
  "data": {
    "text": "Hôm nay bạn có 1 lịch: 15:00 Đi nha sĩ.",
    "items": [{ "id": "3b1d9a40-2222-4d55-8e66-abcdefabcdef", "title": "Đi nha sĩ", "time": "2026-11-28T08:00:00.000Z" }]
  },
  "message": "OK"
}
```

Ngày không có lịch:

```json
{ "success": true, "data": { "text": "Hôm nay bạn không có lịch nào.", "items": [] }, "message": "OK" }
```

Nếu `date` không phải hôm nay, `text` là `"Ngày này bạn không có lịch nào."`.

Lỗi: lỗi auth · 400 `VALIDATION_ERROR` · 429 `TOO_MANY_REQUESTS`. Khi lỗi mạng hoặc server, app đọc danh sách từ bản lưu trên máy.

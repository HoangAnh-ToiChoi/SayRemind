# SayRemind: Voice Alarm & AI — Thiết kế

Ngày: 2026-11-28 · Trạng thái: chờ duyệt

## 1. Mục tiêu

App Android giúp người hay quên ghi lịch hẹn thật nhanh bằng giọng nói và **chắc chắn bị nhắc đúng giờ**. Nói một câu ("chiều mai 3h đi nha sĩ") → AI tách nội dung, giờ, kiểu lặp → bấm Lưu → đến giờ điện thoại kêu như báo thức.

Phát hành trên CH Play với tên **SayRemind: Voice Alarm & AI**, package id `com.<tênNhàPhátTriển>.sayremind` (chốt trước khi tạo app trên Play Console, không đổi được sau).

**Tiêu chí thành công**

- Từ lúc bấm mic đến lúc lưu xong lịch: dưới 10 giây với câu nói rõ ràng.
- Báo thức kêu đúng giờ (lệch ≤ 1 phút) khi màn hình khóa, sau khởi động lại máy, và khi backend đang ngủ.
- AI tách đúng ngày giờ ở ≥ 18/20 câu trong bộ câu thử (mục 14).

## 2. Phạm vi

**Trong v1**

| Tính năng | Mô tả |
|---|---|
| Đăng nhập Google | Một nút, không có đăng ký bằng email |
| Tạo lịch bằng giọng | AI tách nội dung + giờ + lặp, hiện thẻ xác nhận, sửa tay được |
| Tạo/sửa/xóa bằng tay | Form thường, cũng là đường dự phòng khi AI lỗi |
| Lặp lịch | `none` / `daily` / `weekly` / `monthly` |
| Báo thức toàn màn hình | Chuông lặp + rung + đọc to nội dung, nút Hoãn 10 phút / Xong |
| Sửa/xóa bằng giọng | "Dời nha sĩ sang 4h", "xóa lịch nha sĩ" → thẻ xác nhận |
| Hỏi lịch bằng giọng | "Tuần này tui có gì?" → trả lời chữ + đọc to |
| Tóm tắt buổi sáng | Thông báo lúc 7h (chỉnh được), bấm vào thì AI tóm tắt + đọc to |
| Xóa tài khoản | Bắt buộc theo chính sách CH Play |

**Ngoài v1:** giao diện đa ngôn ngữ (v1 chỉ tiếng Việt), lặp kiểu tùy biến ("thứ 2 và thứ 4"), chia sẻ lịch, đồng bộ Google Calendar, iOS, tạo lịch khi không có mạng.

## 3. Kiến trúc

Mọi dữ liệu đi qua Node (hướng B). App không gọi Supabase trực tiếp.

```
┌──────────────── Flutter (Android) ─────────────────┐
│ speech_to_text (vi-VN) · flutter_tts               │
│ alarm (báo thức toàn màn hình)                     │
│ flutter_local_notifications (tóm tắt sáng)         │
│ sqflite (bản lưu tạm lịch) · flutter_secure_storage│
└──────────────────────┬─────────────────────────────┘
                       │ HTTPS, Authorization: Bearer <access token>
                       ▼
            Node.js (ESM) + Express 5 — Railway
            /auth  /reminders  /settings  /ai
                       │
            ┌──────────┴──────────┐
            ▼                     ▼
   Supabase Postgres         Gemini API
   (service role,            (function calling)
    RLS bật, không policy)
```

**Nguyên tắc cốt lõi:** báo thức do điện thoại tự đặt. Backend có ngủ hay sập thì lịch đã lưu vẫn kêu đúng giờ.

## 4. Đăng nhập và phiên

Theo cách SchoolarsGo: không dùng Supabase Auth, backend tự phát JWT.

1. App dùng `google_sign_in` lấy `idToken`.
2. `POST /auth/google { idToken }` → backend kiểm bằng `google-auth-library` (`verifyIdToken`, audience = client ID Android/Web của app).
3. Tìm hoặc tạo `users` theo `google_sub` → phát access token (15 phút) + refresh token (30 ngày, lưu hash trong `user_sessions`).
4. App cất cả hai trong `flutter_secure_storage`. Interceptor dio gặp 401 `ACCESS_TOKEN_EXPIRED` → gọi `POST /auth/refresh` một lần rồi gửi lại request; refresh hỏng → về màn đăng nhập.

Refresh token mobile để 30 ngày (SchoolarsGo web để 7) vì người dùng app nhắc hẹn không muốn đăng nhập lại mỗi tuần. Refresh token xoay vòng: mỗi lần refresh phát cái mới, hủy cái cũ.

## 5. Dữ liệu (Supabase Postgres)

Mọi bảng `ENABLE ROW LEVEL SECURITY`, không policy; backend dùng service role. Migration ở `backend/scripts/migrations/00N_tenMigration.sql`, chạy lại không lỗi.

**users**: `id uuid pk` · `google_sub text unique` · `email text` · `full_name text` · `avatar_url text` · `created_at`

**user_sessions**: `id uuid pk` · `user_id fk` · `refresh_token_hash text` · `expires_at timestamptz` · `created_at`

**reminders**

| Cột | Kiểu | Ghi chú |
|---|---|---|
| `id` | uuid pk | |
| `user_id` | uuid fk → users, `on delete cascade` | index |
| `title` | text, 1–120 ký tự | "Đi nha sĩ" |
| `note` | text null, ≤ 500 ký tự | |
| `remind_at` | timestamptz | lần kêu đầu tiên |
| `repeat` | text check in (`none`,`daily`,`weekly`,`monthly`) | |
| `done` | boolean default false | chỉ dùng cho `repeat = none` |
| `created_at`, `updated_at` | timestamptz | |

Index: `(user_id, remind_at)`.

**user_settings**: `user_id pk fk` · `summary_time time default '07:00'` · `summary_enabled boolean default true` · `timezone text default 'Asia/Ho_Chi_Minh'`

**ai_usage**: `user_id fk` · `day date` · `count int` · pk `(user_id, day)` — dùng cho giới hạn lượt AI.

## 6. API

Response theo SchoolarsGo: thành công `{ success, data, message, meta }`, lỗi `{ success: false, message, code, error, errors? }`. Đầu vào kiểm bằng zod qua `validate(schema, …)`. Mọi route trừ `/auth/google`, `/auth/refresh` có `auth`. Model luôn lọc theo `user_id`; không thấy → 404.

| Method | Đường dẫn | Việc |
|---|---|---|
| POST | `/auth/google` | đổi idToken → cặp token + user |
| POST | `/auth/refresh` | đổi refresh token → cặp mới |
| POST | `/auth/logout` | hủy phiên hiện tại |
| GET | `/auth/me` | thông tin user |
| DELETE | `/auth/me` | xóa tài khoản + toàn bộ dữ liệu |
| GET | `/reminders?from&to` | danh sách lịch (mặc định: chưa xong + lịch lặp) |
| POST | `/reminders` | tạo |
| PATCH | `/reminders/:id` | sửa |
| DELETE | `/reminders/:id` | xóa |
| PATCH | `/reminders/:id/done` | đánh dấu xong (lịch không lặp) |
| GET / PATCH | `/settings` | đọc / đổi giờ tóm tắt, múi giờ |
| POST | `/ai/command` | câu nói → hành động đề xuất |
| POST | `/ai/summary` | tóm tắt lịch hôm nay thành câu tự nhiên |

## 7. Luồng AI

**Nguyên tắc: AI chỉ đề xuất, người dùng bấm mới lưu.** Backend không tự ghi DB từ kết quả AI.

```
1. Bấm mic → speech_to_text (vi-VN) ra chữ
2. POST /ai/command { text, timezone }   (giờ hiện tại do server tự lấy)
3. aiService gửi Gemini: hướng dẫn hệ thống + giờ hiện tại theo múi giờ
   + lịch trong 31 ngày tới (id, title, remind_at, repeat) + câu nói
4. Gemini bắt buộc gọi đúng 1 trong 4 tool
5. Backend kiểm kết quả bằng zod → trả { action, payload }
6. App hiện thẻ xác nhận → người dùng bấm → app gọi /reminders
```

| Tool | Tham số | App hiện |
|---|---|---|
| `create_reminder` | `title, note?, remind_at, repeat` | Thẻ có thể sửa từng ô |
| `update_reminder` | `id, các trường đổi` | Thẻ "cũ → mới" |
| `delete_reminder` | `id` | Hộp hỏi lại kèm tên + giờ |
| `answer` | `text` | Câu trả lời + đọc to |

- `id` Gemini trả phải nằm trong danh sách đã gửi; không có → coi là `answer` "không tìm thấy lịch".
- `remind_at` trong quá khứ với `repeat = none` → thẻ hiện cảnh báo đỏ, chưa cho lưu tới khi sửa giờ.
- **Dự phòng:** Gemini lỗi, quá 10 giây, trả sai dạng, hoặc hết lượt → app mở form tay, điền sẵn câu nói vào ô nội dung.
- **Giới hạn:** 50 lượt `/ai/*` mỗi user mỗi ngày, ngày tính theo giờ Việt Nam ở server, không theo `timezone` client (bảng `ai_usage`) + `rateLimiter` theo IP. Hết lượt → 429 `AI_QUOTA_EXCEEDED`.
- **Prompt injection:** câu nói và tên lịch là dữ liệu người dùng, đặt trong khối riêng của prompt; kết quả luôn qua zod và chỉ thành đề xuất cần bấm xác nhận, nên tệ nhất là một thẻ sai.
- Model và khóa đọc qua `configs/gemini.config.js` (`getGeminiModel()`, `getGeminiApiKey()`), mặc định bản Flash.

**Tóm tắt (`/ai/summary`):** backend lấy lịch trong ngày (đã tính lịch lặp) → Gemini viết 2–4 câu → app đọc to. Lỗi → app đọc danh sách thô.

## 8. Báo thức và lặp lịch

**Báo thức** dùng package `alarm`: bật màn hình khi khóa, chuông lặp, rung. Màn báo thức: tiêu đề chữ to; chuông 3 giây → `flutter_tts` đọc "Tới giờ: <title>" → chuông tiếp. Hai nút:

- **Hoãn 10 phút:** đặt báo thức một lần sau 10 phút, chỉ trên máy.
- **Xong:** lịch không lặp → `PATCH /reminders/:id/done` (mất mạng → xếp vào hàng chờ, có mạng gửi lại); lịch lặp → tính lần kế tiếp và đặt.

**Chỉ đặt lần kêu kế tiếp** của mỗi lịch, không đặt trước nhiều lần.

**Luật tính lần kế tiếp** (`nextOccurrence(remindAt, repeat, after, timezone)`), tính theo múi giờ của user:

- `daily`: cùng giờ, ngày sau.
- `weekly`: cùng thứ, cùng giờ, tuần sau.
- `monthly`: cùng ngày trong tháng; tháng thiếu ngày đó → ngày cuối tháng (31/1 → 28 hoặc 29/2 → 31/3, luôn neo về ngày gốc của `remind_at`).
- Trả lần đầu tiên **sau** `after`, kể cả khi máy tắt nhiều chu kỳ.

Hàm này có hai bản: Dart (đặt báo thức) và JS (tóm tắt, AI hỏi lịch). Hai bản chạy chung một file ca test JSON `shared/recurrenceCases.json`.

**Đồng bộ báo thức:** mỗi lần tải danh sách mới từ backend, app hủy hết báo thức của app rồi đặt lại theo danh sách. Mỗi lịch trong bảng `sqflite` có `alarm_id` số nguyên tự tăng (package `alarm` chỉ nhận số).

**Lỡ hẹn:** khởi động máy hoặc mở app mà có lịch đã qua giờ chưa kêu → thông báo thường "Bạn đã lỡ: <title> lúc <giờ>", không bật chuông.

**Tóm tắt sáng:** `flutter_local_notifications` đặt một thông báo hằng ngày ở `summary_time`, nội dung là danh sách việc hôm nay lấy từ bản lưu trên máy. Mỗi lần danh sách thay đổi thì đặt lại. Bấm vào → mở màn tóm tắt, gọi `/ai/summary`.

## 9. Bản lưu trên máy và mất mạng

- Mở app: hiện ngay từ `sqflite`, đồng thời gọi `GET /reminders`; có kết quả thì thay bản lưu + đồng bộ báo thức.
- Thêm/sửa/xóa **cần mạng**. Mất mạng → báo lỗi có nút thử lại, câu nói/form vẫn giữ nguyên.
- Chạy được khi mất mạng: xem danh sách, báo thức, Hoãn, Xong (hàng chờ).
- Backend đang thức dậy (Railway) → hiện vòng tải nhỏ trên đầu danh sách, không chặn màn hình.

## 10. Quyền Android

Lần đầu mở có màn hướng dẫn bật từng quyền, mỗi quyền một câu giải thích.

| Quyền | Để làm gì |
|---|---|
| `RECORD_AUDIO` | Nhận giọng nói |
| `POST_NOTIFICATIONS` (13+) | Tóm tắt sáng, lỡ hẹn |
| `USE_EXACT_ALARM` | Kêu đúng phút (được phép cho app báo thức/lịch) |
| `USE_FULL_SCREEN_INTENT` (14+) | Bật màn hình khi khóa |
| `RECEIVE_BOOT_COMPLETED` | Đặt lại báo thức sau khởi động |
| Bỏ tối ưu pin | Tránh máy Xiaomi/Oppo/Samsung giết app; có link mở đúng trang cài đặt |

Màn Cài đặt có mục "Kiểm tra báo thức": hiện quyền nào còn thiếu và nút "Thử kêu sau 10 giây".

## 11. Cấu trúc và quy ước

```
SayRemind/
├─ CLAUDE.md                  quy ước (chép từ SchoolarsGo, mục 4 BE giữ nguyên, mục 5 viết lại cho Flutter)
├─ .claude/                   hook, skill, agent (mục 12)
├─ backend/                   Node ESM + Express 5, y khung SchoolarsGo
│  ├─ src/ routes/ controllers/ services/ models/ middlewares/ configs/ constants/ validations/ utils/
│  ├─ scripts/migrations/
│  └─ tests/contracts/
├─ mobile/                    Flutter
│  └─ lib/
│     ├─ main.dart  app.dart  router.dart (go_router + Routes)
│     ├─ theme/               màu, chữ, kích thước: khai báo duy nhất ở đây
│     ├─ services/            gọi API bằng dio (api_client.dart + <nhóm>_service.dart)
│     ├─ core/                recurrence, local_db, alarm_scheduler, tts, speech
│     └─ screens/<man_hinh>/  <man_hinh>_screen.dart + widgets/ providers/ helpers/ constants/
├─ shared/recurrenceCases.json
└─ docs/                      spec, privacy policy (GitHub Pages)
```

**Backend:** áp nguyên quy ước SchoolarsGo — ba lớp route → controller → service → model; `export default new XService()`; import `~/`; `process.env` chỉ trong `configs/`; lỗi bằng `new AppError(nhom.MA)` trong `constants/errors.js`; controller không `try/catch`; response qua `res.success/created/error`; không `SELECT *`, không N+1; mỗi dòng ≤ 3 thao tác; `async function`, không async arrow; giới hạn số dòng controller 100 / service 200 / model 250; mỗi service mới có contract test.

**Flutter** (đổi từ luật React của SchoolarsGo):

| Luật | Cách áp |
|---|---|
| Tên file | `snake_case` (lint Dart bắt buộc); class `PascalCase`, biến `camelCase`, hằng `lowerCamelCase` theo Dart |
| Màn hình | `screens/<man_hinh>/` chỉ ghép widget; dữ liệu qua provider |
| Dữ liệu server | Riverpod `FutureProvider`/`AsyncNotifier` gọi `services/`; widget không gọi dio |
| Điều hướng | go_router, đường dẫn lấy từ `Routes`, không gõ tay chuỗi `'/…'` |
| Màu | chỉ từ `theme/`; widget không `Color(0x…)`, không `Colors.xxx` |
| Logic | tính toán → hàm thuần ở `helpers/` có `_test.dart`; widget chỉ hiển thị |
| Trạng thái | màn có dữ liệu đủ 4 trạng thái: skeleton, rỗng, lỗi có nút thử lại, có dữ liệu |
| Giới hạn | widget 200 dòng, provider 150, service 200 |
| Cấm | `print(`, `catch` rỗng trong widget, code bị comment |

Quy trình git như SchoolarsGo: nhánh `feat/ fix/ refactor/ docs/` từ `dev`, merge `--no-ff` vào `dev`, `main` qua PR.

## 12. Harness `.claude/` (chép từ SchoolarsGo rồi chỉnh)

| Thành phần | Thay đổi |
|---|---|
| `guardBash` + `gitPolicy` | Giữ nguyên |
| `guardFiles` + `filePolicy` | Thêm `analysis_options.yaml` vào nhóm hỏi trước; `key.properties`, `*.jks`, `google-services.json` vào nhóm cấm |
| `checkConventions` + `conventions` | Giữ luật `backend/`; bỏ luật `frontend/`; thêm luật `mobile/lib/**/*.dart`: `print(`, `Color(0x`, `Colors.`, `package:dio` ngoài `services/`, chuỗi route `'/…'` trong `context.go/push`, giới hạn số dòng |
| `stopGate` | Quét `backend/src` + `mobile/lib`; helper Dart mới phải có `test/…_test.dart` tương ứng |
| `sessionContext` | Kiểm `backend/node_modules`, `mobile/.dart_tool` |
| `settings.json` | Thêm allow `flutter analyze`, `flutter test`, `dart format` |
| Skill | `verify` (thêm `flutter analyze` + `flutter test`), `new-endpoint`, `new-migration`, `review-diff`, `ship-dev` giữ; `new-page` → `new-screen` |
| Agent | `be-reviewer`, `be-test-writer`, `security-reviewer` giữ; `fe-reviewer` → `flutter-reviewer` |
| Test hook | `.claude/hooks/tests/conventions.test.mjs` thêm ca cho luật Dart |

## 13. Bảo mật

- Khóa Gemini, `JWT_SECRET`, service role Supabase chỉ ở biến môi trường Railway. App chỉ chứa URL backend và Google client ID.
- Mọi truy vấn lịch lọc `user_id`; truy cập lịch người khác → 404.
- Refresh token lưu hash, xoay vòng; `DELETE /auth/me` xóa user, phiên, lịch, cài đặt, lượt AI (cascade).
- Không log nội dung câu nói hay tên lịch ở backend.
- Kiểm `idToken` đúng audience, chưa hết hạn, `email_verified`.

## 14. Kiểm thử

- **Backend:** contract test mỗi service (đúng, đầu vào sai, không tìm thấy) bằng `mockService`; giả lập Gemini.
- **Bộ câu AI:** `npm run test:aiPrompts` gọi Gemini thật với 20 câu tiếng Việt (giờ tương đối, "thứ 6 tuần sau", "mỗi sáng 6h", sửa/xóa, hỏi lịch), so với kết quả mong đợi. Chạy tay khi đổi prompt, không chạy trong CI.
- **Recurrence:** Dart và JS cùng chạy `shared/recurrenceCases.json` (cuối tháng, năm nhuận, máy tắt nhiều chu kỳ).
- **Flutter:** `flutter test` cho helper, provider (service giả), widget thẻ xác nhận.
- **Máy thật (bắt buộc trước mỗi bản phát hành):** báo thức khi khóa màn hình, sau khởi động lại, ở chế độ tiết kiệm pin, trên ít nhất một máy Xiaomi hoặc Oppo.

## 15. Phát hành CH Play

- Tài khoản Google Play Console (25 USD một lần). Tài khoản cá nhân mới: test kín với ≥ 12 người trong 14 ngày trước khi phát hành công khai.
- Khai báo quyền: `USE_EXACT_ALARM` và `USE_FULL_SCREEN_INTENT` với lý do "app báo thức/nhắc hẹn"; `RECORD_AUDIO` chỉ dùng khi người dùng bấm mic.
- Trang chính sách quyền riêng tư công khai (GitHub Pages): thu thập email, tên, ảnh Google; nội dung lịch; chữ chuyển từ giọng nói gửi Gemini để xử lý; không bán dữ liệu; cách xóa tài khoản.
- Form An toàn dữ liệu khớp với trang chính sách.
- Có nút xóa tài khoản trong app + trang web hướng dẫn xóa.
- Ký app bằng Play App Signing; `key.properties` không commit.

## 16. Giai đoạn

Mỗi giai đoạn kết thúc bằng một bản chạy được trên máy thật.

1. **Nền:** repo, `CLAUDE.md`, `.claude/`, migration, `/auth/*`, `/reminders`, `/settings`, deploy Railway.
2. **App cơ bản:** đăng nhập Google, danh sách, form tay, bản lưu `sqflite`, refresh token.
3. **Báo thức:** package `alarm`, màn báo thức, Hoãn/Xong, lặp lịch, quyền, khởi động lại, lỡ hẹn. *Hết giai đoạn này đã là app nhắc hẹn dùng được.*
4. **Giọng nói + AI:** mic, `/ai/command`, 4 tool, thẻ xác nhận, dự phòng, giới hạn lượt.
5. **Phần thêm:** hỏi lịch + đọc to, tóm tắt sáng, màn "Kiểm tra báo thức".
6. **Phát hành:** chính sách quyền riêng tư, xóa tài khoản, khai báo quyền, test kín 14 ngày, phát hành.

# SayRemind — Quy ước dự án

App Android nhắc hẹn bằng giọng nói + AI. File này là **nguồn quy ước duy nhất** cho người và AI. Thiết kế đầy đủ: `docs/superpowers/specs/2026-11-28-sayremind-design.md`. Kế hoạch task: `docs/superpowers/plans/2026-11-28-sayremind.md`.

| | |
|---|---|
| **Mobile** | Flutter (Android), Riverpod, go_router, dio, sqflite, alarm, speech_to_text, flutter_tts |
| **Backend** | Node.js (ESM) + Express 5, Supabase PostgreSQL, Gemini — deploy Railway |
| **Quy ước gốc** | Lấy từ ScholarsGo (`docs/reference/schoolarsgo/CLAUDE.schoolarsgo.md`), mục 5 viết lại cho Flutter |

Tài liệu lệch code thì **code là đúng**.

---

## 0. Phạm vi — đọc trước mỗi task

### 0.1 LÀM (v1)

- Đăng nhập Google → backend tự phát JWT (access 30 phút, refresh 7 ngày xoay vòng).
- Lịch nhắc: tạo / sửa / xóa / đánh dấu xong; lặp `none | daily | weekly | monthly`.
- Báo thức toàn màn hình trên máy (package `alarm`): chuông + rung + đọc to tên lịch, đọc lại 10 giây một lần trong 5 phút (người dùng yêu cầu 2026-11-29), Hoãn 10 phút / Xong.
- Giọng nói → chữ (speech_to_text vi-VN) → `/ai/command` → Gemini chọn 1 trong 4 tool → **thẻ xác nhận**, người dùng bấm mới lưu.
- Nói một câu nhắc một việc vào nhiều thứ, cùng giờ hay mỗi thứ một giờ ("5:30 sáng thứ 3, 5, 7"; "đi học thứ 4 7 giờ, thứ 7 11 giờ") → tách thành nhiều lịch hằng tuần, một thẻ xác nhận lưu cả bộ (người dùng yêu cầu 2026-11-29). Thiết kế: `docs/superpowers/specs/2026-11-29-nhieu-thu-design.md`.
- Cài đặt riêng của máy: chọn chuông báo thức (mặc định là chuông báo thức của điện thoại) và kiểu báo "Chuông và rung" / "Chỉ chuông" / "Chỉ rung" (người dùng yêu cầu 2026-11-28); chọn giọng đọc trong số giọng tiếng Việt máy có sẵn (người dùng yêu cầu 2026-11-29); chọn màu giao diện "Xanh" (mặc định) hoặc "Đỏ", chỉ đổi màu, không đổi kiểu thiết kế, icon ngoài màn hình chính giữ nguyên (người dùng yêu cầu 2026-11-29).
- Hỏi lịch bằng giọng, tóm tắt buổi sáng (thông báo cục bộ, chạm vào mở danh sách), đọc to bằng flutter_tts.
- Bản lưu tạm `sqflite`, hàng chờ cho nút Xong khi mất mạng.
- Màn hướng dẫn quyền, màn "Kiểm tra báo thức", xóa tài khoản.
- Giới hạn 50 lượt AI / user / ngày.
- Giao diện tiếng Việt.

### 0.2 KHÔNG LÀM (v1) — gặp thì dừng, ghi vào `docs/backlog.md`

- iOS, web, desktop. Giao diện đa ngôn ngữ.
  - Ghi chú: web chỉ dùng cho bản xem thử trong `mobile/preview/` để test giao diện (người dùng yêu cầu 2026-11-28); không phát hành web, không đưa code web vào `lib/`. Plugin native phải nằm sau interface trong `lib/core/` hoặc `lib/services/`, cấp qua Riverpod, để preview và test thay bằng fake.
- Kiểu lặp mới trong database ("cách tuần", ngày kết thúc lặp…), nhắc trước N phút, nhiều báo thức cho một lịch. ("Nhiều thứ trong tuần" đã chuyển sang 0.1, làm bằng nhiều lịch `weekly`.)
- Quét ảnh thời khóa biểu (hoãn, xem `docs/backlog.md`).
- Tạo / sửa lịch khi mất mạng (chỉ Xong và Hoãn chạy offline).
- Đồng bộ Google Calendar, chia sẻ lịch, nhóm, bạn bè.
- Push notification từ server (FCM), cron backend gửi nhắc.
- Đăng nhập email / mật khẩu, quyền admin, trang quản trị.
- AI tự ghi DB không qua xác nhận. Chat AI tự do ngoài 4 tool.
- Supabase Auth, gọi Supabase trực tiếp từ app.
- Thêm thư viện state khác (Bloc, Provider, GetX), thêm ORM backend.
- Tự tạo tài khoản / khóa API / dịch vụ trả phí (Google Cloud, Railway, Play Console): để người dùng làm, ghi vào `docs/setupGuide.md`.

### 0.3 Lạc hướng thì quay về

Trước khi viết code, đối chiếu việc sắp làm với mục 0.1 và **task hiện tại** trong kế hoạch. Nếu đang làm thứ thuộc 0.2, thứ không có trong task, hoặc sửa file task không nhắc:

1. Dừng ngay. Hoàn tác phần lệch (`git restore` / `git stash` cho phần chưa commit).
2. Ghi ý tưởng vào `docs/backlog.md` (một dòng, lý do).
3. Quay lại đúng bước đang dở của task.

Thiếu thứ gì mà task cần nhưng chưa nghĩ tới → làm **tối thiểu** để task qua, ghi rõ trong commit và báo cáo.

### 0.4 Lỗi: thử tối đa 3 lần

- Một lỗi (test đỏ, build hỏng, lệnh thất bại) được **3 lần thử sửa**, mỗi lần phải theo một giả thuyết khác, ghi ngắn giả thuyết trước khi thử.
- Hết 3 lần mà chưa qua: dừng task đó, `git stash` phần dở, ghi vào `docs/blockers.md` (lỗi, 3 giả thuyết đã thử, log cuối), chuyển sang task kế tiếp **không phụ thuộc** nó.
- Không được "chữa cháy" để qua: không xóa test, không `skip`, không nới luật lint, không `--no-verify`.

---

## 1. Quy trình làm việc

1. **Làm rõ yêu cầu.** Mơ hồ → hỏi trước. Rõ → làm luôn.
2. **Nhánh từ `dev`:** `feat/…`, `fix/…`, `refactor/…`, `docs/…`, `chore/…`.
3. **Từng task:** viết test → code → tự review → checklist 1.2 → test → commit `feat|fix|refactor|style|docs|chore: mô tả ngắn`.
4. **Vào `dev`:** push nhánh → `git checkout dev` → `git merge --no-ff <nhánh>` → push `dev`. Lint + test phải qua.

**Cấm:** commit / merge thẳng trên `dev` · force-push `dev` · commit thẳng `main` (vào `main` qua PR) · commit `.env`, `key.properties`, `*.jks`, `google-services.json`, khóa API.

| Người dùng nói | Được làm | **Không** được làm |
|---|---|---|
| "review / đánh giá / kiểm tra / quét" | Đọc, chạy lệnh đọc, báo kết quả | Sửa code khi chưa hỏi |
| "tạo file / viết tài liệu" | Chỉ file đó | Sửa code "tiện tay" |
| "sửa / làm / áp dụng" | Đúng phạm vi được nêu | Mở rộng sang việc khác |

### 1.2 Checklist trước khi báo xong một task

```
□ Việc đã làm nằm trong mục 0.1 và đúng task? Không đụng file ngoài task?
□ Đạt hết "Hoàn thành khi" của task trong kế hoạch
□ File vượt ngưỡng số dòng (1.3)? → tách
□ BE route mới: có auth? model lọc user_id? không SELECT * · không N+1 · service mới có test
□ Mobile: helper mới có _test.dart · màn có dữ liệu đủ 4 trạng thái · không màu / route gõ tay
□ Không còn console.log / print, import thừa, code bị comment
□ backend: npm run lint && npm run test:contract · mobile: flutter analyze && flutter test
```

### 1.3 Giới hạn số dòng

| Backend | Tối đa | Mobile | Tối đa |
|---|---|---|---|
| controller | 100 | widget / screen | 200 |
| service | 200 | provider | 150 |
| model | 250 | service | 200 |

---

## 2. Quy ước code chung

- **Đơn giản trước.** Không thêm lớp trừu tượng khi chưa có ≥ 3 chỗ dùng.
- **Comment tiếng Việt**, chỉ giải thích *vì sao*. Không code chết. Không bắt lỗi cho trường hợp không thể xảy ra.
- **Tên:** backend `camelCase` cho file/thư mục/endpoint; Dart theo lint Dart (`snake_case.dart`, class `PascalCase`, biến và hằng `lowerCamelCase`).
- Thời gian lưu `timestamptz` (UTC); "hôm nay", lặp lịch tính theo `timezone` của user (mặc định `Asia/Ho_Chi_Minh`).

---

## 3. Lệnh

```bash
# backend/
npm run dev | lint | test:contract      # nodemon · eslint 0 lỗi · test service với model giả
npm run test:aiPrompts                  # chạy tay: 20 câu thật qua Gemini (cần GEMINI_API_KEY)

# mobile/
flutter analyze                         # 0 issue
flutter test                            # helper, provider, widget
flutter build apk --debug               # cần Android SDK

# gốc
node --test .claude/hooks/tests/*.test.mjs
```

---

## 4. Backend

Giữ nguyên quy ước ScholarsGo. Tóm tắt (chi tiết + ví dụ: `docs/reference/schoolarsgo/CLAUDE.schoolarsgo.md` mục 4):

```
routes/       URL + middleware: auth, validate(schema), rateLimiter
controllers/  đọc req → gọi service → res.success/created. Không nghiệp vụ, không DB, không try/catch
services/     nghiệp vụ. Không gọi DB client trực tiếp
models/       chỉ truy vấn Supabase. Luôn lọc user_id. Không nghiệp vụ
configs/      mọi process.env đọc ở đây (getGeminiApiKey(), getJwtSecret()…)
constants/    errors.js (AppError + mã lỗi) · <tínhNăng>.js (số ma thuật, danh sách hợp lệ, prompt)
validations/  zod theo nghiệp vụ
utils/        hàm thuần dùng ≥ 2 file (recurrence.js)
```

- Cuối file class: `export default new XService();`. Constructor không nhận phụ thuộc. Hàm phụ riêng file → method private `#ten`.
- ESM, import nội bộ `~/`, có đuôi `.js`. Lệnh chạy `src/` đều có `--import ./register.js`.
- **Mỗi dòng tối đa 3 thao tác.** Mỗi hàm một việc. `async function` / `async method() {}`, không async arrow.
- Lỗi: `throw new AppError(nhom.MA)`, định nghĩa trong `constants/errors.js`. Không gõ chữ / mã / status tại chỗ ném.
- Response: thành công `{ success, data, message, meta }`; lỗi `{ success: false, message, code, error, errors? }`.
- Dữ liệu người dùng: không thấy → **404** (không 403).
- Bảng mới: `ENABLE ROW LEVEL SECURITY`, không policy; backend dùng service role. Không `SELECT *`.
- Auth mobile: token gửi bằng header `Authorization: Bearer`, không cookie.
- Test: mỗi hàm service mới có contract test (đúng, đầu vào sai, không tìm thấy), giả lập model bằng `tests/contracts/helpers/mockService.js`. Gemini luôn giả lập trong test.

---

## 5. Mobile (Flutter)

### 5.1 Cấu trúc

```
mobile/lib/
  main.dart  app.dart          ProviderScope + MaterialApp.router
  router.dart                  go_router; đường dẫn chỉ lấy từ Routes (constants/routes.dart)
  theme/                       app_palette.dart, app_colors.dart, app_text.dart, app_sizes.dart, app_theme.dart — nơi DUY NHẤT có mã màu
  constants/                   routes.dart, hằng số dùng ≥ 2 màn
  services/                    api_client.dart (dio + interceptor token) + <nhóm>_service.dart
  core/                        recurrence/, local_db/, alarm/, speech/, tts/, auth_storage/
  screens/<man_hinh>/
    <man_hinh>_screen.dart     chỉ ghép widget
    widgets/ providers/ helpers/ constants/
mobile/test/                   gương thư mục lib/
```

### 5.2 Luật

| Luật | Cách áp |
|---|---|
| Màn hình | `*_screen.dart` chỉ ghép widget, không gọi service |
| Dữ liệu server | Riverpod (`FutureProvider` / `AsyncNotifier`) gọi `services/`; widget không import dio |
| Điều hướng | `context.go(Routes.x)`, không gõ chuỗi `'/…'` |
| Màu, cỡ | chỉ từ `theme/`; widget không `Color(0x…)`, không `Colors.xxx` |
| Logic | tính toán → hàm thuần ở `helpers/` (có `_test.dart`); widget chỉ hiển thị |
| Trạng thái | màn có dữ liệu đủ 4: skeleton, rỗng, lỗi có nút thử lại, có dữ liệu |
| Cấm | `print(`, `catch` rỗng, code bị comment, `!` ép null khi chưa kiểm |
| Mặc định ở lại màn | chỉ chuyển ra `core/` / `constants/` khi ≥ 2 màn dùng |

### 5.3 Thiết kế

Hệ màu, chữ, kích thước: `docs/design/designSystem.md` (sinh ở task thiết kế). Widget chỉ dùng token trong `theme/`.

- Người dùng đổi được màu lúc app chạy: `AppColors.x` không phải hằng số, không đặt trong biểu thức `const`. Thêm token thì khai ở cả hai bảng trong `app_palette.dart`.

- Font Be Vietnam Pro. Vùng chạm tối thiểu 48dp. Nút mic là hành động chính duy nhất của màn danh sách.
- Mỗi màn 1 nút chính. Chuyển động 150–250ms, tôn trọng "giảm chuyển động" của hệ thống.
- Không emoji trang trí, không gradient.

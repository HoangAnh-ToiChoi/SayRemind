# SayRemind — Kế hoạch triển khai

> **Cho agent thực thi:** dùng superpowers:subagent-driven-development. Mỗi task một agent, xong task có review rồi mới sang task sau. Đọc `CLAUDE.md` mục 0 (phạm vi, quay về, 3 lần thử) trước khi bắt đầu.

**Mục tiêu:** App Android nhắc hẹn bằng giọng nói + AI, backend Node/Express + Supabase, theo spec `docs/superpowers/specs/2026-11-28-sayremind-design.md`.

**Kiến trúc:** Mọi dữ liệu đi qua backend (hướng B). Backend tự phát JWT sau khi kiểm idToken Google. Báo thức đặt trên máy. AI chỉ đề xuất, người dùng xác nhận.

**Công nghệ:** Node 24 ESM, Express 5, @supabase/supabase-js, zod, jsonwebtoken, google-auth-library, SDK Gemini chính thức (`@google/genai`) · Flutter 3.47, Riverpod, go_router, dio, sqflite, flutter_secure_storage, google_sign_in, alarm, flutter_local_notifications, speech_to_text, flutter_tts, permission_handler.

---

## Cách chạy mỗi task

1. Từ `dev`: `git checkout dev && git checkout -b <nhánh của task>`.
2. Agent thực thi làm theo TDD: test đỏ → code → test xanh → commit (có thể nhiều commit).
3. Agent review đối chiếu (a) "Hoàn thành khi", (b) `CLAUDE.md` mục 0 và checklist 1.2, (c) spec. Có lỗi → agent thực thi sửa → review lại.
4. Qua review → `git checkout dev && git merge --no-ff <nhánh>` → `git push origin dev <nhánh>`.
5. Lỗi kỹ thuật: tối đa 3 lần thử (CLAUDE.md 0.4) → ghi `docs/blockers.md`, sang task không phụ thuộc.

**Tài liệu tham chiếu mẫu ScholarsGo:** `docs/reference/schoolarsgo/` (auth, session, token, saved route→controller→service→model, contract test).

---

## Giai đoạn 0 — Nền

### Task 0: Harness `.claude/` + tài liệu dự án
**Nhánh:** `chore/harness`
**Files:** `.claude/hooks/lib/conventions.mjs`, `filePolicy.mjs`, `stopGate.mjs`, `sessionContext.mjs`, `.claude/hooks/tests/conventions.test.mjs`, `.claude/settings.json`, `.claude/agents/*`, `.claude/skills/*`, `docs/backlog.md`, `docs/blockers.md`, `docs/setupGuide.md`, `.gitignore`.

- `conventions.mjs`: giữ luật `backend/` (đường dẫn giữ nguyên); **bỏ** luật `frontend/`; thêm luật cho `mobile/lib/**/*.dart`:
  - `print(` → "Không để print."
  - `Color(0x` hoặc `Colors.` ngoài `mobile/lib/theme/` → "Màu chỉ khai báo trong theme/."
  - `package:dio` ngoài `mobile/lib/services/` → "Gọi API qua services/."
  - `context.(go|push)\(\s*'/` → "Đường dẫn lấy từ Routes."
  - giới hạn dòng: `screens/**` và `widgets/**` 200, `providers/**` 150, `services/**` 200.
  - comment Dart `//` bỏ qua như JS.
- `filePolicy.mjs`: thêm `deny` cho `key.properties`, `*.jks`, `*.keystore`, `google-services.json`; `ask` cho `mobile/analysis_options.yaml`; migration path giữ `backend/scripts/migrations/`.
- `stopGate.mjs`: quét `backend/src` + `mobile/lib`; helper Dart mới `mobile/lib/**/helpers/<x>.dart` phải có `mobile/test/**/helpers/<x>_test.dart`.
- `sessionContext.mjs`: kiểm `backend/node_modules`, `mobile/.dart_tool`; danh sách lệnh harness mới.
- `settings.json`: thêm allow `Bash(flutter analyze:*)`, `Bash(flutter test:*)`, `Bash(dart format:*)`, `Bash(flutter pub get:*)`.
- Agent/skill: đổi chữ ScholarsGo → SayRemind; `fe-reviewer.md` → `flutter-reviewer.md` (luật mục 5 CLAUDE.md); `new-page` → `new-screen` (khung `screens/<man_hinh>/`); bỏ phần ingestion, admin, cookie trong agent/skill; `verify` chạy `npm run lint`, `npm run test:contract`, `flutter analyze`, `flutter test`, `node --test .claude/hooks/tests/*.test.mjs`.
- `docs/backlog.md`, `docs/blockers.md`: tiêu đề + 1 dòng hướng dẫn. `docs/setupGuide.md`: khung mục (Supabase, Google OAuth, Gemini, Railway, Android SDK, package id, Play Console).

**Hoàn thành khi:**
- [ ] `node --test .claude/hooks/tests/*.test.mjs` xanh, có ≥ 1 ca đúng + 1 ca sai cho mỗi luật Dart mới.
- [ ] `grep -ri "scholarsgo\|frontend/src" .claude/` chỉ còn chỗ nhắc tới tài liệu tham chiếu (hoặc không còn).
- [ ] Không còn skill/agent nói về React/Vite/Tailwind.

### Task 1: Khung backend chạy được
**Nhánh:** `feat/backendBase` · **Phụ thuộc:** 0
**Files:** `backend/package.json`, `src/app.js`, `src/server.js`, `src/routes/index.js`, `src/routes/health.routes.js`, `src/controllers/health.controller.js`, `src/configs/*.js`, `src/constants/errors.js`, `src/middlewares/*`, `tests/setupEnv.js`, `tests/contracts/errorResponse.contract.test.js`, `.env.example`.

- `package.json` theo ScholarsGo (scripts `dev`, `start`, `lint`, `test:contract`, `format`), chỉ deps cần: express 5, @supabase/supabase-js, zod, jsonwebtoken, google-auth-library, @google/genai, helmet, cors, express-rate-limit, dotenv, morgan; dev: eslint 8, prettier, nodemon.
- `app.js`: helmet, cors, json, morgan (không ở test), response controller, routes `/api`, 404 qua `res.error`, errorHandle. Bỏ cookie, Sentry, swagger, cron.
- `GET /api/health` → `res.success({ status: 'ok' })`.
- `constants/errors.js`: giữ `AppError`, nhóm `common`, `validation`, `authorization`; bỏ nhóm ScholarsGo không dùng. Mapper Postgres/JWT/zod giữ.
- `configs/`: `jwt.config.js` (`getJwtSecret`, `getAccessTtl`='15m', `getRefreshTtlDays`=30), `supabase.js` (`getSupabase()` service role), `gemini.config.js` (`getGeminiApiKey`, `getGeminiModel` mặc định bản Flash), `google.config.js` (`getGoogleClientIds()` mảng từ `GOOGLE_CLIENT_IDS` phân cách dấu phẩy), `cors.config.js`.
- `middlewares/auth.js`: đọc `Authorization: Bearer`, verify JWT → `req.user = { id, sid }`; hết hạn → `authorization.ACCESS_TOKEN_EXPIRED`.
- `.env.example` đủ biến, không giá trị thật.

**Hoàn thành khi:**
- [ ] `npm ci` (hoặc `npm install` lần đầu, commit `package-lock.json`), `npm run lint` 0 lỗi.
- [ ] `npm run test:contract` xanh: health 200 đúng dạng; route lạ 404 đúng dạng lỗi; lỗi zod 400 `VALIDATION_ERROR`; route có `auth` không token → 401.
- [ ] Không file nào đọc `process.env` ngoài `configs/` (trừ `server.js` đọc PORT qua config).

### Task 2: Migration DB
**Nhánh:** `feat/dbInit` · **Phụ thuộc:** 0
**Files:** `backend/scripts/migrations/001_init.sql`, `docs/database.md`.

- Bảng `users`, `user_sessions`, `reminders`, `user_settings`, `ai_usage` đúng spec mục 5. `create table if not exists`, `create index if not exists`, check constraint `repeat`, `title` 1–120, `note` ≤ 500, FK `on delete cascade`, `updated_at` trigger (`create or replace function` + `drop trigger if exists`).
- `alter table … enable row level security` mọi bảng, không policy.
- Hàm `increment_ai_usage(p_user uuid, p_day date, p_limit int) returns int`: upsert +1 nguyên tử, trả count mới; quá limit thì không tăng và trả `-1`.
- `docs/database.md`: bảng, cột, index, hàm.

**Hoàn thành khi:**
- [ ] Mọi câu lệnh chạy lại không lỗi (chỉ dùng `if not exists` / `or replace` / `drop … if exists`).
- [ ] Nếu máy có `psql` hoặc Docker: chạy thử 2 lần trên Postgres tạm. Không có → ghi "chưa chạy trên DB thật" vào `docs/setupGuide.md`.
- [ ] Reviewer xác nhận khớp spec mục 5 từng cột.

### Task 3: Recurrence (JS) + bộ ca dùng chung
**Nhánh:** `feat/recurrenceJs` · **Phụ thuộc:** 1
**Files:** `shared/recurrenceCases.json`, `backend/src/utils/recurrence.js`, `backend/tests/contracts/recurrence.contract.test.js`.

- `nextOccurrence({ remindAt, repeat, after, timezone }) → Date | null`: `none` → `remindAt` nếu sau `after`, ngược lại `null`. Lặp: lần đầu **sau** `after`, theo giờ địa phương `timezone`, monthly neo ngày gốc, tháng thiếu ngày → ngày cuối tháng.
- `occurrencesBetween({ remindAt, repeat, from, to, timezone }) → Date[]` (cho tóm tắt / hỏi lịch), tối đa 100 phần tử.
- Tính theo múi giờ không thêm thư viện lớn: dùng `Intl.DateTimeFormat` để đổi sang thành phần ngày giờ địa phương.
- `recurrenceCases.json` ≥ 15 ca: daily/weekly/monthly cơ bản, 31/1 monthly qua tháng 2 thường + nhuận rồi về 31/3, after trùng đúng lúc kêu, máy tắt 10 chu kỳ, none quá khứ, timezone khác VN.

**Hoàn thành khi:**
- [ ] Test đọc `shared/recurrenceCases.json`, mọi ca xanh; thêm ca riêng cho `occurrencesBetween`.
- [ ] Hàm thuần, không I/O.

## Giai đoạn 1 — API

### Task 4: Đăng nhập Google + phiên
**Nhánh:** `feat/auth` · **Phụ thuộc:** 1, 2
**Files:** `routes/auth.routes.js`, `controllers/auth.controller.js`, `services/auth.service.js`, `services/token.service.js`, `services/googleVerify.service.js`, `models/user.model.js`, `models/session.model.js`, `validations/auth.validation.js`, `utils/hash.js`, `constants/errors.js` (nhóm `auth`), tests.

- `POST /auth/google { idToken }` → verify (audience `getGoogleClientIds()`, `email_verified`) → upsert user theo `google_sub` → tạo session → `{ accessToken, refreshToken, user }`.
- `POST /auth/refresh { refreshToken }` → kiểm hash + hạn → xoay vòng (xóa cũ, tạo mới) → cặp mới. Sai/hết hạn → 401 `REFRESH_TOKEN_INVALID`.
- `POST /auth/logout` (auth) → xóa session `req.user.sid`.
- `GET /auth/me` (auth) → `{ id, email, full_name, avatar_url }`.
- `DELETE /auth/me` (auth) → xóa user (cascade).
- Refresh token = chuỗi ngẫu nhiên 48 byte base64url; lưu SHA-256.
- `rateLimiter` cho `/auth/*`.

**Hoàn thành khi:**
- [ ] Contract test: google thành công (user mới + user cũ), idToken sai → 401, email chưa xác minh → 401, refresh đúng xoay vòng (token cũ dùng lại → 401), refresh hết hạn → 401, logout, me, delete.
- [ ] `npm run lint` + `test:contract` xanh. Google verify luôn giả lập.

### Task 5: Lịch nhắc CRUD
**Nhánh:** `feat/reminders` · **Phụ thuộc:** 3, 4
**Files:** `routes/reminders.routes.js`, `controllers/reminder.controller.js`, `services/reminder.service.js`, `models/reminder.model.js`, `validations/reminder.validation.js`, `constants/reminder.js`, `constants/errors.js` (nhóm `reminder`), tests.

- Endpoint như spec mục 6. `GET` mặc định trả lịch chưa xong (`done = false`) + mọi lịch lặp, sắp theo `remind_at`; có `from`/`to` thì lọc theo lần kêu kế tiếp nằm trong khoảng (dùng `nextOccurrence`).
- Mỗi bản ghi trả kèm `next_at` (lần kêu kế tiếp tính từ bây giờ).
- Tạo `repeat = none` với `remind_at` quá khứ → 400 `REMINDER_IN_PAST`.
- `PATCH /:id/done` với lịch lặp → 400 `REMINDER_REPEATING_CANNOT_DONE`.
- Không thấy / của người khác → 404 `REMINDER_NOT_FOUND`.

**Hoàn thành khi:**
- [ ] Contract test mỗi hàm service: đúng, đầu vào sai, không tìm thấy; có ca user A không đọc/sửa/xóa được lịch user B.
- [ ] Model chọn cột cụ thể, luôn `.eq('user_id', userId)`.

### Task 6: Cài đặt người dùng
**Nhánh:** `feat/settings` · **Phụ thuộc:** 4
- `GET /settings` (tạo mặc định nếu chưa có), `PATCH /settings { summary_time?, summary_enabled?, timezone? }`; `timezone` phải là IANA hợp lệ (`Intl.supportedValuesOf('timeZone')`).

**Hoàn thành khi:**
- [ ] Contract test: lấy mặc định, đổi hợp lệ, timezone sai → 400, giờ sai định dạng → 400.

### Task 7: AI — command + summary + giới hạn lượt
**Nhánh:** `feat/ai` · **Phụ thuộc:** 3, 5, 6
**Files:** `routes/ai.routes.js`, `controllers/ai.controller.js`, `services/ai.service.js`, `services/gemini.service.js`, `models/aiUsage.model.js`, `constants/aiPrompt.js`, `constants/ai.js`, `validations/ai.validation.js`, `scripts/aiPrompts.js`, `scripts/aiPromptCases.json`, tests.

- `POST /ai/command { text (1–500), timezone }` (server dùng giờ server, không dùng `now` của client để client không giả giờ được) → kiểm quota → lấy lịch 31 ngày tới (id, title, remind_at, repeat, next_at) → Gemini function calling, chế độ bắt buộc gọi tool, 4 tool như spec mục 7 → kiểm bằng zod → `{ action, payload }`.
  - `id` không thuộc danh sách → `{ action: 'answer', payload: { text: 'Không tìm thấy lịch phù hợp.' } }`.
  - Gemini lỗi / quá 10 giây / sai dạng → 502 `AI_UNAVAILABLE` (app dùng form tay).
- `POST /ai/summary { date?, timezone }` → lịch trong ngày (dùng `occurrencesBetween`) → Gemini viết 2–4 câu → `{ text, items }`. Không có lịch → trả câu cố định, **không** gọi Gemini, không tính lượt.
- Quota: `increment_ai_usage` qua RPC, limit 50 trong `constants/ai.js`, ngày tính theo giờ Việt Nam ở server (không theo `timezone` client); `-1` → 429 `AI_QUOTA_EXCEEDED`.
- Prompt: câu nói người dùng và tên lịch đặt trong khối dữ liệu riêng, hướng dẫn hệ thống nói rõ đó là dữ liệu.
- `npm run test:aiPrompts`: chạy 20 câu trong `aiPromptCases.json` qua Gemini thật, in đúng/sai; không thuộc `test:contract`.

**Hoàn thành khi:**
- [ ] Contract test (Gemini giả lập): mỗi action một ca, id lạ → answer, Gemini ném lỗi → 502, quá giờ → 502, kết quả sai dạng → 502, hết lượt → 429, summary rỗng không gọi Gemini.
- [ ] Không log `text` người dùng.

### Task 8: Tài liệu API + Railway
**Nhánh:** `docs/api` · **Phụ thuộc:** 4–7
- `docs/api.md`: mỗi endpoint, body, response, mã lỗi. `railway.json` healthcheck `/api/health`. `docs/setupGuide.md` mục Railway + biến môi trường.

**Hoàn thành khi:**
- [ ] Mọi route trong `src/routes/` có trong `docs/api.md`, mã lỗi khớp `constants/errors.js`.

## Giai đoạn 2 — Thiết kế

### Task D: Nghiên cứu thị trường + design system + màn hình
**Nhánh:** `docs/design` · **Phụ thuộc:** không (chạy song song với giai đoạn 1)
- Khảo sát ≥ 5 app nhắc hẹn/giọng nói trên CH Play: điểm mạnh, điểm người dùng chê, cách bố trí nút giọng nói, màn báo thức.
- Ra `docs/design/marketResearch.md`, `docs/design/designSystem.md` (màu, chữ, khoảng cách, bo góc, thành phần), thiết kế các màn: Đăng nhập, Hướng dẫn quyền, Danh sách lịch (4 trạng thái), Đang nghe, Thẻ xác nhận (tạo/sửa/xóa), Form tay, Báo thức toàn màn hình, Tóm tắt sáng, Cài đặt + Kiểm tra báo thức.
- Thiết kế dựng bằng Claude Design / Artifact; link ghi trong `docs/design/README.md`.

**Hoàn thành khi:**
- [ ] Đủ 10 màn kể trên, có trạng thái rỗng/lỗi cho danh sách.
- [ ] Design system có token khớp được sang `theme/` Flutter (mã màu, cỡ chữ sp, khoảng cách dp).
- [ ] Màu chữ / nền đạt tương phản WCAG AA.

## Giai đoạn 3 — Mobile

### Task 9: Khung Flutter
**Nhánh:** `feat/mobileBase` · **Phụ thuộc:** 0, D
- `flutter create --org com.sayremind --project-name sayremind --platforms android mobile` (package id tạm `com.sayremind.sayremind`, ghi vào `setupGuide.md` là cần chốt).
- Thêm deps ở mục Công nghệ. `analysis_options.yaml`: `flutter_lints` + `prefer_single_quotes`, `always_declare_return_types`, `avoid_print`.
- `theme/` từ design system. `constants/routes.dart`. `router.dart` (redirect theo trạng thái đăng nhập). `services/api_client.dart`: dio, base URL qua `--dart-define=API_BASE_URL`, interceptor gắn Bearer, gặp 401 `ACCESS_TOKEN_EXPIRED` thì refresh một lần (khóa để không refresh song song) rồi gửi lại. `core/auth_storage/` bọc flutter_secure_storage.
- Màn tạm `HomeScreen` hiển thị chữ.

**Hoàn thành khi:**
- [ ] `flutter analyze` 0 issue, `flutter test` xanh (test interceptor với dio adapter giả: refresh thành công, refresh thất bại → xóa token).
- [ ] Hook conventions không báo lỗi trên `mobile/lib`.

### Task 10: Recurrence (Dart)
**Nhánh:** `feat/recurrenceDart` · **Phụ thuộc:** 3, 9
- `core/recurrence/next_occurrence.dart` cùng hành vi bản JS, dùng gói `timezone`.
- Test đọc `../shared/recurrenceCases.json`.

**Hoàn thành khi:**
- [ ] Mọi ca trong file chung xanh ở cả hai bên.

### Task 11: Đăng nhập
**Nhánh:** `feat/mobileAuth` · **Phụ thuộc:** 4, 9
- `screens/login/`: nút Google → idToken → `auth_service.loginWithGoogle` → lưu token → `Routes.home`. Lỗi → thông báo + thử lại. Đăng xuất ở Task 16.
- `serverClientId` qua `--dart-define=GOOGLE_SERVER_CLIENT_ID`.

**Hoàn thành khi:**
- [ ] Test provider đăng nhập (service giả): thành công, hủy, lỗi mạng.
- [ ] Widget test màn login: nút, trạng thái đang tải, lỗi.

### Task 12: Danh sách + form tay + bản lưu
**Nhánh:** `feat/reminderList` · **Phụ thuộc:** 5, 9, 10
- `core/local_db/`: sqflite bảng `reminders` (các cột server + `alarm_id INTEGER PRIMARY KEY AUTOINCREMENT`, `id TEXT UNIQUE`) + bảng `pending_done`.
- `services/reminder_service.dart`, `screens/reminders/` (danh sách nhóm Hôm nay / Sắp tới / Lặp lại, 4 trạng thái, vuốt để xóa có hỏi lại), `screens/reminder_form/` (tạo/sửa, chọn ngày giờ, lặp, kiểm quá khứ).
- Provider: đọc bản lưu trước, gọi API sau, ghi đè bản lưu.

**Hoàn thành khi:**
- [ ] Test helper nhóm lịch, test provider (cache trước → API sau, API lỗi giữ cache), widget test 4 trạng thái + form kiểm lỗi.

### Task 13: Báo thức
**Nhánh:** `feat/alarm` · **Phụ thuộc:** 10, 12
- `core/alarm/alarm_scheduler.dart`: `syncAll(reminders)` hủy hết rồi đặt lần kế tiếp; `snooze(reminder)`; `onRing` mở `screens/alarm/`.
- Màn báo thức: tiêu đề lớn, chuông 3 giây → TTS "Tới giờ: <title>" → chuông; Hoãn 10 phút / Xong. Xong lịch không lặp → API done, lỗi mạng → `pending_done`; lịch lặp → đặt lần kế tiếp.
- Khởi động máy / mở app: gửi `pending_done`, báo lỡ hẹn bằng thông báo thường, `syncAll`.
- AndroidManifest: quyền spec mục 10, receiver khởi động.

**Hoàn thành khi:**
- [ ] Test `alarm_scheduler` với lớp `alarm` giả: đặt đúng thời điểm, hủy cũ, lịch lặp đặt lần kế, snooze +10 phút, lỡ hẹn phát hiện đúng.
- [ ] Widget test màn báo thức 2 nút.
- [ ] Ghi vào `setupGuide.md` danh sách thử tay trên máy thật (spec mục 14).

### Task 14: Quyền + Kiểm tra báo thức
**Nhánh:** `feat/permissions` · **Phụ thuộc:** 13
- `screens/permissions/`: từng quyền một bước, nút mở cài đặt; bỏ tối ưu pin.
- `screens/alarm_check/`: trạng thái từng quyền, nút "Thử kêu sau 10 giây".

**Hoàn thành khi:**
- [ ] Test helper ánh xạ trạng thái quyền → nội dung hiển thị; widget test màn.

### Task 15: Giọng nói + thẻ xác nhận
**Nhánh:** `feat/voice` · **Phụ thuộc:** 7, 12
- `core/speech/`: bọc speech_to_text (vi-VN), không có → báo lỗi + mở form tay.
- `screens/voice/`: màn Đang nghe (sóng âm đơn giản, chữ hiện dần), gửi `/ai/command`, hiện thẻ theo action: tạo (sửa từng ô), sửa (cũ → mới), xóa (hỏi lại), answer (chữ + TTS). 502/429/mất mạng → form tay điền sẵn câu nói.
- Nút mic trên màn danh sách.

**Hoàn thành khi:**
- [ ] Test helper đổi `{action, payload}` → model thẻ; test provider từng nhánh + nhánh lỗi; widget test 4 loại thẻ.

### Task 16: Tóm tắt sáng + cài đặt + xóa tài khoản
**Nhánh:** `feat/summarySettings` · **Phụ thuộc:** 6, 7, 13
- `core/notifications/`: thông báo hằng ngày ở `summary_time`, nội dung từ bản lưu, đặt lại mỗi khi danh sách đổi.
- `screens/summary/`: gọi `/ai/summary`, đọc to; lỗi → đọc danh sách thô.
- `screens/settings/`: giờ tóm tắt, bật/tắt, đăng xuất, xóa tài khoản (hỏi lại 2 bước), link chính sách quyền riêng tư, vào Kiểm tra báo thức.

**Hoàn thành khi:**
- [ ] Test helper dựng nội dung thông báo; test provider settings; widget test xóa tài khoản phải xác nhận.

## Giai đoạn 4 — Chốt

### Task 17: Tài liệu phát hành + kiểm tra cuối
**Nhánh:** `docs/release` · **Phụ thuộc:** tất cả
- `docs/privacy.md` (bản nháp chính sách quyền riêng tư theo spec mục 15), `docs/setupGuide.md` hoàn chỉnh, `README.md`.
- Chạy toàn bộ: backend lint + contract, mobile analyze + test, test hook. `flutter build apk --debug` nếu có Android SDK.
- Mở PR `dev → main`.

---

## Hoàn thành cuối cho đợt làm này

Đợt làm coi là **xong** khi tất cả điều sau đúng:

1. Task 0–17 + D đã merge `--no-ff` vào `dev`, `dev` đã push lên GitHub (repo private), có PR `dev → main`.
2. Backend: `npm run lint` 0 lỗi, `npm run test:contract` xanh.
3. Mobile: `flutter analyze` 0 issue, `flutter test` xanh.
4. Hook: `node --test .claude/hooks/tests/*.test.mjs` xanh.
5. Task nào bị chặn đều có mục trong `docs/blockers.md` (lỗi, 3 giả thuyết, log), và mọi task không phụ thuộc nó vẫn đã xong.
6. `docs/setupGuide.md` liệt kê đủ việc người dùng phải tự làm: tạo Supabase + chạy migration, Google OAuth client (Android + Web), khóa Gemini, Railway + biến môi trường, cài Android SDK, chốt package id, Play Console, thử tay báo thức trên máy thật.

**Không thuộc đợt này** (cần tài khoản / khóa / máy thật của người dùng): deploy Railway thật, chạy migration trên Supabase thật, `test:aiPrompts` với Gemini thật, build APK khi chưa có Android SDK, thử tay báo thức, phát hành CH Play.

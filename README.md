# SayRemind

App Android nhắc hẹn bằng giọng nói và AI. Bạn nói một câu, AI đề xuất lịch, bạn bấm xác nhận thì mới lưu. Tới giờ máy kêu như báo thức. Giao diện tiếng Việt.

Code đã merge vào `dev`. **Chưa phát hành và chưa chạy trên máy Android lần nào.**

## Cấu trúc

| Đường dẫn | Nội dung |
|---|---|
| `backend/` | Node.js (ESM) + Express 5, Supabase Postgres, Gemini. Mã ở `src/`, migration ở `scripts/migrations/`, test ở `tests/contracts/` |
| `mobile/` | Flutter (Android): Riverpod, go_router, dio, sqflite, alarm, speech_to_text, flutter_tts. Mã ở `lib/`, test ở `test/`, bản xem thử ở `preview/` |
| `shared/recurrenceCases.json` | Ca test tính lần lặp, dùng chung cho bản JS và bản Dart |
| `docs/` | Tài liệu |
| `.claude/` | Quy tắc và hook cho công cụ lập trình |

| Cần gì | Đọc |
|---|---|
| Quy ước code | `CLAUDE.md` |
| Việc chủ dự án phải làm để chạy thật | `docs/setupGuide.md` |
| API, database | `docs/api.md`, `docs/database.md` |
| Bảo mật | `docs/security/threatModel.md`, `docs/security/scanResults.md` |
| Quyền riêng tư (bản nháp) | `docs/privacy.md` |
| Tiến độ, việc còn hở | `docs/progress.md`, `docs/backlog.md` |

## Chạy backend

Cần Node 22 trở lên. Tạo `backend/.env` (tên biến: bảng trong `docs/setupGuide.md`). Không commit file này. API dữ liệu cần Supabase đã chạy migration.

```bash
cd backend
npm install
npm run dev      # nodemon; chạy thường: npm start. Cổng lấy từ PORT, mặc định 5000
```

Kiểm tra: `http://localhost:5000/api/health`. Endpoint này không kiểm database hay biến môi trường.

## Chạy app Android

Cần Flutter (Dart 3.13.3 trở lên), Android SDK và máy hoặc emulator.

```bash
cd mobile
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5000/api \
  --dart-define=GOOGLE_SERVER_CLIENT_ID=<web-client-id>.apps.googleusercontent.com
```

- `API_BASE_URL` kết thúc bằng `/api`. Không truyền thì dùng `http://10.0.2.2:5000/api` (máy tính nhìn từ emulator). Máy thật phải dùng địa chỉ mà máy đó gọi được.
- Thiếu `GOOGLE_SERVER_CLIENT_ID` thì bấm đăng nhập sẽ báo chưa cấu hình.
- `PRIVACY_POLICY_URL` (tùy chọn): hiện địa chỉ và nút sao chép ở hộp quyền riêng tư trong Cài đặt.
- Bản release bắt buộc `API_BASE_URL` là HTTPS. Hiện bản release **đang ký bằng khóa debug**.

## Xem thử giao diện trên trình duyệt

Chỉ để thử giao diện. API, đăng nhập, giọng nói, báo thức, thông báo, quyền và kho lưu đều là **giả** (`mobile/preview/`). Không cần backend.

```bash
cd mobile
flutter build web -t preview/main_preview.dart --no-web-resources-cdn
node preview/serve.mjs
```

Mở `http://127.0.0.1:5173/`. Tham số đặt **trước** dấu `#` (`mobile/preview/preview_options.dart`). Giá trị lạ thì dùng mặc định.

| Tham số | Tác dụng |
|---|---|
| `state=data`, `empty`, `error`, `loading` | Trạng thái ép lên API giả (mặc định `data`) |
| `auth=out` | Mở khi chưa đăng nhập (mặc định đã đăng nhập) |
| `login=fail` | Đăng nhập Google giả báo lỗi |
| `cache=1` | Máy đã có bản lưu (thử cùng `state=error` hoặc `loading`) |
| `ring=1` | Mở lúc một chuông đang kêu |
| `ai=ok`, `down`, `quota`, `offline` | AI giả cho lệnh nói và tóm tắt |
| `mic=ok`, `denied`, `silent`, `unavailable` | Micro giả |
| `delete=fail` | Xóa tài khoản bị từ chối |
| `unsent=1` | Còn một nút Xong chưa gửi (thử hộp đăng xuất) |

Ví dụ: `http://127.0.0.1:5173/?state=empty#/settings`. Màn tóm tắt: `#/summary`. Thêm, sửa, xóa chỉ lưu trong bộ nhớ, tải lại trang là về dữ liệu mẫu.

## Test

```bash
cd backend && npm run lint && npm run test:contract
cd mobile && flutter analyze && flutter test
node --test .claude/hooks/tests/*.test.mjs     # chạy ở gốc repo
cd backend && npm run test:aiPrompts           # chạy tay: 25 câu qua Gemini thật, cần GEMINI_API_KEY
```

## Đã kiểm và chưa kiểm (2026-11-28, commit `0779b97`)

| Hạng mục | Trạng thái |
|---|---|
| Backend lint | Đã chạy: sạch |
| Backend contract test | Đã chạy: 243/243 (model và Gemini giả) |
| `flutter analyze` | Đã chạy: 0 issue |
| `flutter test` | Đã chạy: 741 test qua (phần chạm máy và mạng dùng bản giả) |
| Test hook | Đã chạy: 19/19 |
| Giao diện | Chỉ thử trên bản xem thử web với dữ liệu giả |
| `npm audit` | Gói chạy thật: 0 lỗ hổng. Tính cả gói dev: còn 2 mức moderate (dưới `nodemon`) |
| Gemini thật, `test:aiPrompts` | Đúng 25/25 với `gemini-3.5-flash-lite` ngày 2026-11-28; chưa thử tóm tắt buổi sáng |
| Supabase thật, migration `001_init.sql` | **Chưa chạy** |
| Đăng nhập Google thật | **Chưa chạy** |
| Deploy Railway | **Chưa chạy** |
| Build APK debug | Đã build được. **Chưa cài, chưa chạy** trên máy hay emulator |
| Máy Android: báo thức, quyền, màn khóa, thông báo, micro, đọc to, khởi động lại máy, khóa receiver | **Chưa thử** |
| Semgrep, Gitleaks, OSV-Scanner | **Không cài, không chạy** |

Trước khi phát hành phải làm hết `docs/setupGuide.md`.

# Hướng dẫn cài đặt (phần người dùng tự làm)

Claude không tự tạo tài khoản, khóa API hay dịch vụ trả phí (CLAUDE.md mục 0.2). Các mục dưới sẽ được bổ sung chi tiết dần.

## Supabase

- Project đang dùng: ref `bufjlatphgwlslvtljqk` (`SUPABASE_URL=https://bufjlatphgwlslvtljqk.supabase.co`). Chạy migration trong SQL Editor của project này. Backend chỉ cần URL + service_role key, không cần mật khẩu DB.
Tạo project, lấy URL và service role key (chỉ để ở biến môi trường backend), chạy các file trong `backend/scripts/migrations/` theo thứ tự số.

**Trạng thái:** `001_init.sql` chưa chạy trên DB thật; chạy trong SQL Editor của Supabase, chạy 2 lần để chắc không lỗi.

## Google OAuth
Tạo 2 OAuth client trong Google Cloud Console:
- **Web client ID**: dùng làm `serverClientId` của `google_sign_in` trên Android, để idToken có audience là client này. Truyền cho app lúc build bằng `--dart-define=GOOGLE_SERVER_CLIENT_ID=...`; thiếu thì nút đăng nhập báo "chưa cấu hình".
- **Android client**: nhập package name (applicationId đã chốt) và SHA-1 của khóa ký debug và release (thêm một client cho mỗi SHA-1).

Backend: đặt `GOOGLE_CLIENT_IDS` = các client ID chấp nhận, cách nhau bằng dấu phẩy (tối thiểu Web client ID; thêm Android client ID nếu muốn chấp nhận cả hai). idToken có audience ngoài danh sách này bị từ chối 401 `GOOGLE_TOKEN_INVALID`.

## Gemini API key
1. Vào Google AI Studio (https://aistudio.google.com/apikey), đăng nhập Google, bấm **Create API key**.
2. Đặt vào `backend/.env` (máy mình) và biến môi trường Railway: `GEMINI_API_KEY=<khóa>`. Không commit khóa, không đưa khóa vào app.
3. `GEMINI_MODEL` (tùy chọn): mặc định `gemini-2.5-flash`; đổi biến này nếu muốn model khác hoặc Google ngừng model đó.
4. Thử prompt: trong `backend/` chạy `npm run test:aiPrompts`. Lệnh gửi 20 câu tiếng Việt trong `scripts/aiPromptCases.json` tới Gemini thật (giờ giả lập cố định, không đụng database), giãn 7 giây mỗi câu nên mất khoảng 3 phút, in ĐÚNG/SAI từng câu kèm lý do. Có tính vào hạn mức của khóa. Model không tất định nên vài câu có thể đổi kết quả giữa các lần chạy.

Nếu mọi câu đều báo `AI_UNAVAILABLE`, đọc dòng lý do đi kèm: khóa sai, model không tồn tại, hết hạn mức, hoặc quá 10 giây. SDK `@google/genai` 3.6.1 mặc định gọi API bản `v1`; nếu Google báo không nhận trường `tools` / `systemInstruction`, đặt thêm `GOOGLE_GENAI_API_VERSION=v1beta` (SDK tự đọc biến này).

## Railway và biến môi trường

### Tạo service
1. Railway → New Project → Deploy from GitHub repo, chọn repo SayRemind và nhánh muốn deploy.
2. Service → Settings → **Root Directory** = `backend`.
3. File `backend/railway.json` **không tự đi theo Root Directory**: ở ô Railway Config File điền đường dẫn tính từ gốc repo `/backend/railway.json`.
4. Kiểm lại trong Settings: Start Command = `node --import ./register.js src/server.js`, Healthcheck Path = `/api/health`. Nếu không nhận từ file thì điền tay hai ô này.
5. Đặt biến môi trường (bảng dưới) trong tab Variables, rồi deploy.
6. Settings → Networking → Generate Domain; lấy URL HTTPS dán vào cấu hình app. Mở `https://<tên-miền>/api/health` phải thấy `{"success":true,"data":{"status":"ok"},"message":"OK"}`.

**Lưu ý về `railway.json`:** file khai `builder: RAILPACK`, **chưa deploy thử**. Tài liệu Railway (https://docs.railway.com/reference/config-as-code, xem ngày 2026-11-28) ghi giá trị hợp lệ là `RAILPACK` (mặc định) và `DOCKERFILE`; cũng ghi config-as-code đã bị đánh dấu ngừng dùng, chỉ hỗ trợ service cũ tới 2027-01-01. Nếu Railway báo lỗi hoặc bỏ qua file, cấu hình trong dashboard như bước 4.

### Biến môi trường

Ví dụ đều là giá trị giả. Không commit giá trị thật.

| Tên | Ý nghĩa | Ví dụ giả | Bắt buộc |
|---|---|---|---|
| `SUPABASE_URL` | URL project Supabase | `https://abcdxyz.supabase.co` | Có |
| `SUPABASE_SERVICE_ROLE_KEY` | Khóa service_role (bỏ qua RLS, chỉ để ở backend) | `fake-service-role-key` | Có |
| `JWT_SECRET` | Chuỗi ngẫu nhiên ký access token, tối thiểu 32 ký tự. Đổi khóa thì access token cũ hết dùng được | `thay-bang-chuoi-ngau-nhien-dai-it-nhat-32-ky-tu` | Có |
| `GOOGLE_CLIENT_IDS` | Client ID Google được chấp nhận, cách nhau bằng dấu phẩy | `111-web.apps.googleusercontent.com,222-android.apps.googleusercontent.com` | Có |
| `GEMINI_API_KEY` | Khóa Gemini, dùng cho `/api/ai/*` | `fake-gemini-key` | Có |
| `RAILPACK_NODE_VERSION` | Ép bản Node khi Railpack build; được ưu tiên hơn `engines` trong `package.json` | `22` | Không |
| `NODE_ENV` | Môi trường chạy. Không đặt `test` trên server (tắt log) | `production` | Không |
| `GEMINI_MODEL` | Model Gemini, mặc định `gemini-2.5-flash` | `gemini-2.5-flash` | Không |
| `GOOGLE_GENAI_API_VERSION` | SDK Gemini tự đọc; chỉ đặt khi gặp lỗi nêu ở mục Gemini | `v1beta` | Không |
| `CORS_ORIGINS` | Origin web được gọi API, cách nhau bằng dấu phẩy. App Android không cần | `https://web.example.com` | Không |
| `PORT` | **Railway tự cấp, không tự đặt.** Server đọc biến này; chạy ở máy mình không có thì dùng 5000 | (không đặt) | Không |

- Backend cần Node 22 trở lên (`@supabase/supabase-js`, `google-auth-library`, `@google/genai` đều đòi `>=22`). `package.json` đã khai `engines.node: ">=22"`, Railpack đọc trường này để chọn bản Node (https://railpack.com/languages/node). Chạy ở máy mình cũng dùng Node 22 trở lên.
- Server không kiểm biến môi trường lúc khởi động và `/api/health` không đụng database: **healthcheck xanh vẫn có thể thiếu biến**. Thiếu biến chỉ lộ ra khi gọi API dùng tới nó. Sau khi deploy, thử đăng nhập, tải danh sách lịch và một lệnh AI.

### Thư mục `shared/`
`shared/recurrenceCases.json` nằm ngoài `backend/` nên không có trong bản deploy khi Root Directory = `backend`. Không ảnh hưởng: `backend/src/` không import gì từ `shared/`; phía backend chỉ test `tests/contracts/recurrence.contract.test.js` đọc file này. Chạy test ở máy mình hoặc CI với đủ repo.


## Android SDK
Cài Android Studio hoặc command-line tools, chấp nhận license (`flutter doctor --android-licenses`) để chạy `flutter build apk --debug`.

## Chốt package id
App đang dùng package id **tạm** `com.sayremind.sayremind`. Chọn applicationId cuối cùng (dạng `com.xxx.sayremind`) trước khi tạo client OAuth và app trên Play Console; đã lên Play Console thì không đổi được.

Khi đổi: sửa `namespace` và `applicationId` trong `mobile/android/app/build.gradle.kts`, chuyển `MainActivity.kt` sang thư mục `mobile/android/app/src/main/kotlin/` đúng tên package mới và sửa dòng `package` trong file đó.

## Chạy app mobile
Địa chỉ backend truyền lúc build, kết thúc bằng `/api`. Không truyền thì dùng `http://10.0.2.2:5000/api` (backend trên máy tính, nhìn từ emulator).

```bash
cd mobile
flutter pub get
flutter run --dart-define=API_BASE_URL=https://<ten-service>.up.railway.app/api \
  --dart-define=GOOGLE_SERVER_CLIENT_ID=<web-client-id>.apps.googleusercontent.com
```

## Xem thử giao diện trên trình duyệt
Chỉ để test giao diện; API và token đều là giả (`mobile/preview/`).

```bash
cd mobile
flutter build web -t preview/main_preview.dart --no-web-resources-cdn
node preview/serve.mjs
```

Mở `http://127.0.0.1:5173/`. Tham số đặt trước dấu `#`: `?state=data|empty|error|loading`, `?auth=in|out`, `?login=fail` (thử lỗi đăng nhập), `?cache=1` (máy đã có bản lưu, dùng cùng `state=error`), `?ring=1` (mở lúc chuông đang kêu), `?ai=ok|down|quota|offline` (cả câu nói lẫn tóm tắt; `?ai=down&cache=1` thử đọc lịch lưu trên máy), `?mic=ok|denied|silent|unavailable`, `?delete=fail` (xóa tài khoản lỗi), `?unsent=1` (còn nút Xong chưa gửi, thử hộp đăng xuất). Màn tóm tắt: `#/summary`. Thêm / sửa / xóa chạy thật trong bộ nhớ, tải lại trang là về dữ liệu mẫu, ví dụ `http://127.0.0.1:5173/?state=empty#/settings`.

## Chính sách quyền riêng tư
Màn Cài đặt có bản tóm tắt. Có trang đầy đủ rồi thì truyền thêm `--dart-define=PRIVACY_POLICY_URL=https://...` lúc build để hiện địa chỉ và nút sao chép.

## Build bản release
Bản release bắt buộc dùng HTTPS: thiếu `API_BASE_URL` hoặc URL không phải `https://` thì app ném lỗi ngay lúc khởi động.

```bash
cd mobile
flutter build apk --release --dart-define=API_BASE_URL=https://<ten-service>.up.railway.app/api \
  --dart-define=GOOGLE_SERVER_CLIENT_ID=<web-client-id>.apps.googleusercontent.com
```

Đưa lên Play Console thì đổi `apk` thành `appbundle` (cùng `--dart-define`) và ký bằng khóa upload riêng.

## Font Be Vietnam Pro
App đang dùng font hệ thống. Để nhúng font thiết kế:
1. Tải Be Vietnam Pro từ Google Fonts (giấy phép OFL), lấy 3 file Regular, SemiBold, Bold, bỏ vào `mobile/assets/fonts/` (kèm `OFL.txt`).
2. Khai báo trong `mobile/pubspec.yaml`, dưới khóa `flutter:`:

```yaml
  fonts:
    - family: BeVietnamPro
      fonts:
        - asset: assets/fonts/BeVietnamPro-Regular.ttf
          weight: 400
        - asset: assets/fonts/BeVietnamPro-SemiBold.ttf
          weight: 600
        - asset: assets/fonts/BeVietnamPro-Bold.ttf
          weight: 700
```

3. Trong `mobile/lib/theme/app_text.dart`, đổi `fontFamily` thành `'BeVietnamPro'`.

## Play Console
Tạo tài khoản nhà phát triển, tạo app, tạo khóa upload (`key.properties`, `*.jks` giữ ngoài git).

## Thử tay báo thức

Bắt buộc trên máy thật trước mỗi bản phát hành, ít nhất một máy Xiaomi hoặc Oppo. Chuẩn bị: cấp thông báo, báo thức chính xác, toàn màn hình, tắt tối ưu pin.

- [ ] Đặt lịch sau 2 phút, khóa màn hình: màn hình bật, chuông + rung; sau 3 giây chuông nhỏ lại và máy đọc "Tới giờ: …" nghe rõ (chỉnh âm lượng đa phương tiện), rồi chuông to lại.
- [ ] Bấm Xong lịch một lần: chuông tắt, lịch biến khỏi danh sách (kiểm cả trên server).
- [ ] Bấm Xong lịch hằng ngày: lịch còn, hôm sau kêu tiếp.
- [ ] Bấm Hoãn 10 phút, mở lại app trong lúc chờ: 10 phút sau vẫn kêu.
- [ ] Đang kêu, vuốt thông báo và vuốt app khỏi "gần đây": chuông không tắt; chạm thông báo mở đúng màn báo thức.
- [ ] Tắt app hẳn rồi chờ tới giờ: vẫn kêu.
- [ ] Hai lịch cùng một phút (một lịch một lần, một lịch hằng ngày): kêu lần lượt, không mất cái nào. Bấm Xong / Hoãn cái đầu thì mở ngay màn của cái sau.
- [ ] Hai lịch cùng một phút, để cái đầu kêu hơn 1 phút rồi mới mở app (cả khi app đã tắt hẳn): cái đang xếp hàng vẫn kêu sau đó, không bị báo "Bạn đã lỡ".
- [ ] Bật máy bay rồi bấm Xong: mở mạng, kéo làm mới, server nhận done.
- [ ] Khởi động lại máy trước giờ hẹn (không mở app): vẫn kêu.
- [ ] Khởi động lại máy, bật lên trễ không quá 15 phút so với giờ hẹn: vẫn kêu.
- [ ] Bật tóm tắt sáng, tắt máy nhiều ngày qua vài giờ tóm tắt, bật lại (không mở app): thông báo tóm tắt cũ của các ngày đã qua không bắn dồn một lượt.
- [ ] Đổi múi giờ máy sau khi đã đặt lịch, mở lại app, thoát ra: chuông vẫn kêu đúng mốc giờ cũ.
- [ ] Android 13 trở lên: màn "Kiểm tra báo thức" hiện "Báo thức đúng giờ" là đã bật.
- [ ] Tắt máy qua giờ hẹn hơn 15 phút, bật lại, mở app: có thông báo "Bạn đã lỡ: …", không kêu chuông.
- [ ] Chế độ tiết kiệm pin: vẫn kêu đúng phút.
- [ ] Đăng xuất (Cài đặt), cả lúc đang có chuông kêu: không còn báo thức nào kêu, thông báo bị xóa, kể cả tóm tắt sáng đã hẹn; đăng nhập lại được chọn tài khoản Google.
- [ ] Xóa tài khoản lúc tắt mạng: báo lỗi, lịch và báo thức còn nguyên. Mở mạng xóa lại: máy sạch, về màn đăng nhập.
- [ ] Tóm tắt sáng: đặt giờ nhắc sau 2 phút, tắt app hẳn: có thông báo liệt kê việc hôm nay; chạm vào mở màn tóm tắt và đọc to (thử cả khi app đang tắt hẳn).
- [ ] Khởi động lại máy trước giờ tóm tắt (không mở app): thông báo vẫn hiện.
- [ ] Đổi giờ nhắc hoặc tắt tóm tắt: không còn thông báo ở giờ cũ.
- [ ] Hết phiên (thu hồi phiên ở server, ví dụ xóa dòng trong `user_sessions` rồi chờ access token hết hạn): màn đăng nhập báo hết phiên, báo thức đã đặt vẫn kêu, kể cả sau khi tắt mở app; Xong / Hoãn chạy, lịch lặp được đặt lần kế tiếp.
- [ ] Sau khi hết phiên, đăng nhập lại đúng tài khoản: nút Xong bấm lúc hết phiên được gửi lên server. Đăng nhập tài khoản khác: không còn lịch, báo thức nào của người trước.
- [ ] Gửi broadcast `com.gdelataillade.alarm.ACTION_STOP` bằng `adb shell am broadcast` lúc đang kêu (kèm `-n <package>/com.gdelataillade.alarm.alarm.AlarmReceiver`, máy không root): bị từ chối, chuông vẫn kêu.

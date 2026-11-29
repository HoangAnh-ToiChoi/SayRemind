# Hướng dẫn cài đặt và phát hành (việc chủ dự án tự làm)

Claude không tự tạo tài khoản, khóa API hay dịch vụ trả phí (CLAUDE.md mục 0.2). Làm theo thứ tự từ trên xuống, xong mục nào đánh dấu mục đó. Tính tới 2026-11-28, **chưa mục nào được kiểm chứng đã làm xong**: chưa chạy Supabase, Gemini, đăng nhập Google, Railway thật, chưa build APK, chưa thử máy.

Phần nói về giao diện hay chính sách của Google, Supabase, Railway có thể đã đổi: đối chiếu với tài liệu hiện hành của họ.

## Bước 1. Chuẩn bị máy

- [ ] Node 22 trở lên (`backend/package.json` khai `engines.node: ">=22"`).
- [ ] Flutter có Dart 3.13.3 trở lên.
- [ ] Lấy code nhánh `dev`; trong `backend/` chạy `npm install`, trong `mobile/` chạy `flutter pub get`.

## Bước 2. Chốt package id

- [ ] App đang dùng id **tạm** `com.sayremind.sayremind`. Chọn id cuối cùng (dạng `com.xxx.sayremind`) **trước khi** tạo client OAuth và app trên Play Console. Đã lên Play Console thì không đổi được.
- [ ] Nếu đổi (việc sửa code, làm trên nhánh riêng): sửa `namespace` và `applicationId` trong `mobile/android/app/build.gradle.kts`, chuyển `MainActivity.kt` sang thư mục `mobile/android/app/src/main/kotlin/` đúng tên package mới và sửa dòng `package` trong file đó.

## Bước 3. Supabase và migration

- [ ] Project đang ghi nhận: ref `bufjlatphgwlslvtljqk` (`https://bufjlatphgwlslvtljqk.supabase.co`). Muốn dùng project khác thì tạo mới.
- [ ] Mở **SQL Editor**, dán toàn bộ `backend/scripts/migrations/001_init.sql`, bấm Run. **File này chưa từng chạy trên DB thật.**
- [ ] Chạy tiếp `backend/scripts/migrations/002_grants.sql` (cấp quyền bảng cho backend; thiếu bước này mọi truy vấn trả lỗi 42501).
- [ ] Chạy lại lần thứ hai: phải không lỗi.
- [ ] Kiểm: có 5 bảng `users`, `user_sessions`, `reminders`, `user_settings`, `ai_usage`; cả 5 bật RLS và **không có policy**; có hàm `increment_ai_usage`.
- [ ] Kiểm hàm trên chỉ `service_role` gọi được (gọi RPC bằng khóa anon phải bị từ chối).
- [ ] Lấy URL project và khóa `service_role`. Khóa này bỏ qua RLS: chỉ để ở backend. Backend không cần mật khẩu DB.

Sau này có thêm file migration thì chạy theo thứ tự số.

## Bước 4. Google OAuth

- [ ] Trong Google Cloud Console, cấu hình màn đồng ý OAuth (tên app, địa chỉ hỗ trợ, tài khoản thử).
- [ ] Tạo **Web client ID**. App dùng nó làm `serverClientId` (`--dart-define=GOOGLE_SERVER_CLIENT_ID=...`), để idToken có audience là client này.
- [ ] Tạo **Android client**: package name đã chốt và SHA-1 của khóa ký. Mỗi SHA-1 một client: khóa debug, khóa upload, và khóa Play App Signing (lấy trong Play Console sau khi tải bản đầu lên).
- [ ] Đặt biến `GOOGLE_CLIENT_IDS` cho backend: các client ID được chấp nhận, cách nhau bằng dấu phẩy, tối thiểu có Web client ID. idToken có audience ngoài danh sách bị từ chối 401 `GOOGLE_TOKEN_INVALID`.

## Bước 5. Khóa Gemini

- [ ] Vào Google AI Studio (https://aistudio.google.com/apikey), tạo API key. Không commit, không đưa vào app.
- [ ] **Đọc điều khoản dữ liệu** của gói đang dùng (miễn phí hay trả phí), rồi điền vào `docs/privacy.md`.
- [ ] Đặt hạn mức và cảnh báo chi phí phía Google. Code chỉ giới hạn 50 lượt/user/ngày, không có trần toàn hệ thống.

## Bước 6. Biến môi trường backend

Đặt trong `backend/.env` (máy mình, git bỏ qua) và trong Railway Variables. Danh sách theo `backend/src/configs/` và các nơi code đọc. Ví dụ đều là giá trị giả.

| Tên | Ý nghĩa | Ví dụ giả | Bắt buộc |
|---|---|---|---|
| `SUPABASE_URL` | URL project Supabase | `https://abcdxyz.supabase.co` | Có |
| `SUPABASE_SERVICE_ROLE_KEY` hoặc `SUPABASE_SECRET_KEY` | Khóa bí mật của backend: service_role cũ hoặc secret key `sb_secret_…` (không dùng publishable key) | `fake-service-role-key` | Có (một trong hai) |
| `JWT_SECRET` | Chuỗi **ngẫu nhiên** ký access token, tối thiểu 32 ký tự. Đổi khóa thì access token cũ hết dùng được | `thay-bang-chuoi-ngau-nhien-dai-it-nhat-32-ky-tu` | Có |
| `GOOGLE_CLIENT_IDS` | Client ID Google được chấp nhận, cách nhau bằng dấu phẩy | `111-web.apps.googleusercontent.com,222-android.apps.googleusercontent.com` | Có |
| `GEMINI_API_KEY` | Khóa Gemini cho `/api/ai/*` | `fake-gemini-key` | Có |
| `GEMINI_MODEL` | Model, mặc định `gemini-3.5-flash-lite` | `gemini-3.5-flash-lite` | Không |
| `GOOGLE_GENAI_API_VERSION` | SDK Gemini tự đọc; chỉ đặt khi gặp lỗi ở bước 7 | `v1beta` | Không |
| `NODE_ENV` | Môi trường chạy. Không đặt `test` trên server (tắt log) | `production` | Không |
| `CORS_ORIGINS` | Origin web được gọi API, cách nhau bằng dấu phẩy. App Android không cần | `https://web.example.com` | Không |
| `PORT` | **Railway tự cấp, không tự đặt.** Không có thì dùng 5000 | (không đặt) | Không |
| `RAILPACK_NODE_VERSION` | Biến của Railpack để ép bản Node khi build | `22` | Không |

Server không kiểm biến lúc khởi động và `/api/health` không đụng database: **healthcheck xanh vẫn có thể thiếu biến**. Thiếu biến chỉ lộ ra khi gọi API dùng tới nó.

## Bước 7. Chạy thử backend và prompt với dịch vụ thật

- [ ] `cd backend && npm run dev`, mở `http://localhost:5000/api/health`.
- [ ] `npm run test:aiPrompts`: gửi 20 câu tiếng Việt trong `scripts/aiPromptCases.json` tới Gemini thật (giờ giả lập cố định, không đụng database), giãn 7 giây mỗi câu nên mất khoảng 3 phút, in ĐÚNG/SAI kèm lý do. Tính vào hạn mức khóa. Mục tiêu theo spec: ít nhất 18/20. Model không tất định nên kết quả có thể đổi giữa các lần chạy. **Chưa chạy lần nào.**

Nếu mọi câu báo `AI_UNAVAILABLE`, đọc lý do đi kèm: khóa sai, model không tồn tại, hết hạn mức, hoặc quá 10 giây. Nếu Google báo không nhận trường `tools` / `systemInstruction`, thử đặt `GOOGLE_GENAI_API_VERSION=v1beta`.

## Bước 8. Android SDK và chạy app

- [ ] Cài Android Studio hoặc command-line tools; project dùng `compileSdk 37`, `minSdk 24`. Chạy `flutter doctor --android-licenses`.
- [ ] `cd mobile && flutter build apk --debug`. **Chưa build lần nào**, có thể phát sinh lỗi Gradle. Lỗi thì giao lại thành một task.
- [ ] Chạy app. Địa chỉ backend kết thúc bằng `/api`; không truyền thì dùng `http://10.0.2.2:5000/api` (máy tính nhìn từ emulator). Máy thật thì truyền địa chỉ máy đó gọi được, tốt nhất là URL Railway ở bước 10.

```bash
cd mobile
flutter run --dart-define=API_BASE_URL=https://<ten-service>.up.railway.app/api \
  --dart-define=GOOGLE_SERVER_CLIENT_ID=<web-client-id>.apps.googleusercontent.com
```

- [ ] Sau khi build, xem manifest đã gộp (Android Studio, tab Merged Manifest): `AlarmReceiver` phải `exported="false"`; xem danh sách quyền và mọi thành phần `exported="true"` (đã biết: `MainActivity`, `BootReceiver` của gói `alarm`; quyền thêm `ACCESS_NOTIFICATION_POLICY`).

Xem thử giao diện không cần Android (dữ liệu giả): lệnh và tham số ở `README.md`.

## Bước 9. Thử tay trên máy thật

Bắt buộc trước mỗi bản phát hành, trên ít nhất một máy Xiaomi hoặc Oppo, thêm một máy Android 14 trở lên. Chuẩn bị: cấp thông báo, báo thức chính xác, toàn màn hình, tắt tối ưu pin. **Chưa mục nào được thử.** Mục nào trượt thì ghi lại máy, bản Android, cách lặp lại.

### Đăng nhập, lịch, giọng nói

- [ ] Đăng nhập Google, tải danh sách, tạo / sửa / xóa lịch bằng tay.
- [ ] Lần đầu: màn hướng dẫn quyền xin đúng từng quyền; màn "Kiểm tra báo thức" hiện đúng trạng thái; nút "Thử kêu sau 10 giây" chạy.
- [ ] Nói tiếng Việt tạo, sửa, xóa, hỏi lịch: có thẻ xác nhận, chưa bấm thì chưa lưu; câu trả lời được đọc to.
- [ ] Từ chối quyền micro, tắt mạng, máy không có dịch vụ nhận giọng nói: app có lối đi tiếp.
- [ ] Bấm mic rồi im khoảng 8 giây mới nói: app vẫn nghe (trong lúc chờ có thể nghe tiếng bíp khi máy mở lại micro). Nói xong ngừng khoảng 4 giây thì app tự gửi.
- [ ] Mất mạng khi mở app: vẫn thấy bản lưu.
- [ ] Đang nhập dở biểu mẫu thì chạm thông báo tóm tắt: app về trang chủ, dữ liệu đang nhập bị bỏ.

### Báo thức

- [ ] Đặt lịch sau 2 phút, khóa màn hình (máy có mã khóa), cài đặt mặc định: màn hình bật, chuông báo thức của điện thoại + rung; sau 3 giây chuông nhỏ lại, máy đọc "Tới giờ: …" nghe rõ (chỉnh âm lượng đa phương tiện), rồi chuông to lại. Cứ 10 giây đọc lại một lần.
- [ ] Nói "đặt lịch đi học thứ tư 7 giờ sáng, thứ bảy 11 giờ trưa": thẻ hiện đúng 2 dòng, đúng ngày lần đầu; đổi giờ một dòng, bỏ rồi chọn lại một dòng; lưu thì danh sách có đủ và báo thức đặt đúng.
- [ ] Nói "5 giờ rưỡi sáng thứ 3, 5, 7 nhắc tôi tập thể dục" (3 dòng) và "thứ 4 học toán 7 giờ, thứ 7 học anh 11 giờ" (app bảo nói từng việc).
- [ ] Cài đặt → Màu giao diện → Đỏ: đổi ngay, không phải mở lại app; xem lại màn chính, màn nói, thẻ xác nhận, hộp xóa, màn báo thức, đăng nhập; tắt hẳn app mở lại vẫn đỏ; đổi về Xanh như cũ.
- [ ] Cài đặt → Giọng đọc: chạm từng giọng đều nghe thử được và nghe khác nhau; chọn một giọng rồi đặt lịch sau 2 phút, lúc kêu đọc đúng giọng đó (thử cả khi tắt mạng).
- [ ] Để chuông kêu 1 phút không bấm gì: máy đọc đều khoảng 10 giây một lần, lời đọc rơi đúng lúc chuông nhỏ; bấm Xong hoặc Hoãn là im cả chuông lẫn lời đọc.
- [ ] Đang dùng app khác (không khóa máy) lúc tới giờ: ghi lại máy có đọc không. Nếu không đọc mà chuông vẫn nhỏ theo nhịp, báo lại.
- [ ] Lặp lại khi app đã tắt hẳn: màn báo thức vẫn hiện trên màn khóa (app không khai `showWhenLocked` trong manifest, phải kiểm kỹ).
- [ ] Lúc chuông kêu trên màn khóa, bấm quay lại, vuốt, chạm thông báo khác: không vào được màn khác của app khi máy còn khóa. Sau khi bấm Xong, app không còn nổi trên màn khóa.
- [ ] Bấm Xong lịch một lần: chuông tắt, lịch biến khỏi danh sách (kiểm cả trên server).
- [ ] Bấm Xong lịch hằng ngày: lịch còn, hôm sau kêu tiếp.
- [ ] Bấm Hoãn 10 phút, mở lại app trong lúc chờ: 10 phút sau vẫn kêu.
- [ ] Thông báo của chuông không có nút tắt (cố ý). Đang kêu, vuốt thông báo và vuốt app khỏi "gần đây": chuông không tắt; chạm thông báo mở đúng màn báo thức. Không có đường nào làm người dùng kẹt với chuông không tắt được.
- [ ] Tắt app hẳn rồi chờ tới giờ: vẫn kêu.
- [ ] Hai lịch cùng một phút (một lịch một lần, một lịch hằng ngày): kêu lần lượt, không mất cái nào. Bấm Xong / Hoãn cái đầu thì mở ngay màn cái sau.
- [ ] Hai lịch cùng một phút, để cái đầu kêu hơn 1 phút rồi mới mở app (cả khi app đã tắt hẳn): cái đang xếp hàng vẫn kêu sau đó, không bị báo "Bạn đã lỡ".
- [ ] Bật máy bay rồi bấm Xong: mở mạng, kéo làm mới, server nhận done.
- [ ] Đổi múi giờ máy sau khi đã đặt lịch, mở lại app rồi thoát: chuông vẫn kêu đúng mốc giờ cũ.
- [ ] Android 13 trở lên: màn "Kiểm tra báo thức" hiện "Báo thức đúng giờ" đã bật.
- [ ] Chế độ tiết kiệm pin: vẫn kêu đúng phút.

### Chuông báo thức và kiểu báo

Dùng nút "Thử kêu sau 10 giây" và một lịch thật.

- [ ] Máy mới cài: kêu đúng chuông báo thức mặc định của điện thoại. Đổi chuông mặc định trong app Đồng hồ / Cài đặt máy: lần sau app kêu theo âm mới.
- [ ] Cài đặt → Chuông báo thức: mở bộ chọn của máy, có mục mặc định, không có mục "Im lặng", âm đang dùng được đánh dấu. Bấm Hủy thì giữ nguyên.
- [ ] Chọn một chuông hệ thống: tên đúng, kêu đúng âm đó, kể cả khi app tắt hẳn và sau khi khởi động lại máy.
- [ ] Chọn một file nhạc tự thêm vào bộ chọn (nếu máy cho thêm), trên Android 13 trở lên và Android 10 trở xuống: hoặc kêu đúng, hoặc app báo "Không dùng được âm này" và dùng chuông mặc định. Không trường hợp nào im lặng. Chọn xong rồi xóa file gốc: vẫn kêu (app giữ bản sao).
- [ ] Đặt chuông báo thức mặc định của máy là "Không có", rồi mở app và đặt lại lịch: kêu chuông kèm app, không im.
- [ ] Đổi chuông hoặc kiểu báo khi đang có lịch chờ và một lần Hoãn: tất cả kêu theo cài đặt mới, giờ Hoãn giữ nguyên.
- [ ] "Chỉ chuông": không rung (kiểm cả rung do thông báo). "Chuông và rung": có cả hai.
- [ ] "Chỉ rung": rung liên tục tới khi bấm Xong / Hoãn, không có tiếng, không đọc to, màn không ghi "Đang đọc"; âm lượng báo thức của máy không đổi trước, trong và sau khi kêu. Thử cả khi khóa màn hình, app tắt hẳn, máy để im lặng, Không làm phiền, và đang phát nhạc (gói vẫn xin audio focus nên nhạc có thể bị nhỏ lại). Máy Xiaomi / Oppo: rung vẫn chạy.
- [ ] Đăng xuất rồi đăng nhập lại, tắt mở app: chuông và kiểu báo còn nguyên.

### Khởi động lại máy

- [ ] Khởi động lại và **chưa mở khóa** tới quá giờ hẹn: dự kiến **không kêu gì** (gói `alarm` chỉ đặt lại sau `BOOT_COMPLETED`, tức sau lần mở khóa đầu tiên, và dữ liệu của nó nằm trong vùng mã hóa theo mật khẩu). Mở khóa trong vòng 15 phút thì kêu muộn (Android 15 có thể trễ thêm khoảng 30 giây), đúng chuông đã chọn.

- [ ] Khởi động lại trước giờ hẹn, không mở app: vẫn kêu.
- [ ] Bật máy lên trễ không quá 15 phút so với giờ hẹn: vẫn kêu.
- [ ] Bật máy lên trễ **hơn 15 phút**: không kêu (giới hạn đã biết); mở app thì có thông báo "Bạn đã lỡ: …", không chuông. Với lịch lặp, kiểm lần sau được đặt lại sau khi mở app.

### Màn khóa, receiver, log

- [ ] Cài máy "ẩn nội dung nhạy cảm" trên màn khóa: thông báo lỡ hẹn và tóm tắt sáng không lộ tên lịch. Thông báo của chuông đang kêu dự kiến **vẫn lộ** tiêu đề và ghi chú: ghi lại thực tế.
- [ ] Lúc đang kêu, chạy `adb shell am broadcast -a com.gdelataillade.alarm.ACTION_STOP -n <package>/com.gdelataillade.alarm.alarm.AlarmReceiver --ei id <mã>` trên máy không root: phải bị từ chối, chuông vẫn kêu. Tốt hơn: thử thêm bằng một app thử khác. Kiểm sau khi khóa receiver, chuông, Xong, Hoãn, vuốt thông báo vẫn chạy.
- [ ] Sau khởi động lại, xem `adb logcat` với tag `BootReceiver`: ghi lại tiêu đề, ghi chú có bị in không.

### Tóm tắt sáng

- [ ] Đặt giờ tóm tắt sau 2 phút, tắt app hẳn: có thông báo liệt kê việc hôm nay; chạm vào mở màn danh sách, không đọc to (thử cả khi app đang tắt hẳn).
- [ ] Nghiêng ngang điện thoại ở vài màn: app vẫn đứng dọc.
- [ ] Khởi động lại máy trước giờ tóm tắt, không mở app: thông báo vẫn hiện.
- [ ] Đổi giờ hoặc tắt tóm tắt: không còn thông báo ở giờ cũ.
- [ ] Tắt máy nhiều ngày qua vài giờ tóm tắt rồi bật lại, không mở app: thông báo cũ không bắn dồn một lượt.

### Đăng xuất, xóa tài khoản, hết phiên

- [ ] Đăng xuất, cả lúc đang có chuông kêu: không còn báo thức nào kêu, thông báo bị xóa, kể cả tóm tắt đã hẹn; đăng nhập lại được chọn tài khoản Google.
- [ ] Xóa tài khoản lúc tắt mạng: báo lỗi, lịch và báo thức còn nguyên. Mở mạng xóa lại: máy sạch, về màn đăng nhập, dữ liệu trong Supabase mất hết.
- [ ] Hết phiên (xóa dòng trong `user_sessions` rồi chờ access token hết hạn): màn đăng nhập báo hết phiên, báo thức đã đặt vẫn kêu, kể cả sau khi tắt mở app; Xong / Hoãn chạy, lịch lặp được đặt lần kế tiếp.
- [ ] Sau khi hết phiên, đăng nhập lại đúng tài khoản: nút Xong bấm lúc hết phiên được gửi lên server. Đăng nhập tài khoản khác: không còn lịch, báo thức của người trước.

## Bước 10. Railway

Tạo service:

- [ ] Railway, New Project, Deploy from GitHub repo, chọn repo và nhánh muốn deploy.
- [ ] Service, Settings, **Root Directory** = `backend`.
- [ ] File `backend/railway.json` không tự đi theo Root Directory: ở ô Railway Config File điền `/backend/railway.json`.
- [ ] Kiểm trong Settings: Start Command = `node --import ./register.js src/server.js`, Healthcheck Path = `/api/health`. Không nhận từ file thì điền tay.
- [ ] Đặt biến ở bước 6 trong tab Variables, deploy.
- [ ] Settings, Networking, Generate Domain. `https://<tên-miền>/api/health` phải trả `{"success":true,"data":{"status":"ok"},"message":"OK"}`.
- [ ] Thử đăng nhập, tải danh sách và một lệnh AI trên bản deploy.
- [ ] Kiểm giới hạn tần suất thấy đúng IP người dùng (code đặt `trust proxy 1`).
- [ ] Cố ý gây một lỗi database và xem log: dự kiến log chỉ ghi `Server error: undefined` (xem `docs/security/threatModel.md`, R2).

Ghi chú: `railway.json` khai `builder: RAILPACK`, **chưa deploy thử**. Theo tài liệu Railway xem ngày 2026-11-28 (https://docs.railway.com/reference/config-as-code), `RAILPACK` và `DOCKERFILE` là giá trị hợp lệ, và config-as-code đã bị đánh dấu ngừng dùng (chỉ hỗ trợ service cũ tới 2027-01-01). Nếu Railway báo lỗi hoặc bỏ qua file thì cấu hình trong dashboard.

`shared/recurrenceCases.json` nằm ngoài `backend/` nên không có trong bản deploy. Chỉ test đọc nó, `backend/src/` không dùng.

## Bước 11. Font (tùy chọn)

App đang dùng font hệ thống (`fontFamily = null`). Muốn nhúng Be Vietnam Pro (sửa code, làm trên nhánh riêng):

1. Tải từ Google Fonts (giấy phép OFL), lấy 3 file Regular, SemiBold, Bold, bỏ vào `mobile/assets/fonts/` kèm `OFL.txt`.
2. Khai trong `mobile/pubspec.yaml`, dưới khóa `flutter:`:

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

## Bước 12. Chính sách quyền riêng tư và trang xóa tài khoản

- [ ] Đọc `docs/privacy.md`, điền mọi chỗ `[CẦN ĐIỀN]` (tên, liên hệ, ngày hiệu lực, điều khoản Gemini, vùng máy chủ, thời gian giữ log và sao lưu, độ tuổi).
- [ ] Đăng thành trang công khai (spec gợi ý GitHub Pages). Repo đang để riêng tư thì cần nơi đăng khác hoặc gói GitHub hỗ trợ.
- [ ] Làm trang hướng dẫn xóa tài khoản cho người không còn app. **Trang này chưa có.**
- [ ] Build app với `--dart-define=PRIVACY_POLICY_URL=https://...` để Cài đặt hiện địa chỉ và nút sao chép. Hiện địa chỉ chưa bấm mở được, dòng ở màn đăng nhập cũng vậy (`backlog.md`). Xem Google có yêu cầu liên kết bấm được trong app không trước khi nộp.
- [ ] Đối chiếu tóm tắt trong app (`mobile/lib/screens/settings/constants/privacy.dart`) với trang công khai. Câu "xóa tài khoản sẽ xóa toàn bộ dữ liệu" rộng hơn thực tế đối với log, bản sao lưu và dữ liệu đã gửi Google.

## Bước 13. Ký bản release

**Hiện `build.gradle.kts` ký release bằng khóa debug. Không phát hành bản này.**

- [ ] Tạo khóa upload (`keytool`), lưu `*.jks` và mật khẩu ở nơi an toàn, có bản dự phòng. Không commit `key.properties`, `*.jks` (đã nằm trong `.gitignore`).
- [ ] Giao task sửa code: đọc `key.properties` và thêm `signingConfig` release trong `mobile/android/app/build.gradle.kts`.
- [ ] Bật Play App Signing. Thêm SHA-1 của khóa upload và khóa ký của Play vào Google OAuth (bước 4).
- [ ] Tăng `version` trong `mobile/pubspec.yaml` mỗi lần tải lên.
- [ ] Build. Thiếu `API_BASE_URL` hoặc URL không phải `https://` thì app ném lỗi ngay lúc khởi động.

```bash
cd mobile
flutter build appbundle --release --dart-define=API_BASE_URL=https://<ten-service>.up.railway.app/api \
  --dart-define=GOOGLE_SERVER_CLIENT_ID=<web-client-id>.apps.googleusercontent.com \
  --dart-define=PRIVACY_POLICY_URL=https://<trang-chinh-sach>
```

- [ ] Thử lại bước 9 trên **bản release** (khác bản debug).

## Bước 14. Play Console

- [ ] Tạo tài khoản nhà phát triển (spec ghi phí 25 USD một lần), tạo app với package id đã chốt, target SDK đạt yêu cầu hiện hành.
- [ ] **Báo thức chính xác (`USE_EXACT_ALARM`)**: khai đây là app báo thức / lịch nhắc. App cũng khai `SCHEDULE_EXACT_ALARM`.
- [ ] **Toàn màn hình (`USE_FULL_SCREEN_INTENT`)**: khai dùng cho báo thức.
- [ ] **Bỏ tối ưu pin (`REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`)**: Google hạn chế quyền này. Đọc chính sách hiện hành, chuẩn bị lý do (báo thức phải kêu đúng giờ). Không được chấp nhận thì cần task đổi cách xin quyền.
- [ ] **Dịch vụ nền loại `mediaPlayback`**: khai báo foreground service nếu Console yêu cầu (gói `alarm` dùng để phát chuông).
- [ ] **Micro**: chỉ dùng khi người dùng mở màn nói.
- [ ] Quyền `ACCESS_NOTIFICATION_POLICY` do gói `alarm` thêm: quyết định giữ hay gỡ, xem manifest đã gộp.
- [ ] Form **An toàn dữ liệu** khớp `docs/privacy.md`: email, tên, ảnh, mã người dùng, nội dung lịch, câu nói dạng chữ gửi Gemini, IP và log. Xét cả việc dịch vụ nhận giọng nói của máy có thể nhận âm thanh.
- [ ] Điền URL chính sách quyền riêng tư và URL xóa tài khoản.
- [ ] Phân loại nội dung, đối tượng, ảnh chụp màn hình, mô tả; cung cấp cách đăng nhập cho người duyệt nếu Console yêu cầu.
- [ ] Tài khoản cá nhân mới: test kín với ít nhất 12 người trong 14 ngày trước khi phát hành công khai (theo spec, kiểm lại yêu cầu hiện hành).

## Bước 15. Chốt code

- [ ] Xử lý hoặc chấp nhận có ghi lại các rủi ro ở mục 9 của `docs/security/threatModel.md`.
- [ ] Mở PR `dev` vào `main`. Không tự merge khi chưa review.

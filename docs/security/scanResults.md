# Kết quả quét và kiểm tra

Ngày: 2026-11-28 · Mã nguồn: `dev` tại commit `0779b97` (chạy trên nhánh `docs/finalReview`, trước khi thêm tài liệu) · Windows 11, Node 24.11.1, Flutter 3.47.4 (Dart 3.13.3).

**Semgrep, Gitleaks và OSV-Scanner không được cài và không được chạy.** Phần quét bí mật bên dưới là `grep` theo mẫu tự viết, yếu hơn Gitleaks. Không có công cụ phân tích bảo mật tĩnh chuyên dụng. Gói Dart và thư viện Gradle **chưa được quét lỗ hổng**. Không có Android SDK nên không build APK và không xem được manifest đã gộp.

## Tóm tắt

| Mục | Kết quả |
|---|---|
| `npm audit --omit=dev` | Sạch: 0 lỗ hổng |
| `npm audit` (cả dev) | **Không sạch**: 2 mức moderate |
| `npm run lint` | Sạch |
| `npm run test:contract` | 241/241 qua, 0 skip |
| `flutter analyze` | Sạch: No issues found |
| `flutter test` | 741 test qua |
| `flutter pub outdated --no-up-to-date` | Có gói cũ (đây không phải kiểm tra lỗ hổng) |
| Test hook | 19/19 qua |
| Mẫu bí mật trong file tracked | Không thấy (không quét `.env*`) |
| Mẫu bí mật trong lịch sử git | Không thấy (không quét `.env*`) |
| Tên file nhạy cảm bị track | Chỉ `backend/.env.example` |
| Mẫu nguy hiểm | Backend không có kết quả; mobile 4 dòng, đã xem, đánh giá không phải lỗi |
| AndroidManifest | Có điểm cần lưu ý (mục 8) |

## 1. Backend: thư viện

Thư mục `backend/`, thư viện đã cài sẵn.

```bash
npm audit --omit=dev
```

```
found 0 vulnerabilities
```

Mã thoát 0.

```bash
npm audit
```

```
minimatch  7.0.0 - 11.0.0
Severity: moderate
minimatch has potential denial of service via globparts amplification - https://github.com/advisories/GHSA-g3hv-75wg-m249
fix available via `npm audit fix --force`
Will install nodemon@3.1.11, which is a breaking change
node_modules/nodemon/node_modules/minimatch
  nodemon  >=3.1.12
  Depends on vulnerable versions of minimatch
  node_modules/nodemon

2 moderate severity vulnerabilities
```

Mã thoát 1. Gói lỗi nằm dưới `nodemon`, là gói dev (không xuất hiện trong `npm audit --omit=dev`). Chưa sửa.

## 2. Backend: lint và test

```bash
npm run lint            # eslint src/ : không có lỗi, mã thoát 0
npm run test:contract   # tests 241, suites 40, pass 241, fail 0, skipped 0, mã thoát 0
```

Test dùng model giả và Gemini giả; `tests/setupEnv.js` đặt giá trị giả cho biến chưa có. Không gọi Supabase, Gemini, Google thật.

## 3. Mobile

Thư mục `mobile/`.

```bash
flutter analyze                        # No issues found!, mã thoát 0
flutter test                           # +741: All tests passed!, mã thoát 0
flutter pub outdated --no-up-to-date   # mã thoát 0
```

`flutter pub outdated` **không phải là kiểm tra lỗ hổng**, nó chỉ liệt kê bản mới hơn. `git status` sau khi chạy vẫn sạch.

| Gói | Đang dùng | Mới nhất |
|---|---|---|
| `go_router` (trực tiếp) | 17.5.0 | 18.1.4 (bản major, `pubspec.yaml` đang ghim `^17`) |
| `code_assets` | 1.2.1 | 2.2.0 |
| `equatable` | 2.1.0 | 3.0.0 |
| `hooks` | 2.0.2 | 2.2.0 |
| `material_color_utilities` | 0.13.0 | 0.13.1 |
| `meta` | 1.18.3 | 1.19.0 |
| `objective_c` | 9.5.0 | 9.6.4 |
| `petitparser` | 7.0.2 | 7.1.0 |
| `record_use` | 0.6.0 | 1.1.1 |
| `shared_preferences_foundation` | 2.5.7 | 2.6.2 |
| `test_api` | 0.7.12 | 0.7.15 |
| `vector_math` | 2.4.0 | 2.4.4 |
| `xml` | 7.0.1 | 7.1.0 |

Gói dev trực tiếp đều mới nhất. `flutter build apk --debug`: **không chạy** (không có Android SDK).

## 4. Test hook

Ở gốc repo.

```bash
node --test .claude/hooks/tests/*.test.mjs   # tests 19, pass 19, fail 0, mã thoát 0
```

## 5. Quét bí mật (grep theo mẫu)

Chạy ở gốc repo bằng Git Bash. Chỉ in tên file hoặc commit, không in giá trị. Mọi đường dẫn khớp `**/.env*` bị loại, **kể cả `backend/.env.example`**: file đó không được mở và không được quét. Chủ dự án tự xem lại rằng nó chỉ có giá trị mẫu.

File mẫu `secretRe.txt` (đặt ngoài repo, `$S` là thư mục chứa nó):

```
AIza[0-9A-Za-z_-]{35}
eyJ[A-Za-z0-9_-]{10,}\.eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}
-----BEGIN [A-Z ]*PRIVATE KEY-----
sb_secret_[A-Za-z0-9_-]{10,}
GOCSPX-[A-Za-z0-9_-]{20,}
ya29\.[A-Za-z0-9_-]{20,}
gh[pousr]_[A-Za-z0-9]{30,}
github_pat_[A-Za-z0-9_]{30,}
sk-[A-Za-z0-9_-]{20,}
AKIA[0-9A-Z]{16}
(SERVICE_ROLE_KEY|JWT_SECRET|GEMINI_API_KEY|CLIENT_SECRET)[[:space:]]*[=:][[:space:]]*['"]?[A-Za-z0-9_./+-]{20,}
postgres(ql)?://[^[:space:]:@/]+:[^[:space:]@/]+@
```

File tracked:

```bash
git grep -I -l -E -f "$S/secretRe.txt" -- . ':(exclude,glob)**/.env*'
```

Không in file nào (mã thoát 1 của `git grep` nghĩa là không khớp).

Lịch sử: 72 commit tới được từ mọi ref ở máy này; `-m` để xem cả diff của commit merge (89247 dòng patch).

```bash
git log -p -m --all --no-color --format='@@C %h' -- . ':(exclude,glob)**/.env*' \
 | awk 'FILENAME==ARGV[1]{p[++n]=$0;next} /^@@C /{c=$2;next} /^diff --git /{f=$3;next}
        /^[+-]/{for(i=1;i<=n;i++) if($0 ~ p[i]){print c" "f" (pattern "i")";break}}' "$S/secretRe.txt" - \
 | sort | uniq -c
```

Không có kết quả (bản không có `-m` cũng không có). Đã đối chứng: đưa vào hai dòng giả dạng khóa thì lệnh `awk` bắt được cả hai.

Giới hạn: không bắt được bí mật không theo các mẫu trên, nội dung file nhị phân, hay commit không còn ref ở máy này.

## 6. Tên file nhạy cảm

```bash
RE='(^|/)\.env($|\.)|key\.properties$|\.jks$|\.keystore$|google-services\.json$|\.pem$|\.p12$|service[-_]?account.*\.json$|local\.properties$'
git ls-files | grep -iE "$RE"
git log --all --diff-filter=A --name-only --format= | sort -u | grep -iE "$RE"
```

Cả hai chỉ ra `backend/.env.example`. `.gitignore` chặn `.env`, `.env.*` (trừ `.env.example`), `key.properties`, `*.jks`, `*.keystore`, `google-services.json`.

## 7. Mẫu nguy hiểm trong code

Backend:

```bash
grep -rnE "eval\(|new Function|child_process|exec(Sync)?\(|spawn\(|select\('\*'\)|select\(\"\*\"\)|dangerously|rejectUnauthorized|NODE_TLS|console\.(log|debug|info)|\.or\(|\.filter\(\`|innerHTML|Math\.random|md5|sha1\b|algorithms: \['none|jwt\.decode|cors\(\)|origin: *(true|'\*')" backend/src
grep -rn "process\.env" backend/src | grep -v "/configs/"
```

Cả hai không có kết quả.

Mobile:

```bash
grep -rnE "print\(|badCertificateCallback|allowBadCertificate|SecurityContext|http://|rawQuery|rawInsert|rawDelete|rawUpdate|execute\(|Process\.(run|start)|dart:mirrors|WebView|webview|LogInterceptor|SharedPreferences|Clipboard|launchUrl|debugPrint\(.*(token|idToken|title|text)|catch \(_\) \{\}" mobile/lib
```

| Kết quả (trong `mobile/lib/`) | Đánh giá |
|---|---|
| `core/auth_storage/auth_providers.dart:90` | Câu log có chữ "token", chỉ in mã lỗi |
| `core/local_db/sqflite_reminder_store.dart:62` | `execute` câu tạo bảng cố định |
| `screens/settings/widgets/privacy_tile.dart:51` | Sao chép địa chỉ trang chính sách |
| `services/api_client.dart:14` | `http://10.0.2.2` mặc định cho debug; release bắt buộc HTTPS (`services/api_base_url.dart`) |

Đã liệt kê 37 dòng `debugPrint(` trong `mobile/lib`: in câu cố định kèm mã lỗi hoặc kiểu lỗi. Quét này không bao gồm mã nguồn các gói (xem phát hiện log của gói `alarm` ở `threatModel.md`, I9).

## 8. AndroidManifest

```bash
grep -nE 'uses-permission|android:exported|android:name="|allowBackup|usesCleartext|networkSecurity' mobile/android/app/src/*/AndroidManifest.xml
grep -rn "usesCleartextTraffic\|networkSecurityConfig" mobile/android    # không có kết quả
```

Quyền app khai (bản main): `INTERNET`, `USE_EXACT_ALARM`, `SCHEDULE_EXACT_ALARM`, `USE_FULL_SCREEN_INTENT`, `RECEIVE_BOOT_COMPLETED`, `POST_NOTIFICATIONS`, `WAKE_LOCK`, `VIBRATE`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_MEDIA_PLAYBACK`, `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`, `RECORD_AUDIO`. `READ_EXTERNAL_STORAGE` bị gỡ bằng `tools:node="remove"`. Bản debug và profile chỉ thêm `INTERNET`.

| Thành phần khai trong app | `exported` |
|---|---|
| `MainActivity` (launcher) | true |
| `AlarmReceiver` (gói `alarm`, ghi đè) | false |
| `ScheduledNotificationReceiver` | false |
| `ScheduledNotificationBootReceiver` | false |

`allowBackup="false"`.

Đọc thêm manifest nguồn của gói trong pub cache: gói `alarm` 5.15.0 khai `BootReceiver` `exported="true"` (app không ghi đè), `AlarmService` `exported="false"`, và quyền `ACCESS_NOTIFICATION_POLICY` (app không khai, không gỡ). Chưa build nên chưa có manifest đã gộp cuối cùng; thư viện Gradle kéo theo có thể thêm thành phần khác.

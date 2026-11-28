---
name: verify
description: Chạy cổng kiểm tra trước khi báo xong hoặc tạo PR ở SayRemind — lint, test theo phần đã đổi (backend, mobile, hook), quét quy ước, đối chiếu checklist CLAUDE.md 1.2, rồi in báo cáo PASS/FAIL. Dùng sau khi hoàn thành một phần việc, trước commit/PR, hoặc khi người dùng gõ /verify.
---

# Verify — cổng kiểm tra SayRemind

**Bằng chứng trước khẳng định:** chỉ ghi PASS khi đã chạy lệnh và thấy kết quả.

## 1. Xác định phạm vi

```bash
git status --short
git diff --name-only HEAD
```
Ghi lại: có đổi `backend/`? `mobile/`? migration? `.claude/hooks/`? Thư mục nào chưa tồn tại (ví dụ `mobile/` chưa tạo) thì bỏ qua phần đó, ghi "— chưa có".

Thiếu phụ thuộc: `backend/node_modules` → `npm install` trong `backend/`; `mobile/.dart_tool` → `flutter pub get` trong `mobile/`.

## 2. Chạy theo phần đã đổi (chạy song song khi độc lập)

| Đổi ở | Lệnh (trong thư mục tương ứng) |
|---|---|
| `backend/` | `npm run lint` · `npm run test:contract` |
| `mobile/` | `flutter analyze` · `flutter test` |
| `.claude/hooks/` | `node --test .claude/hooks/tests/*.test.mjs` (ở gốc repo) |

Không rõ đổi gì → chạy hết các phần có thư mục. `npm run test:aiPrompts` chạy tay, không đưa vào verify (cần khóa Gemini thật).

Lỗi → sửa nguyên nhân rồi chạy lại, tối đa 3 lần thử theo 3 giả thuyết khác nhau (CLAUDE.md 0.4); quá thì ghi `docs/blockers.md`. **Không** nới luật lint/analyze, không `--no-verify`, không xóa/skip test để cho qua.

## 3. Quét quy ước file đã đổi

Hook Stop `stopGate` sẽ quét khi kết thúc, nhưng chạy chủ động để thấy sớm:
```bash
git diff --name-only HEAD | grep -E '^(backend/src|mobile/lib)/'
```
Đối chiếu với `.claude/hooks/lib/conventions.mjs` (hook PostToolUse đã báo khi sửa — xác nhận không còn tồn).

## 4. Checklist CLAUDE.md 1.2 (tự trả lời, có dẫn chứng)

- [ ] Việc nằm trong mục 0.1, đúng task, không đụng file ngoài task
- [ ] Số dòng không vượt ngưỡng (controller 100 · service BE 200 · model 250 · screen/widget 200 · provider 150 · service mobile 200)
- [ ] BE route mới có `auth` (Bearer); model lọc `user_id`; không `SELECT *`; không N+1; service mới có contract test
- [ ] BE lỗi: `new AppError(nhom.MA)` từ `constants/errors.js`; `process.env` chỉ trong `configs/`
- [ ] Mobile: helper mới có `_test.dart`; màn có dữ liệu đủ 4 trạng thái (skeleton · rỗng · lỗi có "Thử lại" · có dữ liệu); không màu / route gõ tay
- [ ] Không còn `console.log` / `print`, import thừa, code bị comment
- [ ] Giao diện chưa kiểm trên máy/emulator → ghi "chưa kiểm", không làm tròn

## 5. Báo cáo

```
## Verify — PASS | FAIL
| Bước | Kết quả |
|---|---|
| backend lint | 0 lỗi / n lỗi / — không đổi |
| backend test:contract | 42/42 / … |
| mobile analyze | 0 issue / … |
| mobile test | … |
| hook test | … |
| Quy ước | đạt / liệt kê vi phạm |
| Checklist | đạt / mục chưa kiểm được |
Việc còn lại: …
```
FAIL hoặc mục chưa kiểm phải nói thẳng, không làm tròn thành PASS.

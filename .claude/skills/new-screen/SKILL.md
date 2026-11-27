---
name: new-screen
description: Thêm màn hình mobile SayRemind đúng khung (mobile/lib/screens/<man_hinh>/ gồm widgets/ providers/ helpers/ constants/), dữ liệu qua provider Riverpod + services/, đăng ký Routes + router.dart, đủ 4 trạng thái skeleton/rỗng/lỗi/dữ liệu, theo CLAUDE.md mục 5. Dùng khi người dùng muốn thêm màn hình hoặc gõ /new-screen <tên>.
argument-hint: "<man_hinh> — mô tả"
---

# Màn hình mới — SayRemind

Đọc `CLAUDE.md` mục 0 (có thuộc v1 không?) và mục 5. Việc không thuộc 0.1 → dừng, ghi `docs/backlog.md`.

## 0. Làm rõ (hỏi nếu `$ARGUMENTS` chưa nói)
- Màn hiển thị dữ liệu gì, từ endpoint nào (đã có chưa? chưa có → `/new-endpoint` trước)?
- Đường dẫn và tham số (id…)?
- Hành động chính duy nhất của màn là gì?

## 1. Khung thư mục

```
mobile/lib/screens/<man_hinh>/
  <man_hinh>_screen.dart     chỉ ghép widget
  widgets/                   mỗi widget một file
  providers/                 FutureProvider / AsyncNotifier gọi services/
  helpers/                   hàm thuần (tính toán, định dạng)
  constants/                 hằng chỉ màn này dùng
mobile/test/screens/<man_hinh>/   gương cấu trúc trên
```
Chỉ tạo thư mục nào có file thật.

## 2. Thứ tự viết (test trước)

1. **helper** `helpers/<ten>.dart` + test `mobile/test/screens/<man_hinh>/helpers/<ten>_test.dart` (đúng, biên, sai). Chạy `flutter test` thấy đỏ rồi mới code. Helper mới thiếu `_test.dart` thì Stop hook chặn.
2. **service** (nếu chưa có) `services/<nhom>_service.dart`: dùng `api_client.dart` (dio), trả model/map đã kiểu hóa. Chỉ `services/` được import `package:dio`. Tối đa 200 dòng.
3. **provider** `providers/<ten>_provider.dart`: `FutureProvider` hoặc `AsyncNotifier` gọi service. Tối đa 150 dòng. Test provider bằng service giả (override).
4. **widget** `widgets/…`: chỉ hiển thị. Màu / cỡ chữ / khoảng cách lấy từ `theme/` (`AppColors`, `AppText`, `AppSizes`); không `Color(0x…)`, không `Colors.xxx`. Vùng chạm ≥ 48dp. Tối đa 200 dòng/file.
5. **screen** `<man_hinh>_screen.dart`: ghép widget, không gọi service. Dùng `ref.watch(provider)` rồi `.when(...)` cho **đủ 4 trạng thái**:
   - đang tải → skeleton (không spinner trơn),
   - rỗng → câu giải thích + hành động tiếp theo,
   - lỗi → thông báo + nút "Thử lại" (`ref.invalidate`),
   - có dữ liệu.
   Test widget cho 4 trạng thái.
6. **điều hướng**: thêm hằng/hàm vào `constants/routes.dart` (`Routes`), thêm `GoRoute` trong `router.dart` dùng `Routes.x`. Chuyển màn bằng `context.go(Routes.x)` / `context.push(Routes.x)`, không gõ chuỗi `'/…'`.

## 3. Ràng buộc
- Không `print(`, không `catch` rỗng, không code bị comment, không `!` ép null khi chưa kiểm.
- Sau `await` dùng `context` phải kiểm `mounted`.
- Mặc định mọi thứ ở lại thư mục màn; chuyển ra `core/` / `constants/` khi ≥ 2 màn dùng.
- Mỗi màn 1 nút chính; chuyển động 150–250ms; không emoji trang trí, không gradient.

## 4. Kết thúc
Chạy `/verify` (`flutter analyze` + `flutter test`). Báo lại: file đã tạo, đường dẫn đã đăng ký, test đã thêm, trạng thái nào chưa kiểm bằng mắt trên máy.

# Tiến độ — điểm dừng 2026-11-28 (tạm dừng vì sắp hết giới hạn sử dụng)

## Đã xong, đã merge vào `dev`
- Task 0 (harness), 1–8 (backend + tài liệu API), D (thiết kế).
- Backend: 241/241 test, lint 0 lỗi, `npm audit --omit=dev` 0 lỗ hổng (đo sau Task 7).

## Dở dang
- **Task 9 (khung Flutter):** code xong, commit `360ac34` trên `feat/mobileBase` (đã push), **chưa review, chưa merge**.
  Người làm báo: `flutter analyze` 0 issue, `flutter test` 33/33. Chưa ai kiểm lại. Agent review bị dừng giữa chừng.

## Việc tiếp theo (đúng thứ tự)
1. Review Task 9 (đúng yêu cầu + threat modeling + scanning) → sửa → merge `--no-ff` vào `dev`.
2. Task 10–16 (Flutter) theo `docs/superpowers/plans/2026-11-28-sayremind.md`.
3. Task 17: `docs/security/` (threat model toàn hệ thống + quét lại backend và mobile), `docs/privacy.md`, README, setupGuide, mở PR `dev → main` (**không tự merge**).

## Ghi nhớ khi làm tiếp
- `main` là nhánh mặc định trên GitHub, giữ nguyên ở commit khởi tạo `f9e1bcf`. Mỗi tính năng merge vào `dev`.
- Người điều phối là người duyệt cuối và báo cáo kết quả review, gồm 2 lớp bảo mật.
- Backend và Flutter có thể chạy song song bằng `git worktree`.
- Flutter: `go_router` ghim ^17; `alarm` 5.15.0 (đọc lại source trước Task 13); `google_sign_in` 7.x; `flutter_local_notifications` 23.x. `/alarm/:id` miễn redirect đăng nhập, nên đăng xuất phải hủy báo thức (Task 13, 16).
- Chốt ở Task 11: server trả `ACCESS_TOKEN_INVALID`/`MISSING` thì app phải đăng xuất, tránh kẹt trạng thái đăng nhập.
- Chưa làm được trong đợt này: migration trên Supabase thật, `test:aiPrompts`, build APK (chưa có Android SDK), deploy Railway.

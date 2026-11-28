| `alarmOutline` | `#A1A1AA` | viền nút Hoãn | trang trí || `alarmInkMuted` | `#52525B` | chữ phụ màn báo thức | 7.7:1 trên alarmBg || `alarmSurface` | `#E6F4F2` | vòng tròn chuông (biểu tượng màu brand) | — || `alarmBg` | `#FFFFFF` | nền màn báo thức | — || `skeleton` | `#EEEEF0` | khung chờ tải | — || `scrim` | `#18181B` mờ 40% (`0x6618181B` | nền mờ sau hộp thoại | — || `brandSoft` | `#E6F4F2` | nền thẻ "việc kế tiếp", chip đang chọn | — || `brandStrong` | `#115E59` | chữ trên `brandSoft`, nhấn | 6.7:1 trên brandSoft || `brand` | `#0F766E` | nút chính, nút mic, liên kết | chữ trắng 5.5:1 || `inkMuted` | `#52525B` | chữ phụ, nhãn | 7.7:1 trên surface, 7.4:1 trên background || `ink` | `#18181B` | chữ chính | 17.7:1 trên surface || `line` | `#E4E4E7` | viền, đường kẻ | trang trí || `background` | `#FAFAFA` | nền màn | — |# Design system SayRemind
| `backdrop` | `#E4E4E7` | nền sau thẻ xác nhận giọng nói | — |

Nguồn hình: canvas Claude Design (xem `README.md`). File này là bản chuẩn để dựng `mobile/lib/theme/`. Widget chỉ dùng token ở đây, không viết mã màu.

## Tính cách

Bình tĩnh, rõ, chữ to. Người dùng hay quên và thường mở app lúc vội: mỗi màn chỉ một hành động chính, giờ luôn là thứ nổi nhất. Một màu nhấn (xanh ngọc đậm), nền sáng trung tính. Toàn app dùng nền sáng, kể cả màn báo thức: giờ cỡ lớn và vòng chuông làm nó khác các màn còn lại. (Đổi ngày 2026-11-28 theo yêu cầu chủ dự án; canvas thiết kế vẫn là bảng màu cũ.)

## Màu — `theme/app_colors.dart`

| Token | Mã | Dùng cho | Tương phản |
|---|---|---|---|
| `background` | `#F6F6F3` | nền màn | — |
| `surface` | `#FFFFFF` | thẻ, ô nhập, sheet | — |
| `line` | `#E4E4DF` | viền, đường kẻ | trang trí |
| `ink` | `#17181C` | chữ chính | 17.7:1 trên surface |
| `inkMuted` | `#565B66` | chữ phụ, nhãn | 6.8:1 trên surface, 6.3:1 trên background |
| `brand` | `#3346D3` | nút chính, nút mic, liên kết | chữ trắng 7.1:1 |
| `brandStrong` | `#2535A8` | chữ trên `brandSoft`, nhấn | 8.4:1 trên brandSoft |
| `brandSoft` | `#EAEDFC` | nền thẻ "việc kế tiếp", chip đang chọn | — |
| `warning` | `#B54708` | thiếu quyền, AI lỗi | 5.4:1 trên surface |
| `warningSoft` | `#FEF3E6` | nền banner cảnh báo (chữ `#7A2E0B`, 8.6:1) | — |
| `danger` | `#B42318` | xóa, lỗi | chữ trắng 6.6:1 |
| `dangerSoft` | `#FDECEA` | nền banner lỗi (chữ `#7A1A12`, 9.3:1) | — |
| `success` | `#067647` | quyền đã bật | 5.7:1 trên surface |
| `successSoft` | `#E3F4EA` | nền biểu tượng đã bật | — |
| `scrim` | `#6B6D73` | nền mờ sau sheet / hộp thoại | — |
| `skeleton` | `#ECECE8` | khung chờ tải | — |
| `alarmBg` | `#12141A` | nền màn báo thức | — |
| `alarmSurface` | `#2A2F3D` | vòng tròn chuông | — |
| `alarmInkMuted` | `#B8BCC6` | chữ phụ màn báo thức | 9.7:1 trên alarmBg |
| `alarmOutline` | `#5A6070` | viền nút Hoãn | — |

Các cặp màu cần phân biệt (xong / chưa bật) khác nhau cả độ sáng lẫn biểu tượng (dấu tích / dấu chấm than), không chỉ khác sắc.

## Chữ — `theme/app_text.dart`

Font **Be Vietnam Pro** (gói `google_fonts` hoặc nhúng file vào `assets/fonts/`; ưu tiên nhúng để chạy offline).

| Token | Cỡ (sp) | Đậm | Dùng cho |
|---|---|---|---|
| `alarmTime` | 72 | 600 | giờ trên màn báo thức |
| `hero` | 34 | 700 | tiêu đề đăng nhập, tiêu đề báo thức |
| `display` | 26 | 700 | tiêu đề màn chính |
| `listening` | 28 | 600 | chữ đang nghe |
| `title` | 20 | 700 | tiêu đề màn phụ, hộp thoại |
| `time` | 18 | 700 | giờ trong thẻ lịch |
| `bodyStrong` | 15 | 600 | tên lịch |
| `body` | 15 | 400 | nội dung |
| `button` | 16 | 600 | chữ nút |
| `caption` | 13 | 400 | chữ phụ |
| `label` | 12 | 600 | nhãn ô nhập |
| `overline` | 12 | 600, viết hoa, giãn 0.6 | tiêu đề nhóm "HÔM NAY" |

## Kích thước — `theme/app_sizes.dart`

- Khoảng cách: `s4 s8 s12 s16 s20 s24 s32`. Lề màn 20.
- Bo góc: `rButton 12`, `rCard 16`, `rSheet 24`, `rPill 999`.
- Chiều cao: ô nhập 52, nút 52 (trong sheet) / 56 (cuối màn), nút mic 64, nút báo thức 64, nút tròn 48.
- Vùng chạm tối thiểu 48.
- Chuyển động 150–250ms; tắt khi `MediaQuery.disableAnimations`.
- Nội dung xuất hiện bằng `SlideIn` (trượt lên 24 và hiện dần, các phần kế nhau trễ 40ms, tối đa 6 bậc). Màn mới dùng `SlideUpPageTransitionsBuilder`. Màn báo thức không dùng `SlideIn` cho nút để bấm được ngay.
- Icon: bộ Lucide (`lucide_icons_flutter`), chỉ lấy qua `theme/app_icons.dart`; widget không gọi `Icons.` hay `LucideIcons.`.

## Thành phần

| Thành phần | Mô tả | Màn dùng |
|---|---|---|
| `ReminderCard` | giờ (time) + ngày (caption) bên trái rộng 64 (đủ cho "T2 30/11" cỡ 13), tên (bodyStrong) + kiểu lặp (caption) | Danh sách, Tóm tắt |
| `NextUpBanner` | nền brandSoft, "Việc kế tiếp · còn …" | Danh sách |
| `MicButton` | viên thuốc cao 64, nền brand, icon mic + "Nhấn và nói" | Danh sách, Rỗng, Tóm tắt |
| `ConfirmSheet` | hộp giữa màn hình, bo 24, rộng tối đa 480, dòng "Bạn nói: …", nội dung theo action, 2 nút (phụ 1 : chính 2) | Tạo, Sửa |
| `DiffTable` | bảng 3 cột nhãn / hiện tại / sau khi sửa | Sửa |
| `DangerDialog` | biểu tượng thùng rác, tên + giờ, nút Xóa màu danger | Xóa |
| `RepeatPicker` | 4 lựa chọn một lần / ngày / tuần / tháng, chip hoặc lưới 2×2 | Tạo, Form |
| `StatusBanner` | warning hoặc danger, biểu tượng + chữ + nút tùy chọn | Form, Lỗi danh sách |
| `SkeletonCard` | khung chờ cùng kích thước ReminderCard | Đang tải |
| `PermissionRow` | biểu tượng trạng thái + tên + lý do + nút Bật | Kiểm tra báo thức |
| `StepProgress` | 5 vạch tiến trình | Hướng dẫn quyền |
| `AlarmPrefsSection` | thẻ 2 dòng: "Chuông báo thức" (tên âm đang dùng) và "Kiểu báo", cách nhau bằng đường kẻ; đang tải dùng `SkeletonCard`, lỗi dùng `StatusBanner` | Cài đặt |
| `AlarmStyleDialog` | hộp giữa màn hình, rộng tối đa 480: 3 dòng chọn một (đang chọn nền brandSoft, nút tròn đã chấm) + "Đóng"; chạm là chọn | Cài đặt |

Kiểu "Chỉ rung": màn báo thức không hiện dòng "Đang đọc" và máy không đọc to. Chọn chuông dùng bộ chọn chuông của Android, app không vẽ màn riêng.

## Danh sách màn

| # | Màn | Route | Artboard |
|---|---|---|---|
| 1 | Đăng nhập | `/login` | Login |
| 2 | Hướng dẫn quyền (5 bước) | `/permissions` | Permissions |
| 3 | Danh sách lịch: có dữ liệu / rỗng / lỗi / đang tải | `/` | Main, ListEmpty, ListError |
| 4 | Đang nghe | `/voice` | Listening |
| 5 | Thẻ xác nhận: tạo / sửa / xóa (+ trả lời đọc to) | hộp giữa trên `/voice` | ConfirmCreate, ConfirmUpdate, ConfirmDelete |
| 6 | Form tạo / sửa tay | `/reminder/new`, `/reminder/:id` | Form |
| 7 | Báo thức toàn màn hình | `/alarm/:id` | Alarm |
| 8 | Tóm tắt buổi sáng | `/summary` | Summary |
| 9 | Cài đặt | `/settings` | Settings |
| 10 | Kiểm tra báo thức | `/settings/alarm-check` | AlarmCheck |

# Design system SayRemind

Nguồn hình: bản mẫu giao diện mới được duyệt ngày 2026-11-28 (canvas Claude Design trong `README.md` còn bảng màu trước đó). File này là bản chuẩn để dựng `mobile/lib/theme/`. Widget chỉ dùng token ở đây, không viết mã màu.

## Tính cách

Bình tĩnh, rõ, chữ to. Người dùng hay quên và thường mở app lúc vội: mỗi màn chỉ một hành động chính, giờ luôn là thứ nổi nhất. Một màu nhấn (xanh dương `#1D4ED8`), nền sáng trung tính. Toàn app dùng nền sáng, kể cả màn báo thức: giờ cỡ lớn và vòng chuông làm nó khác các màn còn lại. (Đổi ngày 2026-11-28 theo yêu cầu chủ dự án; canvas thiết kế vẫn là bảng màu cũ.)

## Màu — `theme/app_palette.dart`

Có hai bảng, người dùng chọn trong Cài đặt → Màu giao diện: **Xanh** (mặc định, bảng dưới) và **Đỏ** (mục "Bảng đỏ"). Widget gọi `AppColors.x`, giá trị đổi theo bảng đang chọn.


| Token | Mã | Dùng cho | Tương phản |
|---|---|---|---|
| `background` | `#F5F7FA` | nền màn | — |
| `surface` | `#FFFFFF` | thẻ, ô nhập, hộp | — |
| `line` | `#E2E8F0` | viền ô nhập, ô cộng | trang trí |
| `lineStrong` | `#CBD5E1` | viền nút phụ nền trắng, chấm tiến trình chưa tới | trang trí |
| `headerLine` | `#E5E9F0` | đường dưới đầu trang | trang trí |
| `rowLine` | `#EEF2F7` | đường giữa các dòng cài đặt | trang trí |
| `chip` | `#F1F5F9` | chip chưa chọn, nút phụ trong hộp, bong bóng câu nói | — |
| `ink` | `#0F172A` | chữ chính | 17.9:1 trên surface |
| `inkSoft` | `#334155` | chữ trong khối chip, brandSoft | 10.4:1 trên surface |
| `inkMuted` | `#475569` | chữ phụ, nhãn | 7.6:1 trên surface, 7.1:1 trên background |
| `brand` | `#1D4ED8` | nút chính, nút nói, nền đăng nhập, liên kết | chữ trắng 6.7:1 |
| `brandStrong` | `#1E3A8A` | chữ trên `brandSoft` | 9.0:1 trên brandSoft |
| `brandSoft` | `#E8EFFF` | nút "Đánh dấu đã xong", ô giờ, chip đếm ngược | — |
| `brandRing` | `#C7D7FE` | vòng chuông | trang trí |
| `timelineLine` | `#DDE3EC` | vạch trục thời gian | trang trí |
| `timelineDot` | `#94A3B8` | chấm việc ngày sau | trang trí |
| `warning` | `#B54708` | thiếu quyền, AI lỗi, chấm số trên ảnh | 5.4:1 trên surface |
| `warningSoft` | `#FEF3E6` | nền thẻ cảnh báo | — |
| `warningInk` | `#7A2E0B` | chữ và nút trên `warningSoft` | 8.6:1 trên warningSoft |
| `danger` | `#B42318` | xóa, lỗi | chữ trắng 6.6:1 |
| `dangerSoft` | `#FDECEA` | nền banner lỗi | — |
| `dangerInk` | `#7A1A12` | chữ trên `dangerSoft` | 9.3:1 |
| `success` | `#067647` | quyền đã bật | 5.7:1 trên surface |
| `successSoft` | `#E3F4EA` | nền biểu tượng đã bật | — |
| `shadow` | `#0F172A mờ 10%` | bóng ô nổi | — |
| `scrim` | `#0F172A mờ 45%` | nền mờ sau hộp thoại | — |
| `backdrop` | `#8A94A8` | nền sau thẻ xác nhận giọng nói | — |
| `consentScrim` | `#0F2566 mờ 95%` | nền sau hộp "Vì sao cần đăng nhập?" | — |
| `skeleton` | `#E9EDF3` | khung chờ tải | — |
| `alarmBg` | `#EFF4FF` | nền màn báo thức | — |
| `alarmInkMuted` | `#475569` | chữ phụ màn báo thức | 6.9:1 trên alarmBg |
| `alarmOutline` | `#94A3B8` | viền nút Hoãn | trang trí |

Các cặp màu cần phân biệt (xong / chưa bật) khác nhau cả độ sáng lẫn biểu tượng (dấu tích / dấu chấm than), không chỉ khác sắc.

### Bảng đỏ

Chỉ đổi màu, không đổi hình dạng hay bố cục. Màu chính lấy theo yêu cầu chủ dự án (2026-11-29). Token không có ở đây thì giống bảng xanh.

| Token | Đỏ |
|---|---|
| `brand` · `brandStrong` · `brandSoft` · `brandRing` | `#CC2C2C` · `#8F1D1D` · `#FCEBEB` · `#F6C6C6` |
| `background` · `chip` · `skeleton` | `#F7F7F8` · `#F4F4F5` · `#ECECEF` |
| `line` · `lineStrong` · `headerLine` · `rowLine` · `timelineLine` | `#E4E4E7` · `#D4D4D8` · `#E7E7EA` · `#F0F0F2` · `#E4E4E7` |
| `ink` · `inkSoft` · `inkMuted` · `timelineDot` | `#1D1D1F` · `#3F3F46` · `#52525B` · `#A1A1AA` |
| `danger` | `#1D1D1F` (gần đen, để nút Xóa không lẫn với nút chính màu đỏ) |
| `alarmBg` · `alarmInkMuted` · `alarmOutline` | `#FDF2F2` · `#52525B` · `#A1A1AA` |
| `backdrop` · `consentScrim` | `#9A9AA3` · `#450E0E` (95%) |

Độ tương phản chữ của cả hai bảng được kiểm trong `mobile/test/theme/app_palette_test.dart`.

## Chữ — `theme/app_text.dart`

Font đích là **Be Vietnam Pro**; hiện app vẫn dùng font hệ thống vì chưa nhúng file. Khi nhúng: gói `google_fonts` hoặc nhúng file vào `assets/fonts/`; ưu tiên nhúng để chạy offline).

| Token | Cỡ (sp) | Đậm | Dùng cho |
|---|---|---|---|
| `alarmTime / alarmTimeCompact` | 62 / 48 | 700 | giờ màn báo thức (trong vòng / màn thấp) |
| `nextTime / nextTimeCompact` | 68 / 48 | 800 | giờ ô việc kế tiếp (bản gọn khi màn thấp hoặc có cảnh báo) |
| `cardTime` | 56 | 800 | giờ lớn trên thẻ xác nhận |
| `demoTime` | 36 | 800 | giờ trong hình minh họa |
| `loginTitle` | 32 | 800 | tiêu đề đăng nhập |
| `hero` | 30 | 700 | tiêu đề báo thức |
| `headline` | 28 | 700 | "Hôm nay", tiêu đề hướng dẫn |
| `listening` | 28 | 600 | chữ đang nghe |
| `display` | 26 | 700 | tiêu đề bước xin quyền |
| `screenTitle` | 22 | 700 | tiêu đề màn phụ |
| `title` | 20 | 700 | tiêu đề hộp thoại, tên việc kế tiếp |
| `time` | 18 | 700 | giờ trong thẻ lịch, tên trên thẻ chốt |
| `subtitle` | 17 | 600 | nút viên thuốc cao 60–64 |
| `button` | 16 | 600 | chữ nút |
| `bodyStrong` | 15 | 600 | tên lịch, dòng cài đặt |
| `body` | 15 | 400 | nội dung |
| `caption` | 13 | 400 | chữ phụ |
| `label` | 12 | 600 | nhãn |
| `badge` | 11 | 700 | số trên chấm cảnh báo |
| `overline` | 12 | 600, viết hoa, giãn 0.6 | tiêu đề nhóm trong Cài đặt |

## Kích thước — `theme/app_sizes.dart`

- Khoảng cách: `s4 s8 s12 s16 s20 s24 s32`. Lề màn 20.
- Bo góc: `rButton 14`, `rCard 16`, `rField 22` (ô nhập, thẻ nhỏ), `rPanel 28` (ô lớn, nhóm cài đặt), `rHero 36`, `rSheet 40` (hộp, thẻ xác nhận), `rPill 999`. Nút là viên thuốc.
- Chiều cao: ô nhập 52, nút 52 / 56, nút viên thuốc chính 60, nút nói 64, ô cộng 64, nút báo thức 68 (Xong) và 56 (Hoãn), nút tròn và ảnh đại diện 48.
- Vùng chạm tối thiểu 48.
- Chuyển động 150–250ms; tắt khi `MediaQuery.disableAnimations`.
- Nội dung xuất hiện bằng `SlideIn` (trượt lên 24 và hiện dần, các phần kế nhau trễ 40ms, tối đa 6 bậc). Màn mới dùng `SlideUpPageTransitionsBuilder`. Màn báo thức không dùng `SlideIn` cho nút để bấm được ngay.
- Icon: bộ Lucide (`lucide_icons_flutter`), chỉ lấy qua `theme/app_icons.dart`; widget không gọi `Icons.` hay `LucideIcons.`.

## Thành phần

| Thành phần | Mô tả | Màn dùng |
|---|---|---|
| `ListHeader` + `AvatarButton` | ngày, "Hôm nay", ảnh đại diện tròn (thay bánh răng) mở Cài đặt; chấm số khi thiếu quyền | Danh sách |
| `PermissionWarning` | thẻ cảnh báo + "Bật ngay"; chỉ khi thiếu quyền ảnh hưởng báo thức (không tính micro); không tắt được | Danh sách |
| `NextUpCard` | ô lớn việc kế tiếp: giờ rất lớn, đếm ngược; "Đánh dấu đã xong" chỉ cho lịch một lần | Danh sách |
| `TimelineTile` | trục thời gian: giờ, chấm, thẻ; nhóm "Còn lại hôm nay", "Đã lỡ", "Sắp tới"; việc kế tiếp không lặp lại bên dưới | Danh sách |
| `BottomActions` | ô cộng vuông bo góc canh phải ngay trên nút "Nhấn để nói" (màn thấp: đứng cạnh nhau) | Danh sách |
| `MicButton` | viên thuốc cao 64, nền brand | Danh sách |
| `UserAvatar` | ảnh Google tròn; dự phòng chữ cái đầu | Danh sách, Cài đặt |
| `AppLogo` | dấu hiệu "chuông có sóng âm" vẽ bằng `CustomPainter`, cạnh tên app. Cùng hình với icon launcher (`mipmap-anydpi*`, nền `#1D4ED8`) và icon thanh trạng thái `drawable/ic_stat_sayremind` (trắng trên nền trong, được giữ bởi `res/raw/keep.xml`) | Đăng nhập |
| `ConsentDialog` | giải thích vì sao cần đăng nhập, hiện trước khi gọi Google | Đăng nhập |
| `ConfirmSheet` | hộp giữa màn hình, bo 40, rộng tối đa 480: bong bóng "Bạn nói", nội dung, 2 nút (phụ 1 : chính 2) | Tạo, Sửa |
| `TimeTile` / `UpdateSummary` | ô giờ lớn chạm để chọn ngày giờ / giá trị cũ gạch ngang, giá trị mới cỡ lớn | Tạo / Sửa |
| `SheetActions` | hàng nút viên thuốc của hộp và thẻ | Thẻ, hộp xác nhận |
| `DeleteReminderDialog` | biểu tượng thùng rác, khối tên + giờ + kiểu lặp, nút Xóa màu danger | Xóa |
| `RepeatPicker` | 4 chip một lần / ngày / tuần / tháng, tự xuống dòng | Tạo, Form |
| `StatusBanner` | warning hoặc danger, biểu tượng + chữ + nút tùy chọn | Form, Lỗi danh sách |
| `SkeletonCard` | khung chờ cùng cỡ thẻ lịch | Đang tải |
| `PermissionRow` | biểu tượng trạng thái + tên + lý do + nút Bật | Kiểm tra báo thức |
| `StepProgress` | "Cấp quyền · n/5" và 5 chấm | Hướng dẫn quyền |
| `GuidePage` + `StylePickerCard` | 3 trang cách dùng; trang 3 đổi kiểu báo thật | Hướng dẫn |
| `SettingsGroup` / `SettingsRow` | thẻ trắng bo 28 gom các dòng | Cài đặt |
| `AlarmStyleDialog` | 3 dòng chọn một + "Đóng"; chạm là chọn | Cài đặt |

Giờ trên màn báo thức là giờ hiện tại, chạy theo đồng hồ, không phải giờ hẹn.

Kiểu "Chỉ rung": màn báo thức không hiện dòng "Đang đọc" và máy không đọc to. Chọn chuông dùng bộ chọn chuông của Android, app không vẽ màn riêng.

## Danh sách màn

| # | Màn | Route | Artboard |
|---|---|---|---|
| 1 | Đăng nhập | `/login` | Login |
| 2 | Hướng dẫn quyền (5 bước) | `/permissions` | Permission |
| 2b | Hướng dẫn cách dùng (3 trang) | `/guide` | Guide-list, Guide-voice, Guide-alarm |
| 3 | Danh sách lịch: có dữ liệu / rỗng / lỗi / đang tải | `/` | Main, ListEmpty, ListError |
| 4 | Đang nghe | `/voice` | Listening |
| 5 | Thẻ xác nhận: tạo / sửa / xóa (+ trả lời đọc to) | hộp giữa trên `/voice` | ConfirmCreate, ConfirmUpdate, ConfirmDelete |
| 6 | Form tạo / sửa tay | `/reminder/new`, `/reminder/:id` | Form |
| 7 | Báo thức toàn màn hình | `/alarm/:id` | Alarm |
| 8 | Cài đặt | `/settings` | Settings |
| 9 | Kiểm tra báo thức | `/settings/alarm-check` | AlarmCheck |

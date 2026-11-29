import 'package:flutter/painting.dart';

import 'app_palette.dart';

/// Token màu của bảng đang dùng. Giá trị nằm trong app_palette.dart.
///
/// Không phải hằng số vì người dùng đổi được màu lúc app đang chạy; nơi dùng
/// không được đặt trong biểu thức const.
abstract final class AppColors {
  static AppPalette _palette = AppPalette.blue;

  /// Chỉ gốc app gọi; gọi xong phải dựng lại cả cây widget.
  static void use(AppPalette palette) => _palette = palette;

  static Color get background => _palette.background;
  static Color get surface => _palette.surface;
  static Color get line => _palette.line;
  // Viền nút phụ nền trắng và chấm tiến trình chưa tới
  static Color get lineStrong => _palette.lineStrong;
  static Color get headerLine => _palette.headerLine;
  static Color get rowLine => _palette.rowLine;
  // Nền chip và nút phụ trong hộp
  static Color get chip => _palette.chip;
  static Color get ink => _palette.ink;
  static Color get inkSoft => _palette.inkSoft;
  static Color get inkMuted => _palette.inkMuted;

  static Color get brand => _palette.brand;
  static Color get brandStrong => _palette.brandStrong;
  static Color get brandSoft => _palette.brandSoft;
  static Color get brandRing => _palette.brandRing;

  static Color get timelineLine => _palette.timelineLine;
  static Color get timelineDot => _palette.timelineDot;

  static Color get warning => _palette.warning;
  static Color get warningSoft => _palette.warningSoft;
  static Color get warningInk => _palette.warningInk;

  static Color get danger => _palette.danger;
  static Color get dangerSoft => _palette.dangerSoft;
  static Color get dangerInk => _palette.dangerInk;

  static Color get success => _palette.success;
  static Color get successSoft => _palette.successSoft;

  static Color get shadow => _palette.shadow;
  // Mờ nhẹ để vẫn thấy màn phía sau hộp
  static Color get scrim => _palette.scrim;
  // Nền sau thẻ xác nhận: thẻ nằm trên một màn riêng nên cần màu đặc
  static Color get backdrop => _palette.backdrop;
  // Nền sau hộp giải thích đăng nhập
  static Color get consentScrim => _palette.consentScrim;
  static Color get skeleton => _palette.skeleton;

  static Color get alarmBg => _palette.alarmBg;
  static Color get alarmInkMuted => _palette.alarmInkMuted;
  static Color get alarmOutline => _palette.alarmOutline;
}

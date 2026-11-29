import 'package:flutter/painting.dart';

/// Giá trị màu của từng bảng, theo docs/design/designSystem.md. Cùng
/// app_colors.dart, đây là nơi duy nhất có mã màu.
class AppPalette {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.line,
    required this.lineStrong,
    required this.headerLine,
    required this.rowLine,
    required this.chip,
    required this.ink,
    required this.inkSoft,
    required this.inkMuted,
    required this.brand,
    required this.brandStrong,
    required this.brandSoft,
    required this.brandRing,
    required this.timelineLine,
    required this.timelineDot,
    required this.warning,
    required this.warningSoft,
    required this.warningInk,
    required this.danger,
    required this.dangerSoft,
    required this.dangerInk,
    required this.success,
    required this.successSoft,
    required this.shadow,
    required this.scrim,
    required this.backdrop,
    required this.consentScrim,
    required this.skeleton,
    required this.alarmBg,
    required this.alarmInkMuted,
    required this.alarmOutline,
  });

  final Color background;
  final Color surface;
  final Color line;
  final Color lineStrong;
  final Color headerLine;
  final Color rowLine;
  final Color chip;
  final Color ink;
  final Color inkSoft;
  final Color inkMuted;
  final Color brand;
  final Color brandStrong;
  final Color brandSoft;
  final Color brandRing;
  final Color timelineLine;
  final Color timelineDot;
  final Color warning;
  final Color warningSoft;
  final Color warningInk;
  final Color danger;
  final Color dangerSoft;
  final Color dangerInk;
  final Color success;
  final Color successSoft;
  final Color shadow;
  final Color scrim;
  final Color backdrop;
  final Color consentScrim;
  final Color skeleton;
  final Color alarmBg;
  final Color alarmInkMuted;
  final Color alarmOutline;

  static const blue = AppPalette(
    background: Color(0xFFF5F7FA),
    surface: Color(0xFFFFFFFF),
    line: Color(0xFFE2E8F0),
    lineStrong: Color(0xFFCBD5E1),
    headerLine: Color(0xFFE5E9F0),
    rowLine: Color(0xFFEEF2F7),
    chip: Color(0xFFF1F5F9),
    ink: Color(0xFF0F172A),
    inkSoft: Color(0xFF334155),
    inkMuted: Color(0xFF475569),
    brand: Color(0xFF1D4ED8),
    brandStrong: Color(0xFF1E3A8A),
    brandSoft: Color(0xFFE8EFFF),
    brandRing: Color(0xFFC7D7FE),
    timelineLine: Color(0xFFDDE3EC),
    timelineDot: Color(0xFF94A3B8),
    warning: Color(0xFFB54708),
    warningSoft: Color(0xFFFEF3E6),
    warningInk: Color(0xFF7A2E0B),
    danger: Color(0xFFB42318),
    dangerSoft: Color(0xFFFDECEA),
    dangerInk: Color(0xFF7A1A12),
    success: Color(0xFF067647),
    successSoft: Color(0xFFE3F4EA),
    shadow: Color(0x1A0F172A),
    scrim: Color(0x730F172A),
    backdrop: Color(0xFF8A94A8),
    consentScrim: Color(0xF20F2566),
    skeleton: Color(0xFFE9EDF3),
    alarmBg: Color(0xFFEFF4FF),
    alarmInkMuted: Color(0xFF475569),
    alarmOutline: Color(0xFF94A3B8),
  );

  // Bảng đỏ chỉ đổi màu. Nút xóa chuyển gần đen để không lẫn với nút chính
  static const red = AppPalette(
    background: Color(0xFFF7F7F8),
    surface: Color(0xFFFFFFFF),
    line: Color(0xFFE4E4E7),
    lineStrong: Color(0xFFD4D4D8),
    headerLine: Color(0xFFE7E7EA),
    rowLine: Color(0xFFF0F0F2),
    chip: Color(0xFFF4F4F5),
    ink: Color(0xFF1D1D1F),
    inkSoft: Color(0xFF3F3F46),
    inkMuted: Color(0xFF52525B),
    brand: Color(0xFFCC2C2C),
    brandStrong: Color(0xFF8F1D1D),
    brandSoft: Color(0xFFFCEBEB),
    brandRing: Color(0xFFF6C6C6),
    timelineLine: Color(0xFFE4E4E7),
    timelineDot: Color(0xFFA1A1AA),
    warning: Color(0xFFB54708),
    warningSoft: Color(0xFFFEF3E6),
    warningInk: Color(0xFF7A2E0B),
    danger: Color(0xFF1D1D1F),
    dangerSoft: Color(0xFFFDECEA),
    dangerInk: Color(0xFF7A1A12),
    success: Color(0xFF067647),
    successSoft: Color(0xFFE3F4EA),
    shadow: Color(0x1A1D1D1F),
    scrim: Color(0x731D1D1F),
    backdrop: Color(0xFF9A9AA3),
    consentScrim: Color(0xF2450E0E),
    skeleton: Color(0xFFECECEF),
    alarmBg: Color(0xFFFDF2F2),
    alarmInkMuted: Color(0xFF52525B),
    alarmOutline: Color(0xFFA1A1AA),
  );
}

/// Màu giao diện người dùng chọn được trong Cài đặt.
enum AppColorChoice {
  blue('Xanh', AppPalette.blue),
  red('Đỏ', AppPalette.red);

  const AppColorChoice(this.label, this.palette);

  final String label;
  final AppPalette palette;
}

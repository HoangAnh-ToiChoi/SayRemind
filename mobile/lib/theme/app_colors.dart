import 'package:flutter/painting.dart';

/// Token màu trong docs/design/designSystem.md. Đây là nơi duy nhất có mã màu.
abstract final class AppColors {
  static const background = Color(0xFFF5F7FA);
  static const surface = Color(0xFFFFFFFF);
  static const line = Color(0xFFE2E8F0);
  // Viền nút phụ nền trắng và chấm tiến trình chưa tới
  static const lineStrong = Color(0xFFCBD5E1);
  static const headerLine = Color(0xFFE5E9F0);
  static const rowLine = Color(0xFFEEF2F7);
  // Nền chip và nút phụ trong hộp
  static const chip = Color(0xFFF1F5F9);
  static const ink = Color(0xFF0F172A);
  static const inkSoft = Color(0xFF334155);
  static const inkMuted = Color(0xFF475569);

  static const brand = Color(0xFF1D4ED8);
  static const brandStrong = Color(0xFF1E3A8A);
  static const brandSoft = Color(0xFFE8EFFF);
  static const brandRing = Color(0xFFC7D7FE);

  static const timelineLine = Color(0xFFDDE3EC);
  static const timelineDot = Color(0xFF94A3B8);

  static const warning = Color(0xFFB54708);
  static const warningSoft = Color(0xFFFEF3E6);
  static const warningInk = Color(0xFF7A2E0B);

  static const danger = Color(0xFFB42318);
  static const dangerSoft = Color(0xFFFDECEA);
  static const dangerInk = Color(0xFF7A1A12);

  static const success = Color(0xFF067647);
  static const successSoft = Color(0xFFE3F4EA);

  static const shadow = Color(0x1A0F172A);
  // Mờ nhẹ để vẫn thấy màn phía sau hộp
  static const scrim = Color(0x730F172A);
  // Nền sau thẻ xác nhận: thẻ nằm trên một màn riêng nên cần màu đặc
  static const backdrop = Color(0xFF8A94A8);
  // Nền sau hộp giải thích đăng nhập
  static const consentScrim = Color(0xF20F2566);
  static const skeleton = Color(0xFFE9EDF3);

  static const alarmBg = Color(0xFFEFF4FF);
  static const alarmInkMuted = Color(0xFF475569);
  static const alarmOutline = Color(0xFF94A3B8);
}

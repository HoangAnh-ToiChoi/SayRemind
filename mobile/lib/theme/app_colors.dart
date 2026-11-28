import 'package:flutter/painting.dart';

/// Token màu trong docs/design/designSystem.md. Đây là nơi duy nhất có mã màu.
abstract final class AppColors {
  static const background = Color(0xFFFAFAFA);
  static const surface = Color(0xFFFFFFFF);
  static const line = Color(0xFFE4E4E7);
  static const ink = Color(0xFF18181B);
  static const inkMuted = Color(0xFF52525B);

  static const brand = Color(0xFF0F766E);
  static const brandStrong = Color(0xFF115E59);
  static const brandSoft = Color(0xFFE6F4F2);

  static const warning = Color(0xFFB54708);
  static const warningSoft = Color(0xFFFEF3E6);
  static const warningInk = Color(0xFF7A2E0B);

  static const danger = Color(0xFFB42318);
  static const dangerSoft = Color(0xFFFDECEA);
  static const dangerInk = Color(0xFF7A1A12);

  static const success = Color(0xFF067647);
  static const successSoft = Color(0xFFE3F4EA);

  // Mờ nhẹ để vẫn thấy màn phía sau hộp
  static const scrim = Color(0x6618181B);
  // Nền sau thẻ xác nhận: thẻ nằm trên một màn riêng nên cần màu đặc
  static const backdrop = Color(0xFFE4E4E7);
  static const skeleton = Color(0xFFEEEEF0);

  static const alarmBg = Color(0xFFFFFFFF);
  static const alarmSurface = Color(0xFFE6F4F2);
  static const alarmInkMuted = Color(0xFF52525B);
  static const alarmOutline = Color(0xFFA1A1AA);
}

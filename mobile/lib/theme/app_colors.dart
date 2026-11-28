import 'package:flutter/painting.dart';

/// Token màu trong docs/design/designSystem.md. Đây là nơi duy nhất có mã màu.
abstract final class AppColors {
  static const background = Color(0xFFF6F6F3);
  static const surface = Color(0xFFFFFFFF);
  static const line = Color(0xFFE4E4DF);
  static const ink = Color(0xFF17181C);
  static const inkMuted = Color(0xFF565B66);

  static const brand = Color(0xFF3346D3);
  static const brandStrong = Color(0xFF2535A8);
  static const brandSoft = Color(0xFFEAEDFC);

  static const warning = Color(0xFFB54708);
  static const warningSoft = Color(0xFFFEF3E6);
  static const warningInk = Color(0xFF7A2E0B);

  static const danger = Color(0xFFB42318);
  static const dangerSoft = Color(0xFFFDECEA);
  static const dangerInk = Color(0xFF7A1A12);

  static const success = Color(0xFF067647);
  static const successSoft = Color(0xFFE3F4EA);

  static const scrim = Color(0xFF6B6D73);
  static const skeleton = Color(0xFFECECE8);

  static const alarmBg = Color(0xFF12141A);
  static const alarmSurface = Color(0xFF2A2F3D);
  static const alarmInkMuted = Color(0xFFB8BCC6);
  static const alarmOutline = Color(0xFF5A6070);
}

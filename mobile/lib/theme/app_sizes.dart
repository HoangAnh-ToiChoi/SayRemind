import 'package:flutter/widgets.dart';

abstract final class AppSizes {
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double screenPadding = s20;

  static const double rButton = 12;
  static const double rCard = 16;
  static const double rSheet = 24;
  static const double rPill = 999;

  static const double inputHeight = 52;
  static const double buttonHeightSheet = 52;
  static const double buttonHeightBottom = 56;
  static const double micButtonHeight = 64;
  static const double alarmButtonHeight = 64;
  static const double roundButton = 48;
  static const double minTouch = 48;
  static const double reminderTimeWidth = 64;
  static const double appMark = 72;
  static const double appMarkIcon = 36;
  static const double rAppMark = 22;
  static const double benefitMarkRadius = 14;
  static const double emptyMarkRadius = 48;
  static const double emptyMarkIcon = 44;

  static const motionFast = Duration(milliseconds: 150);
  static const motionSlow = Duration(milliseconds: 250);

  /// Trả Duration.zero khi người dùng bật "giảm chuyển động" của hệ thống.
  static Duration motion(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}

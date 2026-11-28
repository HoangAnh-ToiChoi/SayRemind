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

  static const double rButton = 14;
  static const double rCard = 16;
  static const double rField = 22;
  static const double rPanel = 28;
  static const double rHero = 36;
  static const double rSheet = 40;
  static const double rBubbleTail = 6;
  static const double modalMaxWidth = 480;
  static const double rPill = 999;

  static const double inputHeight = 52;
  static const double buttonHeightSheet = 52;
  static const double buttonHeightBottom = 56;
  static const double micButtonHeight = 64;
  static const double pillButtonHeight = 60;
  static const double alarmButtonHeight = 68;
  static const double alarmSecondaryHeight = 56;
  static const double addButton = 64;
  static const double rAddButton = 22;
  static const double avatar = 48;
  static const double profileAvatar = 56;
  static const double badge = 20;
  static const double timelineTimeWidth = 56;
  static const double timelineRail = 12;
  static const double timelineDot = 12;
  static const double timelineDotSmall = 10;
  static const double timelineStem = 20;
  static const double progressDot = 8;
  static const double progressDotActive = 22;
  static const double stepMark = 128;
  static const double stepMarkIcon = 60;
  static const double guideNumber = 32;
  static const double guideClock = 108;
  static const double benefitMark = 44;
  static const double logoMark = 36;
  static const double alarmRing = 264;
  static const double alarmRingBorder = 14;
  static const double roundButton = 48;
  static const double minTouch = 48;
  static const double reminderTimeWidth = 64;
  static const double skeletonRow = 72;
  static const double emptyMarkRadius = 48;
  static const double emptyMarkIcon = 44;

  /// Màn thấp hơn mức này (máy nằm ngang): phần đầu trang cuộn theo nội dung.
  static const double shortScreenHeight = 480;

  /// Phần thông tin báo thức cao từ mức này (nhân theo cỡ chữ) mới đủ chỗ cho
  /// giờ cỡ lớn và hình chuông.
  static const double alarmRoomyHeight = 480;
  static const double alarmSideActionsWidth = 240;

  static const double elevationBlur = 24;
  static const double elevationOffset = 8;

  /// Thẻ cảnh báo hẹp hơn mức này (nhân theo cỡ chữ) thì nút xuống dòng.
  static const double warningSideActionWidth = 300;

  static const double waveHeight = 48;
  static const double waveBarWidth = 6;

  static const motionFast = Duration(milliseconds: 150);
  static const motionSlow = Duration(milliseconds: 250);

  /// Độ trễ giữa hai phần xuất hiện lần lượt, và số bậc trễ tối đa.
  static const motionStagger = Duration(milliseconds: 40);
  static const motionStaggerMax = 6;

  /// Quãng trượt lên của một phần nội dung, và của cả màn (theo chiều cao).
  static const double slideDistance = 24;
  static const double pageSlideFraction = 0.06;

  /// Trả Duration.zero khi người dùng bật "giảm chuyển động" của hệ thống.
  static Duration motion(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}

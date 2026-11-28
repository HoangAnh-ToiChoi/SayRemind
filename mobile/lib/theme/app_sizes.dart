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
  static const double modalMaxWidth = 480;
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

  /// Màn thấp hơn mức này (máy nằm ngang): phần đầu trang cuộn theo nội dung.
  static const double shortScreenHeight = 480;

  /// Phần thông tin báo thức cao từ mức này (nhân theo cỡ chữ) mới đủ chỗ cho
  /// giờ cỡ lớn và hình chuông.
  static const double alarmRoomyHeight = 440;
  static const double alarmSideActionsWidth = 240;

  /// Thẻ lịch hẹp hơn mức này (nhân theo cỡ chữ) thì nút "Xong" xuống dòng.
  static const double reminderCardSideActionWidth = 280;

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

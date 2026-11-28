import 'package:flutter/painting.dart';

/// Token chữ. Không gắn màu để dùng được cả trên nền sáng lẫn màn báo thức.
abstract final class AppText {
  /// null = font hệ thống. Đổi thành 'BeVietnamPro' sau khi nhúng file font
  /// (docs/setupGuide.md, mục "Font Be Vietnam Pro").
  static const String? fontFamily = null;

  /// Giờ trong vòng chuông của màn báo thức.
  /// Giờ trong vòng chuông của màn báo thức.
  static const alarmTime = TextStyle(
    fontFamily: fontFamily,
    fontSize: 62,
    fontWeight: FontWeight.w700,
  );

  /// Giờ báo thức trên màn thấp.
  static const alarmTimeCompact = TextStyle(
    fontFamily: fontFamily,
    fontSize: 48,
    fontWeight: FontWeight.w700,
  );

  /// Giờ rất lớn của ô việc kế tiếp; bản gọn khi màn chật.
  static const nextTime = TextStyle(
    fontFamily: fontFamily,
    fontSize: 68,
    fontWeight: FontWeight.w800,
    height: 1,
    letterSpacing: -2,
  );
  static const nextTimeCompact = TextStyle(
    fontFamily: fontFamily,
    fontSize: 48,
    fontWeight: FontWeight.w800,
    height: 1,
    letterSpacing: -1,
  );

  /// Giờ lớn trên thẻ xác nhận giọng nói.
  static const cardTime = TextStyle(
    fontFamily: fontFamily,
    fontSize: 56,
    fontWeight: FontWeight.w800,
    height: 1.1,
  );
  static const demoTime = TextStyle(
    fontFamily: fontFamily,
    fontSize: 36,
    fontWeight: FontWeight.w800,
    height: 1.1,
  );
  static const loginTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.w800,
    height: 1.25,
  );
  static const hero = TextStyle(
    fontFamily: fontFamily,
    fontSize: 30,
    fontWeight: FontWeight.w700,
    height: 1.25,
  );
  static const headline = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w700,
  );
  static const listening = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w600,
  );
  static const display = TextStyle(
    fontFamily: fontFamily,
    fontSize: 26,
    fontWeight: FontWeight.w700,
  );
  static const screenTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w700,
  );
  static const title = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w700,
  );
  static const time = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w700,
  );
  static const button = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );
  static const subtitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 17,
    fontWeight: FontWeight.w600,
  );
  static const bodyStrong = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w600,
  );
  static const body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w400,
  );
  static const caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w400,
  );
  static const label = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
  );

  /// Số trên chấm đếm quyền còn thiếu.
  static const badge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w700,
  );

  /// TextStyle không viết hoa được: nơi dùng tự gọi toUpperCase().
  static const overline = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.6,
  );
}

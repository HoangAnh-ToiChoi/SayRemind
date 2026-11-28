import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Nơi duy nhất chọn icon (bộ Lucide). Đặt tên theo công dụng để đổi bộ icon
/// chỉ sửa file này.
abstract final class AppIcons {
  static const IconData mic = LucideIcons.mic;
  static const IconData micOff = LucideIcons.micOff;
  static const IconData next = LucideIcons.chevronRight;
  static const IconData back = LucideIcons.arrowLeft;
  static const IconData close = LucideIcons.x;
  static const IconData add = LucideIcons.plus;
  static const IconData check = LucideIcons.check;
  static const IconData offline = LucideIcons.wifiOff;
  static const IconData error = LucideIcons.circleAlert;
  static const IconData warning = LucideIcons.triangleAlert;
  static const IconData delete = LucideIcons.trash2;
  static const IconData alarm = LucideIcons.alarmClock;
  static const IconData exactTime = LucideIcons.clockAlert;
  static const IconData time = LucideIcons.clock;
  static const IconData readAloud = LucideIcons.volume2;
  static const IconData vibrate = LucideIcons.vibrate;
  static const IconData radioOff = LucideIcons.circle;
  static const IconData radioOn = LucideIcons.circleDot;
  static const IconData privacy = LucideIcons.shieldAlert;
  static const IconData notification = LucideIcons.bell;
  static const IconData ringing = LucideIcons.bellRing;
  static const IconData sound = LucideIcons.music;
  static const IconData logOut = LucideIcons.logOut;
  static const IconData notHeard = LucideIcons.earOff;
  static const IconData fullScreen = LucideIcons.maximize;
  static const IconData allDone = LucideIcons.calendarCheck;
  static const IconData battery = LucideIcons.batteryCharging;
  static const IconData keyboard = LucideIcons.keyboard;
  static const IconData edit = LucideIcons.pencil;
  static const IconData calendar = LucideIcons.calendar;
  static const IconData backup = LucideIcons.cloudUpload;
  static const IconData protect = LucideIcons.shieldCheck;
  static const IconData person = LucideIcons.user;
}

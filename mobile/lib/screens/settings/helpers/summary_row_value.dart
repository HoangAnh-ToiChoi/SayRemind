import '../../../core/settings/user_settings.dart';

/// Chữ bên phải dòng "Tóm tắt buổi sáng". [settings] null khi chưa đọc được.
String summaryRowValue(UserSettings? settings, {required bool failed}) {
  if (settings == null) return failed ? 'Chưa tải được' : 'Đang tải…';
  final state = settings.summaryEnabled ? 'đang bật' : 'đang tắt';
  return '${settings.summaryTime} · $state';
}

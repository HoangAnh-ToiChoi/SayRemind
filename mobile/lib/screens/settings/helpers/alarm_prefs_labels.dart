import '../../../core/alarm/alarm_prefs.dart';
import '../../../core/alarm/alarm_prefs_provider.dart';

/// Dòng phụ của mục Chuông báo thức.
String soundLabel(AlarmPrefs prefs) {
  final name = prefs.sound.title ?? 'Mặc định của máy';
  return prefs.style.rings ? name : '$name · không phát khi chỉ rung';
}

String styleLabel(AlarmStyle style) => switch (style) {
  AlarmStyle.ringAndVibrate => 'Chuông và rung',
  AlarmStyle.ringOnly => 'Chỉ chuông',
  AlarmStyle.vibrateOnly => 'Chỉ rung',
};

/// Câu báo sau khi đổi cài đặt; null khi mọi thứ như người dùng chờ đợi.
String? prefsChangeMessage(AlarmPrefsChange outcome) => switch (outcome) {
  AlarmPrefsChange.saved || AlarmPrefsChange.unchanged => null,
  AlarmPrefsChange.usedDefault =>
    'Không dùng được âm này, đang dùng chuông mặc định của máy.',
  AlarmPrefsChange.pickerFailed => 'Không mở được danh sách chuông của máy.',
  AlarmPrefsChange.saveFailed => 'Chưa lưu được cài đặt. Thử lại.',
  AlarmPrefsChange.rearmFailed =>
    'Đã lưu nhưng chưa đặt lại được báo thức. Mở danh sách lịch để đặt lại.',
};

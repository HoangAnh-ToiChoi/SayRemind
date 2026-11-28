// Đổi cài đặt của người dùng thành thứ gói `alarm` sẽ phát. Gói không tự đổi
// sang âm khác khi file hỏng (chỉ ghi log rồi im), nên phải chọn đúng từ đây.
import 'package:flutter/foundation.dart';

import 'alarm_prefs.dart';
import 'alarm_sound_device.dart';

/// Chuông kèm app, đường lui cuối cùng.
const bundledSoundAsset = 'assets/sounds/alarm.wav';

/// Gói luôn phát một file và coi chuông "đang kêu" khi trình phát chạy, nên
/// "Chỉ rung" phát file im lặng thay vì không phát gì.
const silentSoundAsset = 'assets/sounds/silent.wav';

class AlarmAudio {
  const AlarmAudio({this.soundPath, this.vibrate = true}) : silent = false;

  const AlarmAudio._silent()
    : soundPath = silentSoundAsset,
      vibrate = true,
      silent = true;

  static const vibrateOnly = AlarmAudio._silent();

  /// null: gói tự phát chuông báo thức mặc định của máy.
  final String? soundPath;
  final bool vibrate;

  /// Cố ý im lặng: không được đụng vào âm lượng của máy.
  final bool silent;
}

Future<AlarmAudio> resolveAlarmAudio(
  AlarmPrefs prefs,
  AlarmSoundDevice device,
) async {
  if (!prefs.style.rings) return AlarmAudio.vibrateOnly;
  return AlarmAudio(
    soundPath: await _playablePath(prefs.sound, device),
    vibrate: prefs.style.vibrates,
  );
}

// Âm đã chọn → chuông mặc định của máy (null) → chuông kèm app
Future<String?> _playablePath(AlarmSound sound, AlarmSoundDevice device) async {
  final path = sound.path;
  if (path != null && await _confirms(() => device.canPlayFile(path))) {
    return path;
  }
  return await _confirms(device.canPlayDefault) ? null : bundledSoundAsset;
}

// Không hỏi được máy thì coi như không phát được
Future<bool> _confirms(Future<bool> Function() check) async {
  try {
    return await check();
  } on Object catch (error) {
    debugPrint('Không kiểm tra được âm báo: ${error.runtimeType}');
    return false;
  }
}

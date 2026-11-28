import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'alarm_prefs.dart';
import 'alarm_providers.dart';
import 'alarm_sound_device.dart';

/// Kết quả một lần đổi cài đặt báo thức.
enum AlarmPrefsChange {
  saved,
  unchanged,

  /// Âm vừa chọn không dùng được, đã chuyển về chuông mặc định của máy.
  usedDefault,
  pickerFailed,
  saveFailed,

  /// Đã lưu nhưng chưa đặt lại được báo thức đang chờ.
  rearmFailed,
}

// Không autoDispose: đổi dở phải chạy trọn dù màn Cài đặt đã đóng
final alarmPrefsProvider =
    AsyncNotifierProvider<AlarmPrefsNotifier, AlarmPrefs>(
      AlarmPrefsNotifier.new,
    );

class AlarmPrefsNotifier extends AsyncNotifier<AlarmPrefs> {
  // Hai lần đổi đan nhau có thể dọn mất bản sao vừa chép
  var _busy = false;

  @override
  Future<AlarmPrefs> build() => ref.watch(alarmPrefsStoreProvider).read();

  Future<AlarmPrefsChange> setStyle(AlarmStyle style) => _exclusive((current) {
    if (style == current.style) {
      return Future.value(AlarmPrefsChange.unchanged);
    }
    return _apply(current.copyWith(style: style));
  });

  /// Mở bộ chọn của máy rồi dùng âm được chọn.
  Future<AlarmPrefsChange> chooseSound() => _exclusive((current) async {
    final device = ref.read(alarmSoundDeviceProvider);
    try {
      final sound = await device.pick(current.sound);
      if (sound == null) return AlarmPrefsChange.unchanged;
      return await _apply(current.copyWith(sound: sound));
    } on AlarmSoundException catch (error) {
      if (!error.unusable) return AlarmPrefsChange.pickerFailed;
      final fallback = current.copyWith(sound: const AlarmSound.system());
      final outcome = await _apply(fallback);
      return outcome == AlarmPrefsChange.saved
          ? AlarmPrefsChange.usedDefault
          : outcome;
    }
  });

  Future<AlarmPrefsChange> _exclusive(
    Future<AlarmPrefsChange> Function(AlarmPrefs current) change,
  ) async {
    final current = state.value;
    if (_busy || current == null) return AlarmPrefsChange.unchanged;
    _busy = true;
    try {
      return await change(current);
    } finally {
      _busy = false;
    }
  }

  Future<AlarmPrefsChange> _apply(AlarmPrefs next) async {
    try {
      await ref.read(alarmPrefsStoreProvider).write(next);
    } on Exception catch (error) {
      debugPrint('Không lưu được cài đặt báo thức: ${error.runtimeType}');
      return AlarmPrefsChange.saveFailed;
    }
    state = AsyncData(next);
    final device = ref.read(alarmSoundDeviceProvider);
    try {
      await ref
          .read(alarmSchedulerProvider)
          .rearm(
            (inUse) => device.deleteCopiesExcept({...inUse, ?next.sound.path}),
          );
    } on Object catch (error) {
      debugPrint('Không đặt lại được báo thức: ${error.runtimeType}');
      return AlarmPrefsChange.rearmFailed;
    }
    return AlarmPrefsChange.saved;
  }
}

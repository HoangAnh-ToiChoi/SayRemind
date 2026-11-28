import 'package:flutter/services.dart';

import 'alarm_prefs.dart';

/// Không lấy được âm báo từ máy.
class AlarmSoundException implements Exception {
  const AlarmSoundException({required this.unusable});

  /// true: đã chọn nhưng âm đó không đọc, chép hay phát được.
  /// false: không mở được bộ chọn.
  final bool unusable;
}

/// Phần chạm máy của âm báo. Là interface để test và bản xem thử dùng bản giả.
abstract interface class AlarmSoundDevice {
  /// Mở bộ chọn chuông báo thức của máy, đánh dấu sẵn [current]. Âm được chọn
  /// đã được chép vào bộ nhớ riêng và thử phát được. null nếu người dùng đóng
  /// bộ chọn; ném [AlarmSoundException].
  Future<AlarmSound?> pick(AlarmSound current);

  /// Chuông báo thức mặc định của máy có phát được không (máy có thể để "Không
  /// có").
  Future<bool> canPlayDefault();

  Future<bool> canPlayFile(String path);

  /// Xóa các bản sao không nằm trong [keep].
  Future<void> deleteCopiesExcept(Set<String> keep);
}

/// Gọi sang `AlarmSoundChannel.kt`.
class ChannelAlarmSoundDevice implements AlarmSoundDevice {
  const ChannelAlarmSoundDevice();

  static const _channel = MethodChannel('sayremind/alarmSound');

  @override
  Future<AlarmSound?> pick(AlarmSound current) async {
    try {
      final result = await _channel.invokeMapMethod<String, Object?>('pick', {
        'currentUri': current.sourceUri,
      });
      return result == null ? null : AlarmSound.fromJson(result);
    } on PlatformException catch (error) {
      throw AlarmSoundException(unusable: error.code == 'SOUND_UNUSABLE');
    } on MissingPluginException {
      throw const AlarmSoundException(unusable: false);
    }
  }

  @override
  Future<bool> canPlayDefault() async =>
      await _channel.invokeMethod<bool>('canPlayDefault') ?? false;

  @override
  Future<bool> canPlayFile(String path) async =>
      await _channel.invokeMethod<bool>('canPlayFile', {'path': path}) ?? false;

  @override
  Future<void> deleteCopiesExcept(Set<String> keep) => _channel
      .invokeMethod<void>('deleteCopiesExcept', {'keep': keep.toList()});
}

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'alarm_prefs.dart';

/// Kho cài đặt báo thức. Không phải dữ liệu cá nhân nên đăng xuất không xóa.
abstract interface class AlarmPrefsStore {
  /// Không bao giờ ném: đọc hỏng thì trả mặc định, báo thức vẫn phải đặt được.
  Future<AlarmPrefs> read();

  /// Ném [PlatformException] khi máy không ghi được.
  Future<void> write(AlarmPrefs prefs);
}

const _key = 'alarm_prefs';

// Mượn kho đã có sẵn để không thêm thư viện lưu cài đặt
class SecureAlarmPrefsStore implements AlarmPrefsStore {
  const SecureAlarmPrefsStore([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  @override
  Future<AlarmPrefs> read() async {
    try {
      final saved = await _storage.read(key: _key);
      if (saved == null) return const AlarmPrefs();
      final json = jsonDecode(saved);
      return json is Map ? AlarmPrefs.fromJson(json) : const AlarmPrefs();
    } on PlatformException catch (error) {
      debugPrint('Không đọc được cài đặt báo thức: ${error.code}');
      return const AlarmPrefs();
    } on FormatException {
      return const AlarmPrefs();
    }
  }

  @override
  Future<void> write(AlarmPrefs prefs) =>
      _storage.write(key: _key, value: jsonEncode(prefs.toJson()));
}

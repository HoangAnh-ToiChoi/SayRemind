import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'user_settings.dart';

/// Bản cài đặt trên máy, để đặt thông báo tóm tắt được cả khi mất mạng.
abstract interface class SettingsStore {
  Future<UserSettings?> read();
  Future<void> write(UserSettings settings);
  Future<void> clear();
}

const _key = 'user_settings';

// Mượn kho đã có sẵn để không thêm thư viện lưu cài đặt
class SecureSettingsStore implements SettingsStore {
  const SecureSettingsStore([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  @override
  Future<UserSettings?> read() async {
    try {
      final saved = await _storage.read(key: _key);
      if (saved == null) return null;
      final json = jsonDecode(saved);
      return json is Map ? UserSettings.fromJson(json) : null;
    } on PlatformException catch (error) {
      debugPrint('Không đọc được cài đặt: ${error.code}');
      return null;
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> write(UserSettings settings) => _guard(
    () => _storage.write(key: _key, value: jsonEncode(settings.toJson())),
  );

  @override
  Future<void> clear() => _guard(() => _storage.delete(key: _key));

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on PlatformException catch (error) {
      debugPrint('Không ghi được cài đặt: ${error.code}');
    }
  }
}

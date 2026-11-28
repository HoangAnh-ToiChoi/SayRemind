import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../services/api_exception.dart';
import '../../services/settings_service.dart';
import 'settings_store.dart';
import 'user_settings.dart';

/// Đọc, sửa cài đặt ở server rồi chép xuống máy.
class SettingsSync {
  SettingsSync({
    required this._service,
    required this._store,
    required this._timezone,
    required this._session,
    required this._onApplied,
  });

  final SettingsService _service;
  final SettingsStore _store;
  final String _timezone;
  final int Function() _session;
  final Future<void> Function() _onApplied;

  // Tăng sau mỗi lần lưu: bản đọc dở lúc đó đã cũ
  int _revision = 0;

  /// Server tính "hôm nay" và hiểu câu nói theo múi giờ trong cài đặt, còn app
  /// hiện giờ theo máy: lệch thì gửi múi giờ máy lên. Gửi không được vẫn trả
  /// bản đọc được; [UserSettings.timezone] khi đó vẫn là giá trị cũ.
  Future<UserSettings> load() async {
    final session = _session();
    final revision = _revision;
    var settings = await _service.get();
    if (settings.timezone != _timezone && session == _session()) {
      try {
        settings = await _service.update({'timezone': _timezone});
      } on ApiException catch (error) {
        debugPrint('Không gửi được múi giờ: ${error.code}');
      }
    }
    if (revision == _revision) await _apply(settings, session);
    return settings;
  }

  Future<UserSettings> save(Map<String, Object?> changes) async {
    final session = _session();
    final settings = await _service.update(changes);
    _revision++;
    await _apply(settings, session);
    return settings;
  }

  Future<void> _apply(UserSettings settings, int session) async {
    // Đã đăng xuất trong lúc chờ mạng thì không ghi lại dữ liệu
    if (session != _session()) return;
    await _store.write(settings);
    unawaited(_onApplied());
  }
}

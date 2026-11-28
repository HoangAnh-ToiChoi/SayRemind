import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/settings/user_settings.dart';
import 'api_client.dart';
import 'api_exception.dart';

const _path = '/settings';

final settingsServiceProvider = Provider<SettingsService>(
  (ref) => ApiSettingsService(ref.watch(apiClientProvider)),
);

abstract interface class SettingsService {
  Future<UserSettings> get();

  /// [changes] chỉ gồm các trường cần sửa.
  Future<UserSettings> update(Map<String, Object?> changes);
}

class ApiSettingsService implements SettingsService {
  ApiSettingsService(this._client);

  final ApiClient _client;

  @override
  Future<UserSettings> get() async => _parse(await _client.get(_path));

  @override
  Future<UserSettings> update(Map<String, Object?> changes) async =>
      _parse(await _client.patch(_path, body: changes));

  UserSettings _parse(Object? data) {
    if (data is! Map) throw ApiException.invalidResponse;
    try {
      return UserSettings.fromJson(data);
    } on FormatException {
      throw ApiException.invalidResponse;
    }
  }
}

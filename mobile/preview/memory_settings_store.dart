import 'package:sayremind/core/settings/settings_store.dart';
import 'package:sayremind/core/settings/user_settings.dart';

/// Cài đặt lưu trong bộ nhớ cho bản xem thử và test.
class MemorySettingsStore implements SettingsStore {
  MemorySettingsStore([this.value]);

  UserSettings? value;

  @override
  Future<UserSettings?> read() async => value;

  @override
  Future<void> write(UserSettings settings) async => value = settings;

  @override
  Future<void> clear() async => value = null;
}

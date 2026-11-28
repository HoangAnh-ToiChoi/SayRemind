import 'package:sayremind/core/settings/user_settings.dart';
import 'package:sayremind/services/settings_service.dart';

const sampleUserSettings = UserSettings(
  summaryHour: 7,
  summaryMinute: 0,
  summaryEnabled: true,
  timezone: 'Asia/Ho_Chi_Minh',
);

class FakeSettingsService implements SettingsService {
  FakeSettingsService([this.value = sampleUserSettings]);

  UserSettings value;

  /// Khác null thì mọi lời gọi ném lỗi này.
  Exception? failure;

  /// Chỉ PATCH ném lỗi này.
  Exception? updateFailure;

  /// Khác null thì mọi lời gọi chờ nó xong mới trả lời.
  Future<void>? gate;

  final List<String> calls = [];
  final List<Map<String, Object?>> changes = [];

  @override
  Future<UserSettings> get() async {
    calls.add('get');
    final seen = value;
    await gate;
    final error = failure;
    if (error != null) throw error;
    return seen;
  }

  @override
  Future<UserSettings> update(Map<String, Object?> change) async {
    calls.add('update');
    changes.add(change);
    await gate;
    final error = failure ?? updateFailure;
    if (error != null) throw error;
    return value = UserSettings.fromJson({...value.toJson(), ...change});
  }
}

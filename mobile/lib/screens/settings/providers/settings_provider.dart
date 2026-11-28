import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/settings/settings_providers.dart';
import '../../../core/settings/user_settings.dart';
import '../../../services/api_exception.dart';

class SettingsState {
  const SettingsState(this.settings, {this.saving = false, this.failed});

  final UserSettings settings;

  /// Đang gửi thay đổi: khóa các ô.
  final bool saving;

  /// Lần lưu gần nhất thất bại: lỗi và thay đổi để gửi lại.
  final ({ApiException error, Map<String, Object?> changes})? failed;
}

final settingsProvider =
    AsyncNotifierProvider.autoDispose<SettingsNotifier, SettingsState>(
      SettingsNotifier.new,
    );

class SettingsNotifier extends AsyncNotifier<SettingsState> {
  @override
  Future<SettingsState> build() async =>
      SettingsState(await ref.watch(settingsSyncProvider).load());

  Future<void> change(Map<String, Object?> changes) async {
    final shown = state.value;
    if (shown == null || shown.saving) return;
    final sync = ref.read(settingsSyncProvider);
    state = AsyncData(SettingsState(shown.settings, saving: true));
    try {
      final saved = await sync.save(changes);
      if (ref.mounted) state = AsyncData(SettingsState(saved));
    } on ApiException catch (error) {
      if (!ref.mounted) return;
      state = AsyncData(
        SettingsState(shown.settings, failed: (error: error, changes: changes)),
      );
    }
  }

  void reload() => ref.invalidateSelf();
}

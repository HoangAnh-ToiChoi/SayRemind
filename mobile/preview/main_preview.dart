// Bản xem thử trên trình duyệt để test giao diện, không phải sản phẩm.
// Chạy app thật (router, theme, màn hình), chỉ thay phần chạm máy và mạng.
import 'dart:async';

import 'package:sayremind/core/color_choice/color_choice_provider.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sayremind/app.dart';
import 'package:sayremind/core/alarm/alarm_providers.dart';
import 'package:sayremind/core/auth_storage/auth_providers.dart';
import 'package:sayremind/core/google_auth/google_auth_providers.dart';
import 'package:sayremind/core/local_db/local_db_providers.dart';
import 'package:sayremind/core/notifications/notification_providers.dart';
import 'package:sayremind/core/permissions/app_permission.dart';
import 'package:sayremind/core/permissions/permissions_provider.dart';
import 'package:sayremind/core/profile/profile_providers.dart';
import 'package:sayremind/core/settings/settings_providers.dart';
import 'package:sayremind/core/speech/speech_input.dart';
import 'package:sayremind/core/speech/speech_providers.dart';
import 'package:sayremind/core/tts/tts_providers.dart';
import 'package:sayremind/services/api_client.dart';

import 'fake_alarm_gateway.dart';
import 'fake_alarm_sound_device.dart';
import 'fake_avatar_image.dart';
import 'memory_profile_store.dart';
import 'memory_alarm_prefs_store.dart';
import 'memory_color_choice_store.dart';
import 'fake_api_adapter.dart';
import 'fake_auth_storage.dart';
import 'fake_google_auth_client.dart';
import 'fake_local_notifier.dart';
import 'fake_permissions.dart';
import 'fake_reminders_backend.dart';
import 'fake_speaker.dart';
import 'fake_speech_input.dart';
import 'memory_reminder_store.dart';
import 'memory_settings_store.dart';
import 'memory_voice_store.dart';
import 'preview_options.dart';
import 'sample_data.dart';
import 'speech_panel.dart';

import 'package:sayremind/core/reminders/reminder.dart';

const _silence = Duration(seconds: 3);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final options = PreviewOptions.fromUri(Uri.base);
  // Giữ một backend giả suốt phiên xem thử: lịch đã thêm / sửa / xóa còn đó
  final backend = PreviewApiAdapter(
    options.state,
    ai: options.ai,
    deleteFails: options.deleteFails,
    hasAvatar: options.avatar != PreviewAvatar.none,
  );
  final store = MemoryReminderStore([
    if (options.cached)
      ...sampleReminders(DateTime.now()).map(Reminder.fromJson),
  ]);

  if (options.unsent) unawaited(store.addPendingDone(unsentDoneId));

  final alarms = PreviewAlarmGateway(
    alreadyRinging: options.ring ? sampleRingingAlarm(DateTime.now()) : null,
  );

  final noMic = options.mic == PreviewMic.denied;
  final permissions = FakePermissionGateway(
    missing: {
      if (noMic) AppPermission.microphone,
      if (!options.allGranted) ...[
        AppPermission.fullScreen,
        AppPermission.battery,
      ],
    },
  );
  final speech = FakeSpeechInput(
    micAllowed: () => permissions.isGranted(AppPermission.microphone),
    failure: options.mic == PreviewMic.unavailable
        ? SpeechFailure.unavailable
        : null,
    silentAfter: options.mic == PreviewMic.silent ? _silence : null,
  );
  // Vào sẵn phiên thì coi như đã xem hướng dẫn; đăng nhập từ đầu mới hiện
  final guide = MemoryGuideStore(
    seen: options.signedIn || options.guide,
    usageSeen: options.signedIn && !options.guide,
  );

  runApp(
    ProviderScope(
      // Giống lib/main.dart: provider lỗi thì hiện lỗi ngay
      retry: (retryCount, error) => null,
      overrides: [
        authStorageProvider.overrideWithValue(
          MemoryAuthStorage(signedIn: options.signedIn),
        ),
        initialAuthStatusProvider.overrideWithValue(
          options.signedIn ? AuthStatus.signedIn : AuthStatus.signedOut,
        ),
        googleAuthClientProvider.overrideWithValue(
          PreviewGoogleAuthClient(fails: options.loginFails),
        ),
        reminderStoreProvider.overrideWithValue(store),
        profileStoreProvider.overrideWithValue(MemoryProfileStore()),
        avatarImageProvider.overrideWithValue(
          (_) => options.avatar == PreviewAvatar.broken
              ? const FakeAvatarImage.broken()
              : const FakeAvatarImage(),
        ),
        permissionGatewayProvider.overrideWithValue(permissions),
        guideStoreProvider.overrideWithValue(guide),
        alarmGatewayProvider.overrideWithValue(alarms),
        alarmSoundDeviceProvider.overrideWithValue(FakeAlarmSoundDevice()),
        alarmPrefsStoreProvider.overrideWithValue(MemoryAlarmPrefsStore()),
        speakerProvider.overrideWithValue(FakeSpeaker()),
        colorChoiceStoreProvider.overrideWithValue(MemoryColorChoiceStore()),
        voiceStoreProvider.overrideWithValue(MemoryVoiceStore()),
        speechInputProvider.overrideWithValue(speech),
        localNotifierProvider.overrideWithValue(FakeLocalNotifier()),
        settingsStoreProvider.overrideWithValue(MemorySettingsStore()),
        apiClientProvider.overrideWith(
          (ref) => ApiClient(
            storage: ref.watch(authStorageProvider),
            onSignedOut: () =>
                ref.read(authStatusProvider.notifier).markSessionExpired(),
            // Tên miền không tồn tại: lỡ quên adapter cũng không gọi ra ngoài
            baseUrl: 'https://preview.invalid/api',
            adapter: backend,
          ),
        ),
      ],
      child: PreviewSpeechFrame(speech: speech, child: const SayRemindApp()),
    ),
  );
}

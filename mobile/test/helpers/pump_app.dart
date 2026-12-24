import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sayremind/constants/routes.dart';
import 'package:sayremind/core/color_choice/color_choice_provider.dart';
import 'package:sayremind/theme/app_colors.dart';
import 'package:sayremind/theme/app_palette.dart';
import 'package:sayremind/app.dart';
import 'package:sayremind/core/alarm/alarm_providers.dart';
import 'package:sayremind/core/auth_storage/auth_providers.dart';
import 'package:sayremind/core/auth_storage/auth_storage.dart';
import 'package:sayremind/core/google_auth/google_auth_providers.dart';
import 'package:sayremind/services/auth_service.dart';
import 'package:sayremind/core/clock/clock_providers.dart';
import 'package:sayremind/core/local_db/local_db_providers.dart';
import 'package:sayremind/core/notifications/notification_providers.dart';
import 'package:sayremind/core/permissions/permissions_provider.dart';
import 'package:sayremind/core/profile/profile_providers.dart';
import 'package:sayremind/core/settings/settings_providers.dart';
import 'package:sayremind/core/speech/speech_providers.dart';
import 'package:sayremind/core/tts/tts_providers.dart';
import 'package:sayremind/services/ai_service.dart';
import 'package:sayremind/services/reminder_service.dart';
import 'package:sayremind/services/settings_service.dart';

import '../../preview/fake_alarm_gateway.dart';
import '../../preview/fake_alarm_sound_device.dart';
import '../../preview/memory_alarm_prefs_store.dart';
import '../../preview/memory_profile_store.dart';
import '../../preview/fake_avatar_image.dart';
import '../../preview/fake_local_notifier.dart';
import '../../preview/fake_permissions.dart';
import '../../preview/fake_speaker.dart';
import '../../preview/memory_color_choice_store.dart';
import '../../preview/memory_voice_store.dart';
import '../../preview/fake_speech_input.dart';
import '../../preview/memory_reminder_store.dart';
import '../../preview/memory_settings_store.dart';
import 'fake_ai_service.dart';
import 'fake_auth_storage.dart';
import 'fake_google_auth.dart';
import 'fake_reminder_service.dart';
import 'fake_settings_service.dart';

ProviderContainer testContainer({
  required FakeReminderService service,
  MemoryReminderStore? store,
  AuthStatus status = AuthStatus.signedIn,
  MemoryAlarmGateway? alarms,
  FakeAlarmSoundDevice? soundDevice,
  MemoryAlarmPrefsStore? alarmPrefs,
  FakeSpeaker? speaker,
  MemoryColorChoiceStore? colorStore,
  AppColorChoice color = AppColorChoice.blue,
  MemoryVoiceStore? voiceStore,
  FakeLocalNotifier? notifier,
  FakePermissionGateway? permissions,
  MemoryGuideStore? guide,
  FakeSpeechInput? speech,
  FakeAiService? ai,
  FakeSettingsService? settings,
  MemorySettingsStore? settingsStore,
  AuthStorage? authStorage,
  FakeAuthService? auth,
  FakeGoogleAuth? google,
  MemoryProfileStore? profile,
  ImageProvider Function(String url)? avatarImage,
  DateTime Function()? clock,
}) {
  final container = ProviderContainer(
    retry: (retryCount, error) => null,
    overrides: [
      initialAuthStatusProvider.overrideWithValue(status),
      authStorageProvider.overrideWithValue(authStorage ?? FakeAuthStorage()),
      authServiceProvider.overrideWithValue(auth ?? FakeAuthService()),
      googleAuthClientProvider.overrideWithValue(google ?? FakeGoogleAuth()),
      reminderStoreProvider.overrideWithValue(store ?? MemoryReminderStore()),
      profileStoreProvider.overrideWithValue(profile ?? MemoryProfileStore()),
      avatarImageProvider.overrideWithValue(
        avatarImage ?? (_) => const FakeAvatarImage.broken(),
      ),
      reminderServiceProvider.overrideWithValue(service),
      permissionGatewayProvider.overrideWithValue(
        permissions ?? FakePermissionGateway(),
      ),
      guideStoreProvider.overrideWithValue(
        guide ?? MemoryGuideStore(seen: true),
      ),
      alarmGatewayProvider.overrideWithValue(alarms ?? MemoryAlarmGateway()),
      alarmSoundDeviceProvider.overrideWithValue(
        soundDevice ?? FakeAlarmSoundDevice(),
      ),
      alarmPrefsStoreProvider.overrideWithValue(
        alarmPrefs ?? MemoryAlarmPrefsStore(),
      ),
      settingsServiceProvider.overrideWithValue(
        settings ?? FakeSettingsService(),
      ),
      settingsStoreProvider.overrideWithValue(
        settingsStore ?? MemorySettingsStore(),
      ),
      speechInputProvider.overrideWithValue(speech ?? FakeSpeechInput()),
      aiServiceProvider.overrideWithValue(ai ?? FakeAiService()),
      speakerProvider.overrideWithValue(speaker ?? FakeSpeaker()),
      colorChoiceStoreProvider.overrideWithValue(
        colorStore ?? MemoryColorChoiceStore(),
      ),
      initialColorChoiceProvider.overrideWithValue(color),
      voiceStoreProvider.overrideWithValue(voiceStore ?? MemoryVoiceStore()),
      localNotifierProvider.overrideWithValue(notifier ?? FakeLocalNotifier()),
      clockProvider.overrideWithValue(clock ?? () => testNow),
      // Giờ đứng yên: bản thật có Timer, test widget không cho Timer treo
      nowProvider.overrideWithBuild((ref, notifier) => testNow),
    ],
  );
  addTearDown(container.dispose);
  // Bảng màu là biến chung: test đổi màu không được ảnh hưởng test sau
  addTearDown(() => AppColors.use(AppPalette.blue));
  return container;
}

/// Chạy app thật (router, theme). [small] là màn 360x640, cỡ chữ 1.3.
Future<void> pumpApp(
  WidgetTester tester,
  ProviderContainer container, {
  bool small = false,
}) async {
  if (small) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const SayRemindApp(),
    ),
  );
}

/// Đi tới [location] như một liên kết trong app.
void goTo(WidgetTester tester, String location) =>
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go(location);

/// Rời màn đang mở như người dùng chuyển màn. Màn báo thức hẹn đọc lại tới khi
/// bị rời đi; rời rồi mà còn hẹn giờ thì test vẫn đỏ.
Future<void> closeScreen(WidgetTester tester) async {
  goTo(tester, Routes.home);
  await tester.pumpAndSettle();
}

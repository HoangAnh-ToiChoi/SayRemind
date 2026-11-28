import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'constants/routes.dart';
import 'core/alarm/alarm_providers.dart';
import 'core/auth_storage/auth_providers.dart';
import 'core/notifications/notification_providers.dart';
import 'core/notifications/summary_notification_scheduler.dart';
import 'core/permissions/permissions_provider.dart';
import 'core/reminders/manual_entry.dart';
import 'screens/alarm/alarm_screen.dart';
import 'screens/alarm_check/alarm_check_screen.dart';
import 'screens/guide/guide_screen.dart';
import 'screens/login/login_screen.dart';
import 'screens/permissions/permissions_screen.dart';
import 'screens/reminder_form/reminder_form_screen.dart';
import 'screens/reminders/reminders_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/summary/providers/summary_provider.dart';
import 'screens/summary/summary_screen.dart';
import 'screens/voice/voice_screen.dart';

/// Trả đường dẫn cần chuyển tới, hoặc null nếu được ở lại.
String? authRedirect(AuthStatus status, String location) {
  // Chuông đang kêu thì phải tắt được, kể cả khi phiên đã hết hạn
  if (location.startsWith(Routes.alarmPrefix)) return null;
  final onLogin = location == Routes.login;
  return switch (status) {
    AuthStatus.signedOut || AuthStatus.expired => onLogin ? null : Routes.login,
    AuthStatus.signedIn => onLogin ? Routes.home : null,
  };
}

final routerProvider = Provider<GoRouter>((ref) {
  // Báo cho router chạy lại redirect mà không phải dựng router mới
  final authChanges = ValueNotifier(ref.read(authStatusProvider));
  var disposed = false;

  final router = GoRouter(
    initialLocation: Routes.home,
    refreshListenable: authChanges,
    redirect: (context, state) =>
        authRedirect(ref.read(authStatusProvider), state.uri.path),
    routes: [
      GoRoute(
        path: Routes.home,
        builder: (context, state) => const RemindersScreen(),
      ),
      GoRoute(
        path: Routes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: Routes.permissions,
        builder: (context, state) => const PermissionsScreen(),
      ),
      GoRoute(
        path: Routes.guide,
        builder: (context, state) => const GuideScreen(),
      ),
      GoRoute(
        path: Routes.voice,
        builder: (context, state) => const VoiceScreen(),
      ),
      // Phải đứng trước reminderDetail, nếu không "new" bị hiểu là id
      GoRoute(
        path: Routes.reminderNew,
        builder: (context, state) {
          final extra = state.extra;
          return ReminderFormScreen(
            prefill: extra is ManualEntry ? extra : null,
          );
        },
      ),
      GoRoute(
        path: Routes.reminderDetail,
        builder: (context, state) =>
            ReminderFormScreen(reminderId: state.pathParameters['id']),
      ),
      GoRoute(
        path: Routes.alarm,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          // Chuông khác kêu khi đang mở một chuông: dựng màn mới
          return AlarmScreen(key: ValueKey(id), reminderId: id);
        },
      ),
      GoRoute(
        path: Routes.summary,
        builder: (context, state) => const SummaryScreen(),
      ),
      GoRoute(
        path: Routes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: Routes.alarmCheck,
        builder: (context, state) => const AlarmCheckScreen(),
      ),
    ],
  );

  // Lần đầu sau đăng nhập (hoặc mở app mà chưa xem xong) thì hướng dẫn quyền,
  // rồi hướng dẫn cách dùng
  Future<void> showGuideIfNew() async {
    final store = ref.read(guideStoreProvider);
    final String target;
    if (!await store.isSeen()) {
      target = Routes.permissions;
    } else if (!await store.isUsageSeen()) {
      target = Routes.guide;
    } else {
      return;
    }
    // Đang ở màn khác, nhất là chuông đang kêu, thì không chen ngang
    if (!disposed && router.state.uri.path == Routes.home) router.go(target);
  }

  ref.listen(authStatusProvider, (_, next) {
    authChanges.value = next;
    if (next == AuthStatus.signedIn) {
      // Chờ router chuyển từ màn đăng nhập về trang chủ xong
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => unawaited(showGuideIfNew()),
      );
    }
  });
  if (ref.read(authStatusProvider) == AuthStatus.signedIn) {
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(showGuideIfNew()),
    );
  }

  // Chạm thông báo tóm tắt sáng. Chờ khung hình kế để router đã dựng xong,
  // kể cả khi chính cú chạm đó mở app lên
  void openSummary(String payload) {
    if (payload != summaryPayload) return;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (disposed || ref.read(authStatusProvider) != AuthStatus.signedIn) {
          return;
        }
        // Không chen ngang chuông đang kêu
        if (router.state.uri.path.startsWith(Routes.alarmPrefix)) return;
        final opened = router.routerDelegate.currentConfiguration.matches.any(
          (match) => match.matchedLocation == Routes.summary,
        );
        if (!opened) {
          unawaited(router.push(Routes.summary));
          return;
        }
        // Không chồng hai màn tóm tắt: quay về màn đã có rồi tải bản mới,
        // vì nó có thể là của hôm trước
        while (router.state.uri.path != Routes.summary && router.canPop()) {
          router.pop();
        }
        ref.invalidate(summaryProvider);
      })
      ..ensureVisualUpdate();
  }

  final taps = ref.watch(localNotifierProvider).taps.listen(openSummary);

  final rings = ref
      .watch(alarmSchedulerProvider)
      .onRing
      .listen((alarm) => router.go(Routes.alarmFor(alarm.reminderId)));

  ref.onDispose(() {
    disposed = true;
    unawaited(rings.cancel());
    unawaited(taps.cancel());
    router.dispose();
    authChanges.dispose();
  });
  return router;
});

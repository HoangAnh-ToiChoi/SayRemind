import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'constants/routes.dart';
import 'core/alarm/alarm_providers.dart';
import 'core/auth_storage/auth_providers.dart';
import 'screens/alarm/alarm_screen.dart';
import 'screens/login/login_screen.dart';
import 'screens/placeholder/placeholder_screen.dart';
import 'screens/reminder_form/reminder_form_screen.dart';
import 'screens/reminders/reminders_screen.dart';

/// Trả đường dẫn cần chuyển tới, hoặc null nếu được ở lại.
String? authRedirect(AuthStatus status, String location) {
  // Chuông đang kêu thì phải tắt được, kể cả khi phiên đã hết hạn
  if (location.startsWith(Routes.alarmPrefix)) return null;
  final onLogin = location == Routes.login;
  return switch (status) {
    AuthStatus.signedOut => onLogin ? null : Routes.login,
    AuthStatus.signedIn => onLogin ? Routes.home : null,
  };
}

GoRoute _placeholder(String path, String title) => GoRoute(
  path: path,
  builder: (context, state) => PlaceholderScreen(title: title),
);

final routerProvider = Provider<GoRouter>((ref) {
  // Báo cho router chạy lại redirect mà không phải dựng router mới
  final authChanges = ValueNotifier(ref.read(authStatusProvider));
  ref.listen(authStatusProvider, (_, next) => authChanges.value = next);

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
      _placeholder(Routes.permissions, 'Hướng dẫn quyền'),
      _placeholder(Routes.voice, 'Đang nghe'),
      // Phải đứng trước reminderDetail, nếu không "new" bị hiểu là id
      GoRoute(
        path: Routes.reminderNew,
        builder: (context, state) => const ReminderFormScreen(),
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
      _placeholder(Routes.summary, 'Tóm tắt buổi sáng'),
      _placeholder(Routes.settings, 'Cài đặt'),
      _placeholder(Routes.alarmCheck, 'Kiểm tra báo thức'),
    ],
  );

  final rings = ref
      .watch(alarmSchedulerProvider)
      .onRing
      .listen((alarm) => router.go(Routes.alarmFor(alarm.reminderId)));

  ref.onDispose(() {
    unawaited(rings.cancel());
    router.dispose();
    authChanges.dispose();
  });
  return router;
});

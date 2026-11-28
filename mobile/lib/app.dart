import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/auth_storage/auth_providers.dart';
import 'core/local_db/local_db_providers.dart';
import 'router.dart';
import 'theme/app_theme.dart';

class SayRemindApp extends ConsumerWidget {
  const SayRemindApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Đặt ở gốc app vì luôn còn sống: đăng xuất từ đâu (kể cả phiên hết hạn)
    // cũng xóa bản lưu, tài khoản sau không thấy lịch của tài khoản trước
    ref.listen(authStatusProvider, (_, status) {
      if (status == AuthStatus.signedOut) {
        unawaited(ref.read(reminderCacheProvider).clear());
      }
    });
    return MaterialApp.router(
      title: 'SayRemind',
      theme: AppTheme.light(),
      routerConfig: ref.watch(routerProvider),
      locale: const Locale('vi'),
      supportedLocales: const [Locale('vi')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}

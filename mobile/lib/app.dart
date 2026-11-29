import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/alarm/alarm_providers.dart';
import 'core/auth_storage/auth_providers.dart';
import 'core/color_choice/color_choice_provider.dart';
import 'core/session/local_data_wiper.dart';
import 'core/settings/settings_providers.dart';
import 'router.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

class SayRemindApp extends ConsumerWidget {
  const SayRemindApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(alarmBootstrapProvider);
    ref.watch(settingsBootstrapProvider);
    // Đặt ở gốc app vì luôn còn sống: đăng xuất từ đâu cũng xóa dữ liệu trên
    // máy. Hết phiên thì không xóa, báo thức đã đặt vẫn phải kêu
    ref.listen(authStatusProvider, (_, status) {
      if (status == AuthStatus.signedOut) {
        unawaited(ref.read(localDataWiperProvider)());
      }
    });
    // Đổi bảng màu trước khi dựng theme và các màn
    AppColors.use(ref.watch(colorChoiceProvider).palette);
    // Widget const và màn nằm phía sau không tự dựng lại khi cha dựng lại;
    // đánh dấu cả cây thì đổi màu ngay mà không mất màn đang mở
    ref.listen(colorChoiceProvider, (_, _) => _rebuildAll(context as Element));
    return MaterialApp.router(
      title: 'SayRemind',
      theme: AppTheme.light(),
      routerConfig: ref.watch(routerProvider),
      locale: const Locale('vi'),
      supportedLocales: const [Locale('vi')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }

  void _rebuildAll(Element element) => element.visitChildren((child) {
    child.markNeedsBuild();
    _rebuildAll(child);
  });
}

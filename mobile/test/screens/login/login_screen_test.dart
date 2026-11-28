import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/auth_storage/auth_providers.dart';
import 'package:sayremind/core/google_auth/google_auth_providers.dart';
import 'package:sayremind/core/local_db/local_db_providers.dart';
import 'package:sayremind/screens/login/login_screen.dart';
import 'package:sayremind/services/api_exception.dart';
import 'package:sayremind/services/auth_service.dart';
import 'package:sayremind/theme/app_theme.dart';

import '../../../preview/memory_reminder_store.dart';
import '../../helpers/fake_auth_storage.dart';
import '../../helpers/fake_google_auth.dart';

import 'package:sayremind/theme/app_icons.dart';

const buttonText = 'Tiếp tục với Google';
const policyText = 'Khi tiếp tục, bạn đồng ý với Chính sách quyền riêng tư.';

void main() {
  late FakeGoogleAuth google;
  late FakeAuthService service;

  setUp(() {
    google = FakeGoogleAuth();
    service = FakeAuthService();
  });

  Future<void> pumpScreen(WidgetTester tester, {double textScale = 1}) async {
    await tester.pumpWidget(
      ProviderScope(
        retry: (retryCount, error) => null,
        overrides: [
          authStorageProvider.overrideWithValue(FakeAuthStorage()),
          reminderStoreProvider.overrideWithValue(MemoryReminderStore()),
          googleAuthClientProvider.overrideWithValue(google),
          authServiceProvider.overrideWithValue(service),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child ?? const SizedBox(),
          ),
          home: const LoginScreen(),
        ),
      ),
    );
  }

  FilledButton googleButton(WidgetTester tester) => tester.widget<FilledButton>(
    find.descendant(
      of: find.byKey(LoginScreen.googleButtonKey),
      matching: find.byType(FilledButton),
    ),
  );

  testWidgets('hiện tiêu đề, 3 lợi ích, nút và dòng chính sách', (
    tester,
  ) async {
    await pumpScreen(tester);

    expect(find.text('Nói một câu.\nNhớ đúng giờ.'), findsOneWidget);
    expect(find.text('AI tự hiểu ngày, giờ, kiểu lặp'), findsOneWidget);
    expect(find.text('Bạn xem lại rồi mới lưu'), findsOneWidget);
    expect(find.text('Tóm tắt lịch mỗi sáng'), findsOneWidget);
    expect(find.byIcon(AppIcons.check), findsNWidgets(3));
    expect(find.text(buttonText), findsOneWidget);
    expect(find.text(policyText), findsOneWidget);
    expect(find.text('Thử lại'), findsNothing);
  });

  testWidgets('đang đăng nhập thì khóa nút và hiện vòng quay', (tester) async {
    final gate = Completer<String?>();
    google.result = () => gate.future;
    await pumpScreen(tester);

    await tester.tap(find.text(buttonText));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Đang đăng nhập…'), findsOneWidget);
    expect(googleButton(tester).onPressed, isNull);

    gate.complete(null);
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(googleButton(tester).onPressed, isNotNull);
    expect(find.text('Thử lại'), findsNothing);
  });

  testWidgets('lỗi thì hiện banner, bấm Thử lại đăng nhập lại', (tester) async {
    service.result = () async => throw ApiException.network;
    await pumpScreen(tester);

    await tester.tap(find.text(buttonText));
    await tester.pumpAndSettle();

    expect(find.text(ApiException.network.message), findsOneWidget);

    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();

    expect(google.calls, 2);
  });

  for (final scale in [1.0, 1.3]) {
    testWidgets('360x640, cỡ chữ $scale: không tràn kể cả khi có lỗi', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 640);
      addTearDown(tester.view.reset);
      service.result = () async => throw ApiException.network;

      await pumpScreen(tester, textScale: scale);
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.text(buttonText));
      await tester.pumpAndSettle();
      await tester.tap(find.text(buttonText));
      await tester.pumpAndSettle();
      expect(find.text(ApiException.network.message), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.text(policyText));
      await tester.pumpAndSettle();
      expect(find.text(policyText).hitTestable(), findsOneWidget);
    });
  }
}

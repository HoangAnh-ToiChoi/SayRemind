import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/auth_storage/auth_providers.dart';
import 'package:sayremind/core/google_auth/google_auth_providers.dart';
import 'package:sayremind/core/local_db/local_db_providers.dart';
import 'package:sayremind/core/profile/profile_providers.dart';
import 'package:sayremind/core/widgets/privacy_dialog.dart';
import 'package:sayremind/screens/login/login_screen.dart';
import 'package:sayremind/screens/login/widgets/app_logo.dart';
import 'package:sayremind/screens/login/widgets/consent_dialog.dart';
import 'package:sayremind/services/api_exception.dart';
import 'package:sayremind/services/auth_service.dart';
import 'package:sayremind/theme/app_theme.dart';

import '../../../preview/memory_profile_store.dart';
import '../../../preview/memory_reminder_store.dart';
import '../../helpers/fake_auth_storage.dart';
import '../../helpers/fake_google_auth.dart';
import '../../helpers/screen_sizes.dart';

const buttonText = 'Tiếp tục với Google';
const agreeText = 'Đồng ý, tiếp tục với Google';
const policyText = 'Khi tiếp tục, bạn đồng ý với Chính sách quyền riêng tư.';

/// Nguyên văn hộp giải thích đã được duyệt.
const consentCopy = [
  'Vì sao cần đăng nhập?',
  'Để lịch của bạn không mất theo chiếc điện thoại.',
  'Sao lưu',
  'Lịch lưu trên máy chủ theo tài khoản. Đổi máy hay cài lại vẫn còn.',
  'Bảo vệ dữ liệu',
  'Qua app, chỉ tài khoản của bạn mở được lịch của bạn.',
  'SayRemind cam kết',
  '• Không biết mật khẩu Google của bạn.',
  '• Không bán dữ liệu, không quảng cáo, không gắn công cụ theo dõi.',
  '• Bạn xóa được tài khoản và lịch trên máy chủ ngay trong Cài đặt.',
  'App nhận email, tên và ảnh đại diện Google. Khi dùng giọng nói, âm thanh '
      'có thể được dịch vụ nhận giọng nói của máy xử lý; câu bạn nói và các '
      'lịch gần đây được gửi tới AI Google Gemini.',
  'Xem chính sách quyền riêng tư',
  agreeText,
  'Để sau',
];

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
          profileStoreProvider.overrideWithValue(MemoryProfileStore()),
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
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  /// Bấm nút Google rồi đồng ý trong hộp, không đợi đăng nhập xong.
  Future<void> startSignIn(WidgetTester tester) async {
    await tap(tester, buttonText);
    await tester.ensureVisible(find.text(agreeText));
    await tester.pumpAndSettle();
    await tester.tap(find.text(agreeText));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  FilledButton googleButton(WidgetTester tester) => tester.widget<FilledButton>(
    find.descendant(
      of: find.byKey(LoginScreen.googleButtonKey),
      matching: find.byType(FilledButton),
    ),
  );

  testWidgets('hiện minh họa, tiêu đề, mô tả, nút và dòng chính sách', (
    tester,
  ) async {
    await pumpScreen(tester);

    expect(find.text('SayRemind'), findsOneWidget);
    expect(find.byType(AppLogo), findsOneWidget);
    expect(find.text('Nói một câu.\nNhớ đúng giờ.'), findsOneWidget);
    expect(
      find.text(
        'Nói ra việc cần nhớ, xem lại rồi bấm lưu. Tới giờ máy kêu như báo '
        'thức.',
      ),
      findsOneWidget,
    );
    expect(find.text('“Tối nay 8h nhắc tui đi ăn”'), findsOneWidget);
    expect(find.text('20:00'), findsOneWidget);
    expect(find.text(buttonText), findsOneWidget);
    expect(find.text('G'), findsOneWidget);
    expect(find.text(policyText), findsOneWidget);
    expect(find.text('Thử lại'), findsNothing);
  });

  testWidgets('bấm nút Google: giải thích trước, chưa đăng nhập', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tap(tester, buttonText);

    for (final line in consentCopy) {
      expect(find.text(line), findsOneWidget, reason: line);
    }
    expect(google.calls, 0);
  });

  testWidgets('Để sau: đóng hộp, không đăng nhập, bấm lại được', (
    tester,
  ) async {
    await pumpScreen(tester);
    await tap(tester, buttonText);

    await tap(tester, 'Để sau');

    expect(find.byType(ConsentDialog), findsNothing);
    expect(google.calls, 0);
    await tap(tester, buttonText);
    expect(find.byType(ConsentDialog), findsOneWidget);
  });

  testWidgets('đồng ý thì bắt đầu đăng nhập đúng một lần', (tester) async {
    final gate = Completer<String?>();
    google.result = () => gate.future;
    await pumpScreen(tester);
    await tap(tester, buttonText);
    await tester.ensureVisible(find.text(agreeText));
    await tester.pumpAndSettle();

    // Bấm đúp trong lúc hộp đang đóng
    await tester.tap(find.text(agreeText));
    await tester.tap(find.text(agreeText), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 400));

    expect(google.calls, 1);
    expect(find.byType(LoginScreen), findsOneWidget);
    gate.complete(null);
    await tester.pumpAndSettle();
  });

  testWidgets('bấm đúp nút Google chỉ mở một hộp', (tester) async {
    await pumpScreen(tester);
    await tester.ensureVisible(find.text(buttonText));
    await tester.pumpAndSettle();

    await tester.tap(find.text(buttonText));
    await tester.tap(find.text(buttonText), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.byType(ConsentDialog), findsOneWidget);
  });

  testWidgets('xem chính sách ngay trong hộp, đóng thì quay lại hộp', (
    tester,
  ) async {
    await pumpScreen(tester);
    await tap(tester, buttonText);

    await tap(tester, 'Xem chính sách quyền riêng tư');
    expect(find.byType(PrivacyDialog), findsOneWidget);
    await tap(tester, 'Đóng');

    expect(find.byType(PrivacyDialog), findsNothing);
    expect(find.byType(ConsentDialog), findsOneWidget);
  });

  testWidgets('đang đăng nhập thì khóa nút và hiện vòng quay', (tester) async {
    final gate = Completer<String?>();
    google.result = () => gate.future;
    await pumpScreen(tester);

    await startSignIn(tester);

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

    await startSignIn(tester);
    await tester.pumpAndSettle();

    expect(find.text(ApiException.network.message), findsOneWidget);

    // Đã đồng ý rồi nên không hỏi lại
    await tap(tester, 'Thử lại');

    expect(find.byType(ConsentDialog), findsNothing);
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

      await startSignIn(tester);
      await tester.pumpAndSettle();
      expect(find.text(ApiException.network.message), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.text(policyText));
      await tester.pumpAndSettle();
      expect(find.text(policyText).hitTestable(), findsOneWidget);
    });
  }

  testOnPhones('hộp giải thích: tới được mọi nút', (tester, size) async {
    await pumpScreen(tester, textScale: 1);
    await expectReachable(tester, find.text(buttonText));
    await tester.tap(find.text(buttonText));
    await tester.pumpAndSettle();

    for (final label in [
      'Vì sao cần đăng nhập?',
      'Xem chính sách quyền riêng tư',
      agreeText,
      'Để sau',
    ]) {
      await expectReachable(tester, find.text(label));
    }
    expect(find.text('Để sau').hitTestable(), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  });
}

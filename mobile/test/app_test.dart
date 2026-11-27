import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/app.dart';
import 'package:sayremind/constants/routes.dart';
import 'package:sayremind/core/auth_storage/auth_providers.dart';
import 'package:sayremind/router.dart';
import 'package:sayremind/screens/home/home_screen.dart';
import 'package:sayremind/screens/placeholder/placeholder_screen.dart';

void main() {
  Future<ProviderContainer> pumpApp(
    WidgetTester tester,
    AuthStatus status,
  ) async {
    final container = ProviderContainer(
      overrides: [initialAuthStatusProvider.overrideWithValue(status)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const SayRemindApp(),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('chưa đăng nhập mở màn đăng nhập, tiếng Việt', (tester) async {
    await pumpApp(tester, AuthStatus.signedOut);

    expect(find.byType(PlaceholderScreen), findsOneWidget);
    expect(find.text('Đăng nhập'), findsOneWidget);
    final context = tester.element(find.byType(PlaceholderScreen));
    expect(Localizations.localeOf(context), const Locale('vi'));
    // go_router phải nhận ra MaterialApp thì mới có chuyển trang kiểu Material
    expect(ModalRoute.of(context)?.settings, isA<MaterialPage<void>>());
  });

  testWidgets('hết phiên thì tự quay về màn đăng nhập', (tester) async {
    final container = await pumpApp(tester, AuthStatus.signedIn);
    expect(find.byType(HomeScreen), findsOneWidget);

    container.read(authStatusProvider.notifier).markSignedOut();
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsNothing);
    expect(find.text('Đăng nhập'), findsOneWidget);
  });

  testWidgets('/reminder/new không bị hiểu là lịch có id "new"', (
    tester,
  ) async {
    final container = await pumpApp(tester, AuthStatus.signedIn);

    container.read(routerProvider).go(Routes.reminderNew);
    await tester.pumpAndSettle();

    expect(find.text('Tạo lịch'), findsOneWidget);
  });
}

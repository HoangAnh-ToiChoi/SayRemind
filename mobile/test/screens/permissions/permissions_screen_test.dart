import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/auth_storage/auth_providers.dart';
import 'package:sayremind/core/permissions/app_permission.dart';
import 'package:sayremind/screens/guide/guide_screen.dart';
import 'package:sayremind/screens/permissions/permissions_screen.dart';
import 'package:sayremind/screens/reminders/reminders_screen.dart';

import '../../../preview/fake_permissions.dart';
import '../../helpers/fake_reminder_service.dart';
import '../../helpers/pump_app.dart';

void main() {
  testWidgets('đăng nhập lần đầu: đi 5 bước rồi về trang chủ', (tester) async {
    final permissions = FakePermissionGateway(
      missing: {AppPermission.microphone, AppPermission.battery},
    );
    final guide = MemoryGuideStore();
    final container = testContainer(
      service: FakeReminderService(),
      status: AuthStatus.signedOut,
      permissions: permissions,
      guide: guide,
    );
    await pumpApp(tester, container, small: true);
    await tester.pumpAndSettle();

    container.read(authStatusProvider.notifier).markSignedIn();
    await tester.pumpAndSettle();
    expect(find.byType(PermissionsScreen), findsOneWidget);
    expect(find.text('Cho phép dùng micro'), findsOneWidget);

    await tester.tap(find.text('Cho phép'));
    await tester.pumpAndSettle();
    expect(permissions.requested, [AppPermission.microphone]);
    expect(find.text('Quyền này đã bật.'), findsOneWidget);

    // 4 bước còn lại: ba quyền đã bật, bước pin chọn Để sau
    for (var step = 0; step < 4; step++) {
      await tester.tap(find.text('Tiếp tục'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Đừng để máy tắt app'), findsOneWidget);
    expect(guide.seen, isFalse);

    await tester.tap(find.text('Để sau'));
    await tester.pumpAndSettle();

    expect(guide.seen, isTrue);
    // Xong phần quyền thì sang hướng dẫn cách dùng
    expect(find.byType(GuideScreen), findsOneWidget);
    expect(guide.usageSeen, isFalse);

    await tester.tap(find.text('Bỏ qua'));
    await tester.pumpAndSettle();

    expect(guide.usageSeen, isTrue);
    expect(find.byType(RemindersScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('đã xem rồi thì mở app vào thẳng danh sách', (tester) async {
    final container = testContainer(
      service: FakeReminderService(),
      guide: MemoryGuideStore(seen: true),
    );
    await pumpApp(tester, container);
    await tester.pumpAndSettle();

    expect(find.byType(PermissionsScreen), findsNothing);
  });

  testWidgets('máy không trả lời thì có Thử lại', (tester) async {
    final permissions = FakePermissionGateway()
      ..failure = PlatformException(code: 'x');
    final container = testContainer(
      service: FakeReminderService(),
      permissions: permissions,
      guide: MemoryGuideStore(),
    );
    await pumpApp(tester, container);
    await tester.pumpAndSettle();
    expect(find.text('Thử lại'), findsOneWidget);

    permissions.failure = null;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();

    expect(find.text('Cho phép dùng micro'), findsOneWidget);
  });
}

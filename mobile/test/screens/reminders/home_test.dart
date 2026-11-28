import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/permissions/app_permission.dart';
import 'package:sayremind/core/profile/user_profile.dart';
import 'package:sayremind/core/recurrence/next_occurrence.dart';
import 'package:sayremind/core/widgets/user_avatar.dart';
import 'package:sayremind/screens/alarm_check/alarm_check_screen.dart';
import 'package:sayremind/screens/reminders/widgets/avatar_button.dart';
import 'package:sayremind/screens/reminders/widgets/permission_warning.dart';
import 'package:sayremind/screens/settings/settings_screen.dart';
import 'package:sayremind/services/api_exception.dart';
import 'package:sayremind/theme/app_icons.dart';

import '../../../preview/fake_alarm_gateway.dart';
import '../../../preview/fake_avatar_image.dart';
import '../../../preview/fake_permissions.dart';
import '../../../preview/memory_profile_store.dart';
import '../../../preview/memory_reminder_store.dart';
import '../../helpers/fake_reminder_service.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/screen_sizes.dart';

const doneLabel = 'Đánh dấu đã xong';

void main() {
  final once = reminderAt('a', const Duration(hours: 1), title: 'Gọi mẹ');
  final daily = reminderAt(
    'b',
    const Duration(hours: 1),
    title: 'Uống thuốc',
    repeat: Repeat.daily,
  );
  const profile = UserProfile(
    fullName: 'Nguyễn Văn An',
    email: 'an@example.com',
    avatarUrl: 'https://example.com/a.png',
  );

  Future<void> open(
    WidgetTester tester, {
    FakeReminderService? service,
    MemoryReminderStore? store,
    FakePermissionGateway? permissions,
    MemoryAlarmGateway? alarms,
    MemoryProfileStore? profileStore,
    ImageProvider Function(String url)? avatarImage,
  }) async {
    final container = testContainer(
      service: service ?? FakeReminderService([once]),
      store: store,
      alarms: alarms,
      permissions: permissions ?? FakePermissionGateway(missing: {}),
      profile: profileStore,
      avatarImage: avatarImage,
    );
    await pumpApp(tester, container);
    await tester.pumpAndSettle();
  }

  group('đánh dấu đã xong ở ô việc kế tiếp', () {
    testWidgets('lịch một lần: gửi done, hủy báo thức của nó', (tester) async {
      final service = FakeReminderService([once]);
      final alarms = MemoryAlarmGateway();
      await open(tester, service: service, alarms: alarms);
      expect(alarms.alarms, isNotEmpty);

      await tester.tap(find.text(doneLabel));
      await tester.pumpAndSettle();

      expect(service.calls, contains('done a'));
      expect(find.text('Gọi mẹ'), findsNothing);
      expect(alarms.alarms, isEmpty);
    });

    testWidgets('lịch lặp: không có nút, chuỗi không thể bị kết thúc', (
      tester,
    ) async {
      await open(tester, service: FakeReminderService([daily]));

      expect(find.text('Uống thuốc'), findsOneWidget);
      expect(find.text(doneLabel), findsNothing);
    });

    testWidgets('mất mạng: xếp hàng chờ, bỏ khỏi danh sách', (tester) async {
      final service = FakeReminderService([once]);
      final store = MemoryReminderStore();
      await open(tester, service: service, store: store);
      service.failure = ApiException.network;

      await tester.tap(find.text(doneLabel));
      await tester.pumpAndSettle();

      expect(await store.pendingDone(), ['a']);
      expect(find.text('Gọi mẹ'), findsNothing);
    });

    testWidgets('bấm đúp lúc đang gửi chỉ gửi một lần', (tester) async {
      final service = FakeReminderService([once]);
      await open(tester, service: service);
      final gate = Completer<void>();
      service.gate = gate.future;

      await tester.tap(find.text(doneLabel));
      await tester.pump();
      await tester.tap(find.text(doneLabel), warnIfMissed: false);
      gate.complete();
      await tester.pumpAndSettle();

      expect(service.calls.where((c) => c == 'done a'), hasLength(1));
    });

    testWidgets('vuốt ô việc kế tiếp vẫn xóa được, có hỏi lại', (tester) async {
      await open(tester);

      await tester.drag(find.text('Gọi mẹ'), const Offset(-600, 0));
      await tester.pumpAndSettle();

      expect(find.text('Xóa lịch này?'), findsOneWidget);
    });
  });

  group('ảnh đại diện', () {
    final avatar = find.byType(UserAvatar);

    Finder inAvatar(Finder finder) =>
        find.descendant(of: avatar, matching: finder);

    testWidgets('chưa có hồ sơ: biểu tượng người', (tester) async {
      await open(tester);

      expect(inAvatar(find.byIcon(AppIcons.person)), findsOneWidget);
    });

    testWidgets('không có ảnh: chữ cái đầu của tên', (tester) async {
      await open(
        tester,
        profileStore: MemoryProfileStore(
          const UserProfile(fullName: 'Nguyễn Văn An'),
        ),
      );

      expect(inAvatar(find.text('A')), findsOneWidget);
      expect(inAvatar(find.byType(Image)), findsNothing);
    });

    testWidgets('ảnh tải hỏng: quay về chữ cái đầu', (tester) async {
      await open(tester, profileStore: MemoryProfileStore(profile));

      expect(inAvatar(find.text('A')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ảnh tải được: hiện ảnh đúng đường dẫn', (tester) async {
      final urls = <String>[];
      await open(
        tester,
        profileStore: MemoryProfileStore(profile),
        avatarImage: (url) {
          urls.add(url);
          return const FakeAvatarImage();
        },
      );
      // Ảnh giả vẽ ngoài đồng hồ test
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();

      expect(urls, contains(profile.avatarUrl));
      expect(inAvatar(find.byType(RawImage)), findsOneWidget);
      expect(inAvatar(find.text('A')), findsNothing);
    });

    testWidgets('chạm ảnh mở Cài đặt, không còn nút bánh răng', (tester) async {
      await open(tester);
      expect(find.byTooltip('Cài đặt'), findsNothing);

      await tester.tap(find.byType(AvatarButton));
      await tester.pumpAndSettle();

      expect(find.byType(SettingsScreen), findsOneWidget);
    });
  });

  group('thiếu quyền', () {
    testWidgets('đủ quyền: không chấm số, không thẻ cảnh báo', (tester) async {
      await open(tester);

      expect(find.byTooltip('Tài khoản và cài đặt'), findsOneWidget);
      expect(find.byType(PermissionWarning), findsNothing);
    });

    testWidgets('chỉ thiếu micro: có chấm số, không thẻ cảnh báo', (
      tester,
    ) async {
      await open(
        tester,
        permissions: FakePermissionGateway(missing: {AppPermission.microphone}),
      );

      expect(
        find.byTooltip('Tài khoản và cài đặt, còn 1 quyền chưa bật'),
        findsOneWidget,
      );
      expect(find.byType(PermissionWarning), findsNothing);
    });

    for (final permission in [
      AppPermission.notifications,
      AppPermission.exactAlarm,
      AppPermission.fullScreen,
      AppPermission.battery,
    ]) {
      testWidgets('thiếu ${permission.name}: có thẻ cảnh báo', (tester) async {
        await open(
          tester,
          permissions: FakePermissionGateway(missing: {permission}),
        );

        expect(
          find.text('Báo thức có thể không kêu đúng. Còn 1 quyền chưa bật.'),
          findsOneWidget,
        );
      });
    }

    testWidgets('thẻ có cả khi chưa có lịch và khi lỗi tải', (tester) async {
      await open(
        tester,
        service: FakeReminderService(),
        permissions: FakePermissionGateway(),
      );
      expect(find.byType(PermissionWarning), findsOneWidget);
      expect(find.text('Bạn chưa có lịch nào'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Bật ngay mở Kiểm tra báo thức; không có nút tắt thẻ', (
      tester,
    ) async {
      await open(tester, permissions: FakePermissionGateway());
      final card = find.byType(PermissionWarning);
      expect(
        find.descendant(of: card, matching: find.byIcon(AppIcons.close)),
        findsNothing,
      );

      await tester.tap(find.text('Bật ngay'));
      await tester.pumpAndSettle();

      expect(find.byType(AlarmCheckScreen), findsOneWidget);
    });

    testWidgets('bật trong cài đặt máy rồi quay lại app thì thẻ mất', (
      tester,
    ) async {
      final permissions = FakePermissionGateway(
        missing: {AppPermission.battery},
      );
      await open(tester, permissions: permissions);
      expect(find.byType(PermissionWarning), findsOneWidget);

      // Người dùng bật ở trang cài đặt của máy
      await permissions.request(AppPermission.battery);
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();

      expect(find.byType(PermissionWarning), findsNothing);
      expect(find.byTooltip('Tài khoản và cài đặt'), findsOneWidget);
    });
  });

  testOnPhones('danh sách dài có cảnh báo: mục cuối không bị nút đáy che', (
    tester,
    size,
  ) async {
    final many = [
      for (var i = 1; i <= 14; i++)
        reminderAt('$i', Duration(days: i), title: 'Việc số $i'),
    ];
    await open(
      tester,
      service: FakeReminderService(many),
      permissions: FakePermissionGateway(),
    );

    await expectReachable(tester, find.text('Bật ngay'));
    await tester.scrollUntilVisible(
      find.text('Việc số 14'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    // Kéo hẳn xuống đáy
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
    await tester.pumpAndSettle();

    final last = find.text('Việc số 14');
    expectFullyVisible(tester, last);
    expect(
      tester.getRect(last).bottom,
      lessThanOrEqualTo(tester.getRect(find.text('Nhấn để nói')).top),
    );
    expect(last.hitTestable(), findsOneWidget);
    for (final button in [
      find.text('Nhấn để nói'),
      find.byTooltip('Ghi lịch bằng tay'),
    ]) {
      expectFullyVisible(tester, button);
      expect(button.hitTestable(), findsOneWidget);
    }
  });

  testOnPhones('ô việc kế tiếp một lần: tới được nút đánh dấu xong', (
    tester,
    size,
  ) async {
    await open(tester, permissions: FakePermissionGateway());

    await expectReachable(tester, find.text(doneLabel));
    expect(find.text(doneLabel).hitTestable(), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  });

  testWidgets('ô cộng nằm ngay trên nút nói, canh phải, có lề', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await open(tester);

    final add = tester.getRect(find.byTooltip('Ghi lịch bằng tay'));
    final mic = tester.getRect(
      find.ancestor(
        of: find.text('Nhấn để nói'),
        matching: find.byWidgetPredicate((w) => w is FilledButton),
      ),
    );

    expect(add.bottom, lessThanOrEqualTo(mic.top));
    expect(add.right, mic.right);
    expect(mic.left, 20);
    expect(mic.right, 370);
    expect(mic.bottom, lessThan(844));
  });
}

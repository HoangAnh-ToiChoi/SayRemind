import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/constants/routes.dart';
import 'package:sayremind/core/permissions/app_permission.dart';
import 'package:sayremind/core/permissions/permission_content.dart';
import 'package:sayremind/core/widgets/skeleton_card.dart';
import 'package:sayremind/screens/guide/guide_screen.dart';
import 'package:sayremind/screens/settings/settings_screen.dart';
import 'package:sayremind/router.dart';
import 'package:sayremind/screens/alarm_check/alarm_check_screen.dart';
import 'package:sayremind/screens/reminders/reminders_screen.dart';
import 'package:sayremind/constants/privacy.dart';
import 'package:sayremind/services/api_exception.dart';

import '../../../preview/fake_local_notifier.dart';
import '../../../preview/fake_permissions.dart';
import '../../../preview/memory_settings_store.dart';
import '../../helpers/fake_reminder_service.dart';
import '../../helpers/fake_settings_service.dart';
import '../../helpers/pump_app.dart';

import 'package:sayremind/theme/app_icons.dart';

void main() {
  late FakeSettingsService service;
  late MemorySettingsStore store;
  late FakeLocalNotifier notifier;

  setUp(() {
    service = FakeSettingsService();
    store = MemorySettingsStore();
    notifier = FakeLocalNotifier();
  });

  Future<ProviderContainer> open(
    WidgetTester tester, {
    Set<AppPermission> missing = const {},
  }) async {
    final container = testContainer(
      service: FakeReminderService(),
      settings: service,
      settingsStore: store,
      notifier: notifier,
      permissions: FakePermissionGateway(missing: missing),
    );
    await pumpApp(tester, container);
    await tester.pumpAndSettle();
    unawaited(container.read(routerProvider).push(Routes.settings));
    await tester.pumpAndSettle();
    return container;
  }

  Finder toggle() => find.byType(Switch);

  Future<void> tapRow(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  /// Bật tắt và giờ tóm tắt nằm trong hộp mở từ dòng này.
  Future<void> openSummary(WidgetTester tester) =>
      tapRow(tester, 'Tóm tắt buổi sáng');

  test('quyền riêng tư nói cả âm thanh khi nhận giọng nói', () {
    expect(
      privacyPoints.where(
        (line) =>
            line.contains('âm thanh') && line.contains('Nhận dạng giọng nói'),
      ),
      hasLength(1),
    );
  });

  for (final route in [Routes.settings, Routes.alarmCheck]) {
    testWidgets('mở thẳng $route: có nút về trang chủ', (tester) async {
      final container = await open(tester);
      container.read(routerProvider).go(route);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Về trang chủ'));
      await tester.pumpAndSettle();

      expect(find.byType(RemindersScreen), findsOneWidget);
    });
  }

  testWidgets('mở bằng push thì giữ nút quay lại thường', (tester) async {
    await open(tester);

    expect(find.byTooltip('Về trang chủ'), findsNothing);
    expect(find.byType(BackButton), findsOneWidget);
  });

  testWidgets('có dữ liệu: giờ nhắc, công tắc đang bật', (tester) async {
    service.value = sampleUserSettings.copyWith(summaryHour: 6);
    await open(tester);

    expect(find.text('06:00 · đang bật'), findsOneWidget);
    await openSummary(tester);
    expect(find.text('06:00'), findsOneWidget);
    expect(tester.widget<Switch>(toggle()).value, isTrue);
  });

  testWidgets('đang tải: khung chờ, vẫn có Đăng xuất', (tester) async {
    final gate = Completer<void>();
    service.gate = gate.future;
    await open(tester);

    expect(find.text('Đang tải…'), findsOneWidget);
    expect(find.text('Đăng xuất'), findsOneWidget);
    await openSummary(tester);
    expect(find.byType(SkeletonCard), findsWidgets);
    expect(toggle(), findsNothing);
    gate.complete();
    await tester.pumpAndSettle();
    expect(toggle(), findsOneWidget);
  });

  testWidgets('lỗi tải: Thử lại tải được; các mục khác vẫn dùng được', (
    tester,
  ) async {
    service.failure = ApiException.network;
    await open(tester);

    expect(find.text('Chưa tải được'), findsOneWidget);
    expect(find.text('Xem tất cả quyền (5 đã bật)'), findsOneWidget);
    expect(find.text('Đăng xuất'), findsOneWidget);
    await openSummary(tester);
    expect(find.text(ApiException.network.message), findsOneWidget);

    service.failure = null;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(toggle(), findsOneWidget);
  });

  testWidgets('tắt tóm tắt: gửi lên server, hủy thông báo đã hẹn', (
    tester,
  ) async {
    await open(tester);
    await openSummary(tester);
    expect(notifier.scheduled, isNotEmpty);

    await tester.tap(toggle());
    await tester.pumpAndSettle();

    expect(service.changes, [
      {'summary_enabled': false},
    ]);
    expect(tester.widget<Switch>(toggle()).value, isFalse);
    expect(store.value?.summaryEnabled, isFalse);
    expect(notifier.scheduled, isEmpty);
  });

  testWidgets('đổi giờ: chọn bằng bộ chọn giờ rồi hẹn lại thông báo', (
    tester,
  ) async {
    await open(tester);
    await openSummary(tester);

    await tester.tap(find.text('Giờ nhắc'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(AppIcons.keyboard));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '08');
    await tester.enterText(find.byType(TextField).last, '15');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(service.changes, [
      {'summary_time': '08:15'},
    ]);
    expect(find.text('08:15'), findsOneWidget);
    // Dòng ngoài hộp cũng đổi theo
    expect(find.text('08:15 · đang bật'), findsOneWidget);
    // 08:15 giờ VN là 01:15 UTC
    expect(
      notifier.scheduled.values.map((n) => (n.at.hour, n.at.minute)).toSet(),
      {(1, 15)},
    );
  });

  testWidgets('đang lưu thì khóa công tắc; lưu lỗi giữ giá trị cũ, thử lại', (
    tester,
  ) async {
    await open(tester);
    await openSummary(tester);
    final gate = Completer<void>();
    service.gate = gate.future;

    await tester.tap(toggle());
    await tester.pump();
    await tester.tap(toggle(), warnIfMissed: false);
    service.updateFailure = ApiException.network;
    gate.complete();
    await tester.pumpAndSettle();

    expect(service.changes, hasLength(1));
    expect(tester.widget<Switch>(toggle()).value, isTrue);
    expect(find.text(ApiException.network.message), findsOneWidget);

    service.updateFailure = null;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(toggle()).value, isFalse);
  });

  testWidgets('thiếu quyền: nói thiếu thì mất gì, bấm Bật để xin quyền', (
    tester,
  ) async {
    await open(tester, missing: {AppPermission.battery});

    expect(find.text('Còn 1 quyền chưa bật'), findsOneWidget);
    expect(
      find.text(permissionContent(AppPermission.battery).consequence),
      findsOneWidget,
    );
    expect(find.text('Xem tất cả quyền (4 đã bật)'), findsOneWidget);
    await tapRow(tester, 'Bật');

    // Bật xong thì thẻ cảnh báo biến mất
    expect(find.textContaining('quyền chưa bật'), findsNothing);
    expect(find.text('Xem tất cả quyền (5 đã bật)'), findsOneWidget);
  });

  testWidgets('dòng xem tất cả quyền mở Kiểm tra báo thức', (tester) async {
    await open(tester, missing: {AppPermission.battery});

    await tapRow(tester, 'Xem tất cả quyền (4 đã bật)');

    expect(find.byType(AlarmCheckScreen), findsOneWidget);
  });

  testWidgets('đủ quyền: không có thẻ cảnh báo', (tester) async {
    await open(tester);

    expect(find.textContaining('quyền chưa bật'), findsNothing);
    expect(find.text('Xem tất cả quyền (5 đã bật)'), findsOneWidget);
  });

  testWidgets('xem lại hướng dẫn: xong hoặc bỏ qua đều về Cài đặt', (
    tester,
  ) async {
    await open(tester);
    await tapRow(tester, 'Xem lại hướng dẫn');
    expect(find.byType(GuideScreen), findsOneWidget);
    await tester.tap(find.text('Bỏ qua'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);

    await tapRow(tester, 'Xem lại hướng dẫn');
    for (final label in ['Tiếp theo', 'Tiếp theo', 'Bắt đầu dùng']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    expect(find.byType(GuideScreen), findsNothing);
    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets('dòng thử kêu đặt chuông thử', (tester) async {
    await open(tester);

    await tapRow(tester, 'Thử kêu sau 10 giây');

    expect(find.textContaining('sau 10 giây. Thử khóa'), findsOneWidget);
  });

  testWidgets('đầu trang đứng yên khi cuộn', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    addTearDown(tester.view.reset);
    await open(tester);
    final before = tester.getRect(find.text('Cài đặt'));

    await tester.ensureVisible(find.text('Xóa tài khoản'));
    await tester.pumpAndSettle();

    expect(tester.getRect(find.text('Cài đặt')), before);
  });

  testWidgets('chính sách quyền riêng tư mở được và đóng được', (tester) async {
    await open(tester);

    await tester.ensureVisible(find.text('Chính sách quyền riêng tư'));
    await tester.tap(find.text('Chính sách quyền riêng tư'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Gemini'), findsOneWidget);
    await tester.tap(find.text('Đóng'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Gemini'), findsNothing);
  });
}

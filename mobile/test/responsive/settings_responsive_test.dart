import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/constants/routes.dart';
import 'package:sayremind/core/alarm/alarm_prefs.dart';
import 'package:sayremind/core/permissions/app_permission.dart';
import 'package:sayremind/core/profile/user_profile.dart';
import 'package:sayremind/core/recurrence/next_occurrence.dart';
import 'package:sayremind/core/widgets/delete_confirm_dialog.dart';
import 'package:sayremind/core/widgets/skeleton_card.dart';
import 'package:sayremind/router.dart';
import 'package:sayremind/core/widgets/privacy_dialog.dart';
import 'package:sayremind/services/ai_service.dart';
import 'package:sayremind/services/api_exception.dart';

import '../../preview/fake_alarm_sound_device.dart';
import '../../preview/fake_permissions.dart';
import '../../preview/memory_profile_store.dart';
import '../../preview/memory_reminder_store.dart';
import '../helpers/fake_ai_service.dart';
import '../helpers/fake_google_auth.dart';
import '../helpers/fake_reminder_service.dart';
import '../helpers/fake_settings_service.dart';
import '../helpers/pump_app.dart';
import '../helpers/screen_sizes.dart';

const longTitle =
    'Đóng tiền điện, tiền nước và tiền mạng của phòng trọ trước khi bị cắt';

void main() {
  final items = [
    for (var i = 1; i <= 4; i++)
      reminderAt('$i', Duration(hours: i), title: '$longTitle $i'),
  ];
  final daily = DailySummary(
    text:
        'Hôm nay bạn có bốn việc, việc đầu tiên là đóng tiền điện lúc 13:00. '
        'Nhớ chuẩn bị tiền mặt và hóa đơn của tháng trước.',
    items: [
      for (final item in items)
        (id: item.id, title: item.title, time: item.remindAt),
    ],
  );

  Future<ProviderContainer> open(
    WidgetTester tester,
    String route, {
    FakeSettingsService? settings,
    FakeAiService? ai,
    FakeAuthService? auth,
    MemoryReminderStore? store,
    FakeAlarmSoundDevice? soundDevice,
    bool settle = true,
  }) async {
    final container = testContainer(
      service: FakeReminderService(items),
      store: store ?? MemoryReminderStore(items),
      settings: settings,
      auth: auth,
      soundDevice: soundDevice,
      ai: ai ?? (FakeAiService()..daily = daily),
      permissions: FakePermissionGateway(missing: {AppPermission.battery}),
    );
    await pumpApp(tester, container);
    await tester.pumpAndSettle();
    unawaited(container.read(routerProvider).push(route));
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }
    return container;
  }

  void expectUsable(WidgetTester tester, Finder finder) {
    expectFullyVisible(tester, finder);
    expect(finder.hitTestable(), findsOneWidget);
  }

  Future<void> expectTappable(WidgetTester tester, Finder finder) async {
    await expectReachable(tester, finder);
    expect(finder.hitTestable(), findsOneWidget);
  }

  Future<void> tapInto(WidgetTester tester, Finder finder) async {
    await expectTappable(tester, finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testOnPhones('tóm tắt có dữ liệu: nút mic luôn dùng được', (
    tester,
    size,
  ) async {
    await open(tester, Routes.summary);

    expectUsable(tester, find.text('Nhấn để nói').last);
    await expectTappable(tester, find.text('Đọc lại'));
    await tester.scrollUntilVisible(
      find.text('$longTitle 4'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await expectReachable(tester, find.text('$longTitle 4'));
  });

  testOnPhones('tóm tắt đang tải', (tester, size) async {
    final gate = Completer<void>();
    await open(
      tester,
      Routes.summary,
      ai: FakeAiService()..gate = gate.future,
      settle: false,
    );

    expect(find.byType(SkeletonList), findsOneWidget);
    expectUsable(tester, find.text('Nhấn để nói').last);
    gate.complete();
    await tester.pumpAndSettle();
  });

  testOnPhones('tóm tắt trống', (tester, size) async {
    await open(tester, Routes.summary, ai: FakeAiService());

    await expectTappable(tester, find.text('Đọc lại'));
    expectUsable(tester, find.text('Nhấn để nói').last);
  });

  testOnPhones('tóm tắt AI lỗi, đọc bản lưu: tới được Thử lại', (
    tester,
    size,
  ) async {
    await open(
      tester,
      Routes.summary,
      ai: FakeAiService()..failure = ApiException.network,
    );

    await expectTappable(tester, find.text('Thử lại'));
    expectUsable(tester, find.text('Nhấn để nói').last);
  });

  testOnPhones('tóm tắt lỗi, không có bản lưu', (tester, size) async {
    final container = testContainer(
      service: FakeReminderService(),
      ai: FakeAiService()..failure = ApiException.network,
    );
    await pumpApp(tester, container);
    await tester.pumpAndSettle();
    unawaited(container.read(routerProvider).push(Routes.summary));
    await tester.pumpAndSettle();

    await expectTappable(tester, find.text('Thử lại'));
    expectUsable(tester, find.text('Nhấn để nói').last);
  });

  testOnPhones('cài đặt có dữ liệu: tới được mọi mục', (tester, size) async {
    await open(tester, Routes.settings);

    for (final label in [
      'Tóm tắt buổi sáng',
      'Chuông báo thức',
      'Kiểu báo',
      'Thử kêu sau 10 giây',
      'Còn 1 quyền chưa bật',
      'Bật',
      'Xem tất cả quyền (4 đã bật)',
      'Xem lại hướng dẫn',
      'Chính sách quyền riêng tư',
      'Đăng xuất',
      'Xóa tài khoản',
    ]) {
      await expectTappable(tester, find.text(label));
    }
  });

  testOnPhones('tên chuông dài và hộp chọn kiểu báo', (tester, size) async {
    final device = FakeAlarmSoundDevice()
      ..next = () async => const AlarmSound.custom(
        title: longTitle,
        path: '/p',
        sourceUri: 'content://1',
      );
    await open(tester, Routes.settings, soundDevice: device);
    await tapInto(tester, find.text('Chuông báo thức'));
    await expectReachable(tester, find.text(longTitle));

    await tapInto(tester, find.text('Kiểu báo'));
    for (final label in ['Chỉ chuông', 'Chỉ rung', 'Đóng']) {
      await expectTappable(tester, find.text(label));
    }
    await tapInto(tester, find.text('Chỉ rung'));

    await expectReachable(tester, find.textContaining('không phát khi'));
  });

  testOnPhones('cài đặt đang tải', (tester, size) async {
    final gate = Completer<void>();
    await open(
      tester,
      Routes.settings,
      settings: FakeSettingsService()..gate = gate.future,
      settle: false,
    );

    await tester.ensureVisible(find.text('Xóa tài khoản'));
    await tester.pump();
    expectUsable(tester, find.text('Xóa tài khoản'));
    await tester.ensureVisible(find.text('Tóm tắt buổi sáng'));
    await tester.pump();
    await tester.tap(find.text('Tóm tắt buổi sáng'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(SkeletonCard), findsWidgets);
    gate.complete();
    await tester.pumpAndSettle();
  });

  testOnPhones('cài đặt lỗi: Thử lại và Đăng xuất dùng được', (
    tester,
    size,
  ) async {
    await open(
      tester,
      Routes.settings,
      settings: FakeSettingsService()..failure = ApiException.network,
    );

    await expectTappable(tester, find.text('Đăng xuất'));
    await tapInto(tester, find.text('Tóm tắt buổi sáng'));
    await expectTappable(tester, find.text('Thử lại'));
    await expectTappable(tester, find.text('Đóng'));
  });

  testOnPhones('bộ chọn giờ nhắc: bấm được OK', (tester, size) async {
    await open(tester, Routes.settings);

    await tapInto(tester, find.text('Tóm tắt buổi sáng'));
    await tapInto(tester, find.text('Giờ nhắc'));

    await tapInto(tester, find.text('OK'));
  });

  testOnPhones('hộp đăng xuất có hàng chờ, đang chạy', (tester, size) async {
    final store = MemoryReminderStore(items);
    final gate = Completer<void>();
    await open(
      tester,
      Routes.settings,
      store: store,
      auth: FakeAuthService()..gate = gate.future,
    );
    await store.addPendingDone('cu');
    await tapInto(tester, find.text('Đăng xuất'));

    await expectReachable(tester, find.textContaining('chưa gửi'));
    await expectTappable(tester, find.text('Ở lại'));
    final confirm = find.text('Đăng xuất').last;
    await tester.ensureVisible(confirm);
    await tester.tap(confirm);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.ensureVisible(find.text('Đang đăng xuất…'));
    await tester.pump();
    expectFullyVisible(tester, find.text('Đang đăng xuất…'));
    gate.complete();
    await tester.pumpAndSettle();
  });

  testOnPhones('hộp xóa tài khoản: cả hai bước và khi lỗi', (
    tester,
    size,
  ) async {
    await open(
      tester,
      Routes.settings,
      auth: FakeAuthService()..failure = ApiException.network,
    );
    await tapInto(tester, find.text('Xóa tài khoản'));
    await expectTappable(tester, find.text('Giữ lại'));
    await tapInto(tester, find.text('Tiếp tục'));

    await tapInto(tester, find.byType(Checkbox));
    await tapInto(tester, find.text('Xóa vĩnh viễn'));

    await expectReachable(tester, find.text(ApiException.network.message));
    await expectTappable(tester, find.text('Xóa vĩnh viễn'));
    await expectTappable(tester, find.text('Giữ lại'));
  });

  testOnPhones('hộp quyền riêng tư có liên kết: tới được hai nút', (
    tester,
    size,
  ) async {
    await open(tester, Routes.settings);
    final context = tester.element(find.byType(Scaffold).last);
    unawaited(
      showDialog<void>(
        context: context,
        builder: (_) => const PrivacyDialog(
          url: 'https://example.com/sayremind/chinh-sach-quyen-rieng-tu',
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectTappable(tester, find.text('Sao chép liên kết'));
    await expectTappable(tester, find.text('Đóng'));
  });

  testOnPhones('hộp xóa bằng giọng có câu đã nói dài', (tester, size) async {
    await open(tester, Routes.settings);
    final context = tester.element(find.byType(Scaffold).last);
    unawaited(
      showDialog<void>(
        context: context,
        builder: (_) => DeleteReminderDialog(
          heard:
              'Xóa giúp tôi cái lịch đóng tiền điện, tiền nước và tiền '
              'mạng của phòng trọ vào cuối tuần này',
          title: longTitle,
          when: 'T7 28/11, 13:00',
          repeat: Repeat.monthly,
          onKeep: () {},
          onDelete: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectReachable(tester, find.textContaining('Bạn nói'));
    await expectTappable(tester, find.text('Giữ lại'));
    await expectTappable(tester, find.text('Xóa'));
  });

  testOnPhones('cài đặt thiếu mọi quyền, tên và email dài', (
    tester,
    size,
  ) async {
    final container = testContainer(
      service: FakeReminderService(),
      permissions: FakePermissionGateway(missing: {...AppPermission.values}),
      profile: MemoryProfileStore(
        const UserProfile(
          fullName: 'Nguyễn Trần Hoàng Phương Thảo Quỳnh Anh',
          email: 'nguyentranhoangphuongthaoquynhanh@example.com',
        ),
      ),
    );
    await pumpApp(tester, container);
    await tester.pumpAndSettle();
    unawaited(container.read(routerProvider).push(Routes.settings));
    await tester.pumpAndSettle();

    await expectReachable(tester, find.textContaining('Nguyễn Trần'));
    await expectReachable(tester, find.textContaining('@example.com'));
    await expectReachable(tester, find.text('Còn 5 quyền chưa bật'));
    final last = find.text('Bật').last;
    await tester.ensureVisible(last);
    await tester.pumpAndSettle();
    expect(last.hitTestable(), findsOneWidget);
    await expectReachable(tester, find.textContaining('Bấm Bật mà máy'));
    await expectTappable(tester, find.text('Xóa tài khoản'));
    expectFullyVisible(tester, find.text('Cài đặt'));
  });
}

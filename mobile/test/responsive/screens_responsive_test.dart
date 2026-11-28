import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/constants/routes.dart';
import 'package:sayremind/core/auth_storage/auth_providers.dart';
import 'package:sayremind/core/recurrence/next_occurrence.dart';
import 'package:sayremind/core/widgets/delete_confirm_dialog.dart';
import 'package:sayremind/router.dart';
import 'package:sayremind/screens/login/login_screen.dart';
import 'package:sayremind/services/api_exception.dart';

import '../../preview/memory_reminder_store.dart';
import '../helpers/fake_reminder_service.dart';
import '../helpers/pump_app.dart';
import '../helpers/screen_sizes.dart';

const longTitle =
    'Đóng tiền điện, tiền nước và tiền mạng của phòng trọ trước khi bị cắt';

/// Phần nhập của form phải còn ít nhất chừng này, không bị ép còn một khe.
const minFormHeight = 100.0;

void main() {
  final items = [
    reminderAt('a', const Duration(hours: 1), title: longTitle),
    reminderAt('b', const Duration(hours: -1), title: 'Gửi hồ sơ'),
    reminderAt('c', const Duration(days: 3), repeat: Repeat.weekly),
  ];

  Future<ProviderContainer> open(
    WidgetTester tester, {
    String? route,
    AuthStatus status = AuthStatus.signedIn,
    FakeReminderService? service,
    MemoryReminderStore? store,
  }) async {
    final container = testContainer(
      service: service ?? FakeReminderService(items),
      store: store,
      status: status,
    );
    await pumpApp(tester, container);
    await tester.pumpAndSettle();
    if (route != null) {
      unawaited(container.read(routerProvider).push(route));
      await tester.pumpAndSettle();
    }
    return container;
  }

  void expectUsable(WidgetTester tester, Finder finder) {
    expectFullyVisible(tester, finder);
    expect(finder.hitTestable(), findsOneWidget);
  }

  testOnPhones('đăng nhập (hết phiên): tới được nút Google', (
    tester,
    size,
  ) async {
    await open(tester, status: AuthStatus.expired);

    final button = find.byKey(LoginScreen.googleButtonKey);
    await expectReachable(tester, button);
    expect(button.hitTestable(), findsOneWidget);
    await expectReachable(tester, find.textContaining('Chính sách'));
  });

  testOnPhones('danh sách: nút mic dùng được, tới được lịch cuối', (
    tester,
    size,
  ) async {
    await open(tester);

    expectUsable(tester, find.text('Nhấn để nói'));
    expectUsable(tester, find.byTooltip('Ghi lịch bằng tay'));
    await tester.scrollUntilVisible(
      find.text('Lịch c'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await expectReachable(tester, find.text('Lịch c'));
    if (size.width > size.height) {
      // Nằm ngang: đầu trang cuộn đi, danh sách còn đủ chỗ
      final list = tester.getRect(find.byType(Scrollable).first);
      expect(list.height, greaterThanOrEqualTo(size.height * 0.65));
    }
  });

  testOnPhones('danh sách lỗi đồng bộ: tới được Thử lại', (tester, size) async {
    await open(
      tester,
      service: FakeReminderService()..failure = ApiException.network,
      store: MemoryReminderStore([items.first]),
    );

    await expectReachable(tester, find.text('Thử lại'));
    expectUsable(tester, find.text('Nhấn để nói'));
  });

  testOnPhones('danh sách rỗng', (tester, size) async {
    await open(tester, service: FakeReminderService());

    await expectReachable(tester, find.text('Bạn chưa có lịch nào'));
    expectUsable(tester, find.text('Nhấn để nói'));
  });

  testOnPhones('form sửa: tới được mọi ô, nút Lưu dùng được', (
    tester,
    size,
  ) async {
    await open(tester, route: Routes.reminderEdit('a'));

    expectUsable(tester, find.text('Lưu lịch'));
    for (final label in ['Nội dung', 'Hằng tháng', 'Xóa lịch']) {
      await expectReachable(tester, find.text(label));
    }
    expectUsable(tester, find.text('Xóa lịch'));
  });

  testOnPhones('form lỗi lưu: vẫn thử lại, lưu và nhập được', (
    tester,
    size,
  ) async {
    final service = FakeReminderService(items);
    await open(tester, route: Routes.reminderNew, service: service);
    await tester.enterText(find.byKey(const Key('titleField')), 'Gọi mẹ');
    service.failure = ApiException.network;
    await tester.tap(find.text('Lưu lịch'));
    await tester.pumpAndSettle();

    await expectReachable(tester, find.text('Thử lại'));
    expectUsable(tester, find.text('Lưu lịch'));
    await expectReachable(tester, find.text('Hằng tháng'));
    final fields = tester.getRect(
      find
          .ancestor(
            of: find.text('Hằng tháng'),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(fields.height, greaterThanOrEqualTo(minFormHeight));
  });

  testOnPhones('hướng dẫn quyền: nút chính dùng được mỗi bước', (
    tester,
    size,
  ) async {
    await open(tester, route: Routes.permissions);

    for (var step = 0; step < 5; step++) {
      final primary = find.byType(FilledButton);
      expectUsable(tester, primary);
      final skip = find.text('Để sau').hitTestable();
      await tester.tap(skip.evaluate().isEmpty ? primary : skip);
      await tester.pumpAndSettle();
    }
  });

  testOnPhones('kiểm tra báo thức: tới được mục cuối, nút thử dùng được', (
    tester,
    size,
  ) async {
    await open(tester, route: Routes.alarmCheck);

    expectUsable(tester, find.text('Thử kêu sau 10 giây'));
    await tester.scrollUntilVisible(
      find.text('Bỏ tối ưu pin'),
      80,
      scrollable: find.byType(Scrollable).last,
    );
    await expectReachable(tester, find.text('Bật').last);
  });

  testOnPhones('hộp hỏi xóa: tới được hai nút', (tester, size) async {
    await open(tester);
    final context = tester.element(find.byType(Scaffold).first);
    unawaited(
      confirmDeleteReminder(
        context,
        title: longTitle,
        when: 'T7 28/11, 13:00',
        repeat: Repeat.monthly,
      ),
    );
    await tester.pumpAndSettle();

    for (final label in ['Giữ lại', 'Xóa']) {
      await expectReachable(tester, find.text(label));
      expect(find.text(label).hitTestable(), findsOneWidget);
    }
  });
}

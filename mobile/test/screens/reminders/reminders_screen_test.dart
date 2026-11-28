import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/auth_storage/auth_providers.dart';
import 'package:sayremind/core/recurrence/next_occurrence.dart';
import 'package:sayremind/screens/reminder_form/reminder_form_screen.dart';
import 'package:sayremind/core/widgets/skeleton_card.dart';
import 'package:sayremind/services/api_exception.dart';

import '../../../preview/memory_reminder_store.dart';
import '../../helpers/fake_reminder_service.dart';
import '../../helpers/pump_app.dart';

const errorTitle = 'Không tải được lịch mới';
const cacheMessage = 'Đang hiện bản lưu trên máy. Báo thức vẫn kêu đúng giờ.';

void main() {
  final dentist = reminderAt(
    'nhaSi',
    const Duration(hours: 3),
    title: 'Đi nha sĩ',
  );
  final missed = reminderAt(
    'lo',
    const Duration(hours: -2),
    title: 'Gửi hồ sơ',
  );
  final long = reminderAt(
    'dai',
    const Duration(days: 9),
    title: 'Đóng tiền điện, tiền nước và tiền mạng phòng trọ trước hạn',
    repeat: Repeat.monthly,
  );

  testWidgets('đang tải: khung chờ, vẫn có tiêu đề và nút', (tester) async {
    final service = FakeReminderService()..gate = Completer<void>().future;
    await pumpApp(tester, testContainer(service: service));
    await tester.pump();

    expect(find.byType(SkeletonCard), findsWidgets);
    expect(find.text('Hôm nay'), findsOneWidget);
    expect(find.text('Thứ Bảy, 28 tháng 11'), findsOneWidget);
    expect(find.text('Nhấn để nói'), findsOneWidget);
  });

  testWidgets('rỗng', (tester) async {
    await pumpApp(tester, testContainer(service: FakeReminderService()));
    await tester.pumpAndSettle();

    expect(find.text('Bạn chưa có lịch nào'), findsOneWidget);
    expect(find.byType(SkeletonCard), findsNothing);
  });

  testWidgets('lỗi khi chưa có bản lưu: banner, thử lại được', (tester) async {
    final service = FakeReminderService([dentist])
      ..failure = ApiException.network;
    await pumpApp(tester, testContainer(service: service));
    await tester.pumpAndSettle();

    expect(find.text(errorTitle), findsOneWidget);
    expect(find.text(ApiException.network.message), findsOneWidget);
    // Không có bản lưu thì không được nói là đang hiện bản lưu
    expect(find.text(cacheMessage), findsNothing);

    service.failure = null;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();

    expect(find.text('Đi nha sĩ'), findsOneWidget);
    expect(find.text(errorTitle), findsNothing);
  });

  testWidgets('lỗi khi có bản lưu: banner kèm lịch đã lưu', (tester) async {
    final service = FakeReminderService()..failure = ApiException.network;
    final store = MemoryReminderStore([dentist]);
    await pumpApp(tester, testContainer(service: service, store: store));
    await tester.pumpAndSettle();

    expect(find.text(errorTitle), findsOneWidget);
    expect(find.text(cacheMessage), findsOneWidget);
    expect(find.text('Đi nha sĩ'), findsOneWidget);
  });

  testWidgets('có dữ liệu: việc kế tiếp, nhóm, nhãn đã lỡ', (tester) async {
    final service = FakeReminderService([dentist, missed, long]);
    await pumpApp(tester, testContainer(service: service));
    await tester.pumpAndSettle();

    expect(find.text('VIỆC KẾ TIẾP'), findsOneWidget);
    expect(find.text('còn 3 giờ'), findsOneWidget);
    expect(find.text('15:00'), findsOneWidget);
    // Việc kế tiếp chỉ nằm ở ô lớn, không lặp lại bên dưới
    expect(find.text('Đi nha sĩ'), findsOneWidget);
    expect(find.text('Hôm nay · Một lần'), findsOneWidget);
    expect(find.text('Còn lại hôm nay'), findsNothing);
    expect(find.text('Đã lỡ'), findsOneWidget);
    expect(find.text('Sắp tới'), findsOneWidget);
    expect(find.text('Đã lỡ · Một lần'), findsOneWidget);
    expect(find.text('Hằng tháng'), findsOneWidget);
  });

  testWidgets('nút Xong của lịch đã lỡ', (tester) async {
    final service = FakeReminderService([missed]);
    await pumpApp(tester, testContainer(service: service));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Xong'));
    await tester.pumpAndSettle();

    expect(service.calls, contains('done lo'));
    expect(find.text('Gửi hồ sơ'), findsNothing);
  });

  testWidgets('vuốt thì hỏi lại; giữ lại thì không xóa', (tester) async {
    final service = FakeReminderService([dentist]);
    await pumpApp(tester, testContainer(service: service));
    await tester.pumpAndSettle();
    Future<void> swipe() async {
      await tester.drag(find.byType(Dismissible), const Offset(-600, 0));
      await tester.pumpAndSettle();
    }

    await swipe();
    expect(find.text('Xóa lịch này?'), findsOneWidget);
    await tester.tap(find.text('Giữ lại'));
    await tester.pumpAndSettle();
    expect(service.calls, ['list']);
    expect(find.text('Đi nha sĩ'), findsOneWidget);

    await swipe();
    await tester.tap(find.text('Xóa'));
    await tester.pumpAndSettle();
    expect(service.calls, ['list', 'delete nhaSi']);
    expect(find.text('Bạn chưa có lịch nào'), findsOneWidget);
  });

  testWidgets('hộp xóa tay của lịch lặp nói mọi lần sau cũng mất', (
    tester,
  ) async {
    final service = FakeReminderService([
      reminderAt('a', const Duration(hours: 2), repeat: Repeat.weekly),
    ]);
    await pumpApp(tester, testContainer(service: service));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(Dismissible), const Offset(-600, 0));
    await tester.pumpAndSettle();

    expect(find.textContaining('Lặp lại: Hằng tuần'), findsOneWidget);
    expect(find.textContaining('mọi lần nhắc sau này'), findsOneWidget);
  });

  testWidgets('xóa lỗi mạng: thẻ ở lại, báo kèm thử lại', (tester) async {
    final service = FakeReminderService([dentist]);
    await pumpApp(tester, testContainer(service: service));
    await tester.pumpAndSettle();
    service.failure = ApiException.network;

    await tester.drag(find.byType(Dismissible), const Offset(-600, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa'));
    await tester.pumpAndSettle();

    expect(find.text(ApiException.network.message), findsOneWidget);
    expect(find.text('Đi nha sĩ'), findsOneWidget);

    service.failure = null;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.text('Bạn chưa có lịch nào'), findsOneWidget);
  });

  testWidgets('kéo xuống làm mới', (tester) async {
    final service = FakeReminderService([dentist]);
    await pumpApp(tester, testContainer(service: service));
    await tester.pumpAndSettle();

    await tester.fling(find.text('VIỆC KẾ TIẾP'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    expect(service.calls, ['list', 'list']);
  });

  testWidgets('chạm thẻ mở form sửa, nút cộng mở form tạo', (tester) async {
    final service = FakeReminderService([dentist]);
    await pumpApp(tester, testContainer(service: service));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Đi nha sĩ'));
    await tester.pumpAndSettle();
    expect(find.text('Sửa lịch'), findsOneWidget);

    await tester.tap(find.byTooltip('Quay lại'));
    await tester.pumpAndSettle();
    expect(find.byType(ReminderFormScreen), findsNothing);

    await tester.tap(find.byTooltip('Ghi lịch bằng tay'));
    await tester.pumpAndSettle();
    expect(find.text('Thêm lịch'), findsOneWidget);
  });

  testWidgets('đăng xuất thì xóa bản lưu', (tester) async {
    final store = MemoryReminderStore();
    final container = testContainer(
      service: FakeReminderService([dentist]),
      store: store,
    );
    await pumpApp(tester, container);
    await tester.pumpAndSettle();
    expect(await store.readAll(), hasLength(1));

    container.read(authStatusProvider.notifier).markSignedOut();
    await tester.pumpAndSettle();

    expect(await store.readAll(), isEmpty);
  });

  group('360x640, cỡ chữ 1.3: không tràn, nút đủ 48dp', () {
    final cases = {
      'dữ liệu': () => FakeReminderService([dentist, missed, long]),
      'rỗng': FakeReminderService.new,
      'lỗi': () => FakeReminderService()..failure = ApiException.network,
    };
    for (final entry in cases.entries) {
      testWidgets(entry.key, (tester) async {
        await pumpApp(
          tester,
          testContainer(service: entry.value()),
          small: true,
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      });
    }

    testWidgets('hộp hỏi xóa', (tester) async {
      await pumpApp(
        tester,
        testContainer(service: FakeReminderService([long])),
        small: true,
      );
      await tester.pumpAndSettle();

      await tester.drag(find.byType(Dismissible), const Offset(-340, 0));
      await tester.pumpAndSettle();

      expect(find.text('Xóa lịch này?'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

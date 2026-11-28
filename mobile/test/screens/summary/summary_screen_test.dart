import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/constants/routes.dart';
import 'package:sayremind/core/auth_storage/auth_providers.dart';
import 'package:sayremind/core/notifications/summary_notification_scheduler.dart';
import 'package:sayremind/core/widgets/skeleton_card.dart';
import 'package:sayremind/router.dart';
import 'package:sayremind/screens/reminders/reminders_screen.dart';
import 'package:sayremind/screens/summary/summary_screen.dart';
import 'package:sayremind/screens/voice/voice_screen.dart';
import 'package:sayremind/services/ai_service.dart';
import 'package:sayremind/services/api_exception.dart';

import '../../../preview/fake_local_notifier.dart';
import '../../../preview/fake_speaker.dart';
import '../../../preview/memory_reminder_store.dart';
import '../../helpers/fake_ai_service.dart';
import '../../helpers/fake_reminder_service.dart';
import '../../helpers/pump_app.dart';

void main() {
  final dentist = reminderAt('a', const Duration(hours: 3), title: 'Nha sĩ');
  late FakeAiService ai;
  late FakeSpeaker speaker;
  late FakeLocalNotifier notifier;

  setUp(() {
    ai = FakeAiService()
      ..daily = DailySummary(
        text: 'Hôm nay bạn đi nha sĩ.',
        items: [(id: 'a', title: 'Nha sĩ', time: dentist.remindAt)],
      );
    speaker = FakeSpeaker();
    notifier = FakeLocalNotifier();
  });

  Future<ProviderContainer> open(
    WidgetTester tester, {
    bool cached = true,
    bool push = true,
    AuthStatus status = AuthStatus.signedIn,
  }) async {
    final container = testContainer(
      service: FakeReminderService(cached ? [dentist] : []),
      store: MemoryReminderStore(cached ? [dentist] : []),
      ai: ai,
      speaker: speaker,
      notifier: notifier,
      status: status,
    );
    await pumpApp(tester, container);
    await tester.pumpAndSettle();
    if (push) {
      unawaited(container.read(routerProvider).push(Routes.summary));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }
    return container;
  }

  testWidgets('có dữ liệu: hiện câu tóm tắt, lịch, đọc to một lần', (
    tester,
  ) async {
    await open(tester);
    await tester.pumpAndSettle();

    expect(find.text('Hôm nay bạn đi nha sĩ.'), findsOneWidget);
    expect(find.text('Nha sĩ'), findsWidgets);
    expect(find.text('15:00'), findsWidgets);
    expect(speaker.spoken, ['Hôm nay bạn đi nha sĩ.']);
    expect(ai.summaryTimezones, ['Asia/Ho_Chi_Minh']);

    await tester.tap(find.text('Đọc lại'));
    expect(speaker.spoken, hasLength(2));
  });

  testWidgets('đang tải: khung chờ, chưa đọc gì', (tester) async {
    final gate = Completer<void>();
    ai.gate = gate.future;
    await open(tester);

    expect(find.byType(SkeletonList), findsOneWidget);
    expect(speaker.spoken, isEmpty);

    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(SkeletonList), findsNothing);
  });

  testWidgets('hôm nay trống: báo rỗng và đọc câu của server', (tester) async {
    ai.daily = const DailySummary(text: 'Hôm nay bạn không có lịch nào.');
    await open(tester, cached: false);
    await tester.pumpAndSettle();

    expect(find.text('Hôm nay bạn không có lịch nào.'), findsOneWidget);
    expect(find.byIcon(Icons.event_available_outlined), findsOneWidget);
    expect(speaker.spoken, ['Hôm nay bạn không có lịch nào.']);
  });

  testWidgets('AI lỗi: hiện và đọc danh sách lưu trên máy', (tester) async {
    ai.failure = ApiException.network;
    await open(tester);
    await tester.pumpAndSettle();

    expect(find.textContaining('lịch lưu trên máy'), findsOneWidget);
    expect(find.text('Nha sĩ'), findsWidgets);
    expect(speaker.spoken, ['Hôm nay bạn có 1 việc. Lúc 15:00, Nha sĩ.']);

    ai.failure = null;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.text('Hôm nay bạn đi nha sĩ.'), findsOneWidget);
  });

  testWidgets('AI lỗi, máy không có lịch hôm nay: lỗi kèm Thử lại', (
    tester,
  ) async {
    ai.failure = ApiException.network;
    await open(tester, cached: false);
    await tester.pumpAndSettle();

    expect(find.text(ApiException.network.message), findsOneWidget);
    expect(speaker.spoken, isEmpty);

    ai.failure = null;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.text('Hôm nay bạn đi nha sĩ.'), findsOneWidget);
  });

  testWidgets('bấm mic: ngừng đọc rồi mở màn nghe', (tester) async {
    await open(tester);
    await tester.pumpAndSettle();
    final stops = speaker.stops;

    await tester.tap(find.text('Nhấn và nói'));
    await tester.pumpAndSettle();

    expect(find.byType(VoiceScreen), findsOneWidget);
    expect(speaker.stops, greaterThan(stops));
  });

  testWidgets('bấm mic lúc đang tải: tóm tắt về sau không được đọc', (
    tester,
  ) async {
    final gate = Completer<void>();
    ai.gate = gate.future;
    await open(tester);

    await tester.tap(find.text('Nhấn và nói').last);
    await tester.pump(const Duration(milliseconds: 400));
    gate.complete();
    await tester.pumpAndSettle();

    expect(speaker.spoken, isNot(contains('Hôm nay bạn đi nha sĩ.')));
  });

  testWidgets('rời màn thì ngừng đọc', (tester) async {
    final container = await open(tester);
    await tester.pumpAndSettle();
    final stops = speaker.stops;

    container.read(routerProvider).go(Routes.home);
    await tester.pumpAndSettle();

    expect(speaker.stops, greaterThan(stops));
  });

  testWidgets('chạm thông báo tóm tắt mở màn tóm tắt, chạm lần nữa không '
      'chồng thêm', (tester) async {
    final container = await open(tester, push: false);

    notifier.tap(summaryPayload);
    await tester.pumpAndSettle();
    notifier.tap(summaryPayload);
    await tester.pumpAndSettle();

    expect(find.byType(SummaryScreen), findsOneWidget);
    container.read(routerProvider).pop();
    await tester.pumpAndSettle();
    expect(find.byType(SummaryScreen), findsNothing);
  });

  testWidgets('chạm thông báo khi đang xem tóm tắt thì tải lại', (
    tester,
  ) async {
    await open(tester);
    await tester.pumpAndSettle();
    ai.daily = const DailySummary(text: 'Bản mới.');

    notifier.tap(summaryPayload);
    await tester.pumpAndSettle();

    expect(find.text('Bản mới.'), findsOneWidget);
    expect(speaker.spoken.last, 'Bản mới.');
    expect(find.byType(SummaryScreen, skipOffstage: false), findsOneWidget);
  });

  testWidgets('tóm tắt đang nằm dưới màn khác: quay về nó, tải lại, không '
      'chồng thêm', (tester) async {
    final container = await open(tester);
    await tester.pumpAndSettle();
    unawaited(container.read(routerProvider).push(Routes.settings));
    await tester.pumpAndSettle();
    unawaited(container.read(routerProvider).push(Routes.alarmCheck));
    await tester.pumpAndSettle();
    ai.daily = const DailySummary(text: 'Bản mới.');

    notifier.tap(summaryPayload);
    await tester.pumpAndSettle();

    expect(find.text('Bản mới.'), findsOneWidget);
    expect(find.byType(SummaryScreen, skipOffstage: false), findsOneWidget);
    container.read(routerProvider).pop();
    await tester.pumpAndSettle();
    expect(find.byType(SummaryScreen, skipOffstage: false), findsNothing);
  });

  testWidgets('mở thẳng không có màn phía sau: nút quay lại về trang chủ', (
    tester,
  ) async {
    final container = await open(tester, push: false);
    container.read(routerProvider).go(Routes.summary);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Về trang chủ'));
    await tester.pumpAndSettle();

    expect(find.byType(RemindersScreen), findsOneWidget);
  });

  testWidgets('chưa đăng nhập hoặc thông báo lạ: không mở tóm tắt', (
    tester,
  ) async {
    await open(tester, push: false, status: AuthStatus.signedOut);

    notifier.tap(summaryPayload);
    notifier.tap('khac');
    await tester.pumpAndSettle();

    expect(find.byType(SummaryScreen), findsNothing);
    expect(ai.summaryTimezones, isEmpty);
  });
}

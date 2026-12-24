import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/alarm/alarm_prefs.dart';
import 'package:sayremind/core/alarm/scheduled_alarm.dart';
import 'package:sayremind/core/auth_storage/auth_providers.dart';
import 'package:sayremind/core/recurrence/next_occurrence.dart';
import 'package:sayremind/core/reminders/reminder.dart';
import 'package:sayremind/screens/alarm/alarm_screen.dart';
import 'package:sayremind/screens/login/login_screen.dart';
import 'package:sayremind/screens/reminders/reminders_screen.dart';
import 'package:sayremind/services/api_exception.dart';

import '../../../preview/fake_alarm_gateway.dart';
import '../../../preview/fake_speaker.dart';
import '../../../preview/memory_alarm_prefs_store.dart';
import '../../../preview/memory_reminder_store.dart';
import '../../helpers/fake_reminder_service.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeReminderService service;
  late MemoryAlarmGateway gateway;
  late MemoryReminderStore store;
  late FakeSpeaker speaker;

  /// Mở app lúc chuông của [reminder] đang kêu.
  Future<ProviderContainer> open(
    WidgetTester tester,
    Reminder reminder, {
    AuthStatus status = AuthStatus.signedIn,
    ApiException? failure,
    bool small = false,
    AlarmStyle style = AlarmStyle.ringAndVibrate,
  }) async {
    service = FakeReminderService([reminder])..failure = failure;
    gateway = MemoryAlarmGateway([
      ScheduledAlarm.forReminder(reminder, id: 7, at: testNow),
    ])..ringing.add(7);
    store = MemoryReminderStore(failure == null ? const [] : [reminder]);
    speaker = FakeSpeaker();
    final container = testContainer(
      service: service,
      store: store,
      status: status,
      alarms: gateway,
      speaker: speaker,
      alarmPrefs: MemoryAlarmPrefsStore(AlarmPrefs(style: style)),
    );
    await pumpApp(tester, container, small: small);
    await tester.pumpAndSettle();
    return container;
  }

  final once = reminderAt('a', Duration.zero, title: 'Uống thuốc');
  final daily = reminderAt(
    'a',
    Duration.zero,
    title: 'Uống thuốc',
    repeat: Repeat.daily,
  );

  testWidgets('chuông kêu thì mở màn báo thức, sau 3 giây đọc to', (
    tester,
  ) async {
    await open(tester, once, small: true);

    expect(find.byType(AlarmScreen), findsOneWidget);
    expect(find.text('12:00'), findsOneWidget);
    expect(find.text('Uống thuốc'), findsOneWidget);
    expect(find.text('Xong'), findsOneWidget);
    expect(find.text('Hoãn 10 phút'), findsOneWidget);
    expect(speaker.spoken, isEmpty);

    await tester.pump(const Duration(seconds: 3));

    expect(speaker.spoken, ['Tới giờ: Uống thuốc']);
    await closeScreen(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('chỉ rung: không đọc to và không ghi "Đang đọc"', (tester) async {
    await open(tester, once, style: AlarmStyle.vibrateOnly);
    await tester.pump(const Duration(seconds: 10));

    expect(find.text('Uống thuốc'), findsOneWidget);
    expect(find.textContaining('Đang đọc'), findsNothing);
    expect(speaker.spoken, isEmpty);
    await closeScreen(tester);
  });

  testWidgets('chỉ chuông: vẫn đọc to', (tester) async {
    await open(tester, once, style: AlarmStyle.ringOnly);
    expect(find.textContaining('Đang đọc'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));

    expect(speaker.spoken, ['Tới giờ: Uống thuốc']);
    await closeScreen(tester);
  });

  testWidgets('chuông còn kêu thì cứ 10 giây đọc lại một lần', (tester) async {
    await open(tester, once);

    await tester.pump(const Duration(seconds: 3));
    expect(speaker.spoken, hasLength(1));
    await tester.pump(const Duration(seconds: 9));
    expect(speaker.spoken, hasLength(1));
    await tester.pump(const Duration(seconds: 1));
    expect(speaker.spoken, hasLength(2));
    await tester.pump(const Duration(seconds: 10));

    expect(speaker.spoken, List.filled(3, 'Tới giờ: Uống thuốc'));
    await closeScreen(tester);
  });

  for (final button in ['Xong', 'Hoãn 10 phút']) {
    testWidgets('bấm $button thì thôi đọc', (tester) async {
      await open(tester, once);
      await tester.pump(const Duration(seconds: 3));

      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(minutes: 1));

      expect(speaker.spoken, hasLength(1));
    });
  }

  testWidgets('Xong lịch một lần: tắt chuông, gọi API done', (tester) async {
    await open(tester, once);

    await tester.tap(find.text('Xong'));
    await tester.pumpAndSettle();

    expect(service.calls, contains('done a'));
    expect(gateway.alarms, isEmpty);
    expect(find.byType(RemindersScreen), findsOneWidget);
  });

  testWidgets('Xong lúc mất mạng thì vào hàng chờ', (tester) async {
    await open(tester, once, failure: ApiException.network);

    await tester.tap(find.text('Xong'));
    await tester.pumpAndSettle();

    expect(await store.pendingDone(), ['a']);
    expect(await store.readAll(), isEmpty);
    expect(gateway.alarms, isEmpty);
  });

  testWidgets('Xong lịch lặp: không gọi done, đặt lần kế tiếp', (tester) async {
    await open(tester, daily);

    await tester.tap(find.text('Xong'));
    await tester.pumpAndSettle();

    expect(service.calls, isNot(contains('done a')));
    expect(
      gateway.alarms.values.single.at,
      testNow.add(const Duration(days: 1)),
    );
  });

  testWidgets('Hoãn đặt lại sau 10 phút và về trang chủ', (tester) async {
    await open(tester, once);

    await tester.tap(find.text('Hoãn 10 phút'));
    await tester.pumpAndSettle();

    final alarm = gateway.alarms.values.single;
    expect(alarm.at, testNow.add(const Duration(minutes: 10)));
    expect(alarm.snoozed, isTrue);
    expect(find.byType(RemindersScreen), findsOneWidget);
  });

  testWidgets('hết phiên: Xong lịch lặp vẫn đặt lần kế tiếp', (tester) async {
    await open(tester, daily, status: AuthStatus.expired);
    expect(find.byType(RemindersScreen), findsNothing);

    await tester.tap(find.text('Xong'));
    await tester.pumpAndSettle();

    expect(
      gateway.alarms.values.single.at,
      testNow.add(const Duration(days: 1)),
    );
    expect(await store.pendingDone(), isEmpty);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('hết phiên: Xong lịch một lần vào hàng chờ', (tester) async {
    await open(tester, once, status: AuthStatus.expired);

    await tester.tap(find.text('Xong'));
    await tester.pumpAndSettle();

    expect(await store.pendingDone(), ['a']);
    expect(service.calls, isEmpty);
  });

  testWidgets('hết phiên vẫn tắt được chuông, không gọi API', (tester) async {
    await open(tester, once, status: AuthStatus.expired);
    expect(find.byType(AlarmScreen), findsOneWidget);

    await tester.tap(find.text('Xong'));
    await tester.pumpAndSettle();

    expect(service.calls, isEmpty);
    expect(gateway.alarms, isEmpty);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('id không khớp báo thức nào thì về trang chủ', (tester) async {
    final container = testContainer(service: FakeReminderService([once]));
    await pumpApp(tester, container);
    await tester.pumpAndSettle();

    goTo(tester, '/alarm/khong-co');
    await tester.pumpAndSettle();

    expect(find.byType(AlarmScreen), findsNothing);
    expect(find.byType(RemindersScreen), findsOneWidget);
  });

  testWidgets('đăng xuất hủy mọi báo thức', (tester) async {
    final alarms = MemoryAlarmGateway();
    final container = testContainer(
      service: FakeReminderService([reminderAt('a', const Duration(hours: 1))]),
      alarms: alarms,
    );
    await pumpApp(tester, container);
    await tester.pumpAndSettle();
    expect(alarms.alarms, hasLength(1));

    container.read(authStatusProvider.notifier).markSignedOut();
    await tester.pumpAndSettle();

    expect(alarms.alarms, isEmpty);
  });
}

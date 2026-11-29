import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/constants/routes.dart';
import 'package:sayremind/core/tts/tts_voice.dart';
import 'package:sayremind/router.dart';

import '../../../preview/fake_speaker.dart';
import '../../../preview/memory_voice_store.dart';
import '../../helpers/fake_reminder_service.dart';
import '../../helpers/pump_app.dart';

const _first = TtsVoice(name: 'vi-a', locale: 'vi-VN');
const _second = TtsVoice(name: 'vi-b', locale: 'vi-VN');

void main() {
  late FakeSpeaker speaker;
  late MemoryVoiceStore store;

  setUp(() {
    speaker = FakeSpeaker()..available = [_first, _second];
    store = MemoryVoiceStore();
  });

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Future<void> openDialog(WidgetTester tester) async {
    final container = testContainer(
      service: FakeReminderService(),
      speaker: speaker,
      voiceStore: store,
    );
    await pumpApp(tester, container, small: true);
    await tester.pumpAndSettle();
    unawaited(container.read(routerProvider).push(Routes.settings));
    await tester.pumpAndSettle();
    await tap(tester, 'Giọng đọc');
  }

  testWidgets('máy mới dùng giọng mặc định; liệt kê giọng đánh số', (
    tester,
  ) async {
    await openDialog(tester);

    // Dòng Cài đặt phía sau
    expect(find.text('Giọng mặc định'), findsOneWidget);
    expect(find.text('Mặc định của máy'), findsWidgets);
    expect(find.text('Giọng 1'), findsOneWidget);
    expect(find.text('Giọng 2'), findsOneWidget);
    expect(speaker.samples, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('chạm một giọng: lưu lại và đọc thử bằng giọng đó', (
    tester,
  ) async {
    await openDialog(tester);

    await tap(tester, 'Giọng 2');

    expect(store.value, _second);
    expect(speaker.samples, [_second]);

    await tap(tester, 'Xong');
    expect(find.text('Giọng riêng'), findsOneWidget);
    expect(speaker.stops, 1);
  });

  testWidgets('chọn lại mặc định thì xóa giọng đã lưu', (tester) async {
    store.value = _first;
    await openDialog(tester);

    await tester.tap(find.text('Mặc định của máy').last);
    await tester.pumpAndSettle();

    expect(store.value, isNull);
    expect(speaker.samples, [null]);
  });

  testWidgets('máy không có giọng tiếng Việt chọn được: chỉ cách tải thêm', (
    tester,
  ) async {
    speaker.available = [];
    await openDialog(tester);

    expect(find.textContaining('chưa có giọng tiếng Việt'), findsOneWidget);
    expect(find.text('Giọng 1'), findsNothing);
  });

  testWidgets('không hỏi được máy: báo lỗi, thử lại được', (tester) async {
    speaker.failure = PlatformException(code: 'tts');
    await openDialog(tester);

    expect(find.text('Thử lại'), findsOneWidget);

    speaker.failure = null;
    await tap(tester, 'Thử lại');
    expect(find.text('Giọng 1'), findsOneWidget);
  });

  testWidgets('không lưu được thì báo và giữ lựa chọn cũ', (tester) async {
    store.failsWrite = true;
    await openDialog(tester);

    await tap(tester, 'Giọng 1');

    expect(find.textContaining('Không lưu được'), findsOneWidget);
    expect(store.value, isNull);
    expect(speaker.samples, isEmpty);
  });
}

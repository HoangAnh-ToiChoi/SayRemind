import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/alarm/alarm_prefs.dart';
import 'package:sayremind/core/alarm/alarm_sound_device.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('sayremind/alarmSound');
  const device = ChannelAlarmSoundDevice();
  final calls = <MethodCall>[];

  void answer(Object? Function(MethodCall call) reply) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return reply(call);
        });
  }

  setUp(calls.clear);

  test('đóng bộ chọn thì trả null, gửi kèm âm đang dùng', () async {
    answer((_) => null);

    final picked = await device.pick(
      const AlarmSound.custom(title: 'a', path: '/p', sourceUri: 'content://1'),
    );

    expect(picked, isNull);
    expect(calls.single.arguments, {'currentUri': 'content://1'});
  });

  test('chọn mục mặc định và chọn một âm', () async {
    answer((_) => {'default': true});
    expect(
      await device.pick(const AlarmSound.system()),
      const AlarmSound.system(),
    );

    answer((_) => {'title': 'Gió', 'path': '/p/s', 'uri': 'content://2'});
    expect(
      await device.pick(const AlarmSound.system()),
      const AlarmSound.custom(
        title: 'Gió',
        path: '/p/s',
        sourceUri: 'content://2',
      ),
    );
  });

  for (final (code, unusable) in [
    ('SOUND_UNUSABLE', true),
    ('PICKER_UNAVAILABLE', false),
  ]) {
    test('lỗi $code', () async {
      answer((_) => throw PlatformException(code: code));

      await expectLater(
        device.pick(const AlarmSound.system()),
        throwsA(
          isA<AlarmSoundException>().having(
            (e) => e.unusable,
            'unusable',
            unusable,
          ),
        ),
      );
    });
  }

  test('hỏi phát được và dọn bản sao thừa', () async {
    answer((call) => call.method == 'deleteCopiesExcept' ? null : true);

    expect(await device.canPlayDefault(), isTrue);
    expect(await device.canPlayFile('/p'), isTrue);
    await device.deleteCopiesExcept({'/p'});

    expect(calls.map((c) => c.method), [
      'canPlayDefault',
      'canPlayFile',
      'deleteCopiesExcept',
    ]);
    expect(calls.last.arguments, {
      'keep': ['/p'],
    });
  });
}

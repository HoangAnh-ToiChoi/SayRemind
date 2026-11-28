// Icon launcher và icon thanh trạng thái: kiểm thẳng nội dung file.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/alarm/alarm_package_gateway.dart';
import 'package:sayremind/core/notifications/status_bar_icon.dart';

import '../core/alarm/alarm_package_gateway_test.dart' show testAlarmAt;
import '../helpers/fake_reminder_service.dart';

const res = 'android/app/src/main/res';
const bellBody =
    'M54,30c-10.5,0 -17,8.2 -17,18.5V60l-5.5,8.5h45L71,60V48.5'
    'C71,38.2 64.5,30 54,30z';

String read(String path) => File('$res/$path').readAsStringSync();

void main() {
  test('không còn icon PNG mặc định của Flutter', () {
    final pictures = Directory(res)
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.png'));

    expect(pictures, isEmpty);
  });

  test('manifest khai cả icon thường lẫn icon tròn', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();

    expect(manifest, contains('android:icon="@mipmap/ic_launcher"'));
    expect(manifest, contains('android:roundIcon="@mipmap/ic_launcher_round"'));
  });

  for (final name in ['ic_launcher', 'ic_launcher_round']) {
    test('$name: API 26+ dùng icon thích ứng có lớp đơn sắc', () {
      final icon = read('mipmap-anydpi-v26/$name.xml');

      expect(icon, contains('<adaptive-icon'));
      expect(icon, contains('@color/ic_launcher_background'));
      expect(icon, contains('@drawable/ic_launcher_foreground'));
      expect(icon, contains('<monochrome'));
    });

    test('$name: API 24-25 dùng bản vector', () {
      final icon = read('mipmap-anydpi/$name.xml');

      expect(icon, contains('<vector'));
      expect(icon, contains(bellBody));
      expect(icon, contains('#1D4ED8'));
    });
  }

  test('màu nền icon là xanh của app', () {
    expect(read('values/colors.xml'), contains('#1D4ED8'));
  });

  test('icon thanh trạng thái chỉ có màu trắng trên nền trong', () {
    final icon = read('drawable/$statusBarIcon.xml');
    final colors = RegExp(r'#[0-9A-Fa-f]{6,8}')
        .allMatches(icon)
        .map((match) => match[0]?.toUpperCase())
        .toSet();

    expect(icon, contains(bellBody));
    expect(colors, {'#FFFFFF'});
  });

  test('bản release không được lược mất icon chỉ gọi bằng tên', () {
    expect(
      read('raw/keep.xml'),
      contains('tools:keep="@drawable/$statusBarIcon"'),
    );
  });

  test('chuông báo thức dùng icon thanh trạng thái', () {
    final settings = alarmSettingsFor(testAlarmAt(testNow));

    expect(settings.notificationSettings.icon, statusBarIcon);
  });
}

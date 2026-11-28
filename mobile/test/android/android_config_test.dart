// Không có Android SDK để build, nên kiểm thẳng nội dung file cấu hình.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String read(String path) =>
    File('android/app/src/main/$path').readAsStringSync();

/// Thẻ XML đầu tiên có chứa [name], tính cả các thuộc tính của nó.
String tagWith(String xml, String name) =>
    RegExp('<[^<>]*${RegExp.escape(name)}"[^<>]*>').firstMatch(xml)?[0] ?? '';

void main() {
  final manifest = read('AndroidManifest.xml');

  test('app khác không gửi được lệnh tắt chuông tới receiver của gói', () {
    final receiver = tagWith(
      manifest,
      'com.gdelataillade.alarm.alarm.AlarmReceiver',
    );

    expect(receiver, contains('android:exported="false"'));
    expect(receiver, contains('tools:replace="android:exported"'));
  });

  test('quyền báo thức chính xác không bị giới hạn phiên bản', () {
    final permission = tagWith(
      manifest,
      'android.permission.SCHEDULE_EXACT_ALARM',
    );

    expect(permission, isNotEmpty);
    expect(permission, isNot(contains('maxSdkVersion')));
  });

  test('khai dịch vụ nhận giọng nói để Android 11+ cho app thấy nó', () {
    final queries = manifest.split('<queries>').last.split('</queries>').first;

    expect(queries, contains('android.speech.RecognitionService'));
  });

  test('hai receiver hẹn thông báo được khai và không mở cho app khác', () {
    for (final name in [
      'ScheduledNotificationReceiver',
      'ScheduledNotificationBootReceiver',
    ]) {
      final receiver = tagWith(
        manifest,
        'com.dexterous.flutterlocalnotifications.$name',
      );

      expect(receiver, contains('android:exported="false"'), reason: name);
    }
  });

  for (final section in ['cloud-backup', 'device-transfer']) {
    test('$section không mang theo token, bản lưu và file', () {
      final rules = read('res/xml/data_extraction_rules.xml');
      final body = rules.split('<$section>').last.split('</$section>').first;

      for (final domain in ['sharedpref', 'database', 'file']) {
        expect(body, contains('<exclude domain="$domain" path="." />'));
      }
    });
  }
}

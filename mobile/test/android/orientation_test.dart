import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  // Người dùng không muốn app tự xoay khi nghiêng máy
  test('màn hình chính của app khóa ở chiều dọc', () {
    final manifest = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();
    final activity = RegExp(
      r'<activity\b[^>]*android:name="\.MainActivity"[^>]*>',
    ).firstMatch(manifest)?.group(0);

    expect(activity, isNotNull);
    expect(activity, contains('android:screenOrientation="portrait"'));
  });
}

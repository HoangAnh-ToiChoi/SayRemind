import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/constants/routes.dart';
import 'package:sayremind/core/auth_storage/auth_providers.dart';
import 'package:sayremind/router.dart';

void main() {
  test('chưa đăng nhập bị đưa về màn đăng nhập', () {
    expect(authRedirect(AuthStatus.signedOut, Routes.home), Routes.login);
    expect(authRedirect(AuthStatus.signedOut, Routes.settings), Routes.login);
    expect(authRedirect(AuthStatus.signedOut, Routes.login), isNull);
  });

  test('đã đăng nhập không ở lại màn đăng nhập', () {
    expect(authRedirect(AuthStatus.signedIn, Routes.login), Routes.home);
    expect(authRedirect(AuthStatus.signedIn, Routes.settings), isNull);
  });

  test('màn báo thức luôn mở được để còn tắt chuông', () {
    expect(authRedirect(AuthStatus.signedOut, Routes.alarmFor('7')), isNull);
  });

  test('đường dẫn có tham số', () {
    expect(Routes.reminderEdit('abc'), '/reminder/abc');
    expect(Routes.alarmFor('7'), '/alarm/7');
  });
}

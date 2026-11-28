import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/google_auth/google_auth_client.dart';
import 'package:sayremind/screens/login/helpers/login_error_message.dart';
import 'package:sayremind/services/api_exception.dart';

void main() {
  test('lỗi API dùng câu của máy chủ / tầng mạng', () {
    expect(
      loginErrorMessage(ApiException.network),
      ApiException.network.message,
    );
  });

  test('lỗi Google dùng câu của lớp Google', () {
    expect(
      loginErrorMessage(const GoogleAuthException('Google đang lỗi.')),
      'Google đang lỗi.',
    );
  });

  test('lỗi lạ không lộ chi tiết kỹ thuật', () {
    expect(
      loginErrorMessage(Exception('keystore 0x1')),
      'Không đăng nhập được.',
    );
  });

  test('câu trên banner không lặp chữ của nút "Thử lại"', () {
    for (final error in [
      ApiException.network,
      ApiException.invalidResponse,
      Exception('x'),
    ]) {
      expect(
        loginErrorMessage(error).toLowerCase(),
        isNot(contains('thử lại')),
      );
    }
  });
}

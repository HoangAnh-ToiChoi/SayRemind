import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/services/api_base_url.dart';

void main() {
  test('bản release nhận HTTPS', () {
    expect(
      () => ensureSecureBaseUrl('https://a.example.com/api', isRelease: true),
      returnsNormally,
    );
  });

  for (final url in ['http://a.example.com/api', 'a.example.com/api', '']) {
    test('bản release chặn "$url"', () {
      expect(() => ensureSecureBaseUrl(url, isRelease: true), throwsStateError);
    });
  }

  test('bản debug được dùng HTTP tới máy tính', () {
    expect(
      () => ensureSecureBaseUrl('http://10.0.2.2:5000/api', isRelease: false),
      returnsNormally,
    );
  });
}

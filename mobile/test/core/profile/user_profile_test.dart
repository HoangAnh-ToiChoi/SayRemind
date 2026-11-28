import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/profile/user_profile.dart';

void main() {
  test('chỉ nhận đường dẫn ảnh https', () {
    String? url(Object? value) =>
        UserProfile.fromJson({'avatar_url': value})?.avatarUrl;

    expect(url('https://example.com/a.png'), 'https://example.com/a.png');
    expect(url('http://example.com/a.png'), isNull);
    expect(url('file:///data/a.png'), isNull);
    expect(url('data:image/png;base64,AAAA'), isNull);
    expect(url('https:///thieuMayChu.png'), isNull);
    expect(url('khong phai url'), isNull);
    expect(url(null), isNull);
  });

  test('chữ cái đầu lấy theo tên gọi, thiếu tên thì theo email', () {
    String? initial({String? name, String? email}) =>
        UserProfile.fromJson({'full_name': name, 'email': email})?.initial;

    expect(initial(name: 'Nguyễn Văn An'), 'A');
    expect(initial(name: '  trần ánh  '), 'Á');
    expect(initial(name: '   ', email: 'binh@example.com'), 'B');
    expect(initial(), isNull);
  });

  test('chỉ cất email, tên và ảnh; id không được giữ lại', () {
    final profile = UserProfile.fromJson({
      'id': 'u-1',
      'email': 'a@example.com',
      'full_name': 'An',
      'avatar_url': null,
    });

    expect(profile?.toJson(), {
      'email': 'a@example.com',
      'full_name': 'An',
      'avatar_url': null,
    });
  });

  test('không phải đối tượng người dùng thì bỏ', () {
    expect(UserProfile.fromJson('x'), isNull);
    expect(UserProfile.fromJson(null), isNull);
  });
}

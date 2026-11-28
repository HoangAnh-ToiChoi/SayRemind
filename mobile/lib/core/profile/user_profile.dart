import 'package:flutter/widgets.dart';

/// Phần hồ sơ Google app thật sự hiển thị. Không giữ gì thêm.
@immutable
class UserProfile {
  const UserProfile({this.email, this.fullName, this.avatarUrl});

  /// Nhận đối tượng `user` của backend hoặc bản đã cất trên máy.
  static UserProfile? fromJson(Object? json) {
    if (json is! Map) return null;
    return UserProfile(
      email: _text(json['email']),
      fullName: _text(json['full_name']),
      avatarUrl: _httpsOnly(_text(json['avatar_url'])),
    );
  }

  final String? email;
  final String? fullName;

  /// Đọc từ [UserProfile.fromJson] thì luôn là https, hoặc null.
  final String? avatarUrl;

  /// Chữ cái thay cho ảnh: tên gọi đứng cuối trong tên người Việt.
  String? get initial {
    final source = fullName?.split(RegExp(r'\s+')).last ?? email;
    if (source == null || source.isEmpty) return null;
    return source.characters.first.toUpperCase();
  }

  Map<String, Object?> toJson() => {
    'email': email,
    'full_name': fullName,
    'avatar_url': avatarUrl,
  };

  static String? _text(Object? value) {
    final text = value is String ? value.trim() : '';
    return text.isEmpty ? null : text;
  }

  // Ảnh tải qua kênh không mã hóa, hay đọc file trên máy, đều bị bỏ
  static String? _httpsOnly(String? url) {
    final uri = url == null ? null : Uri.tryParse(url);
    final safe = uri != null && uri.scheme == 'https' && uri.host.isNotEmpty;
    return safe ? url : null;
  }
}

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../theme/app_palette.dart';

/// Màu giao diện đã chọn trên máy này. Đăng xuất không xóa.
abstract interface class ColorChoiceStore {
  /// Không bao giờ ném: đọc hỏng thì trả màu xanh, app vẫn phải mở được.
  Future<AppColorChoice> read();

  /// Ném [PlatformException] khi máy không ghi được.
  Future<void> write(AppColorChoice choice);
}

const _key = 'color_choice';

// Mượn kho đã có sẵn để không thêm thư viện lưu cài đặt
class SecureColorChoiceStore implements ColorChoiceStore {
  const SecureColorChoiceStore([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  @override
  Future<AppColorChoice> read() async {
    try {
      final saved = await _storage.read(key: _key);
      return AppColorChoice.values.asNameMap()[saved] ?? AppColorChoice.blue;
    } on PlatformException catch (error) {
      debugPrint('Không đọc được màu giao diện: ${error.code}');
      return AppColorChoice.blue;
    }
  }

  @override
  Future<void> write(AppColorChoice choice) =>
      _storage.write(key: _key, value: choice.name);
}

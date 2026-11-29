import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'tts_voice.dart';

/// Giọng đọc đã chọn trên máy này. Không phải dữ liệu cá nhân nên đăng xuất
/// không xóa.
abstract interface class VoiceStore {
  /// null: giọng mặc định. Không bao giờ ném, báo thức vẫn phải đọc được.
  Future<TtsVoice?> read();

  /// Ném [PlatformException] khi máy không ghi được.
  Future<void> write(TtsVoice? voice);
}

const _key = 'tts_voice';

// Mượn kho đã có sẵn để không thêm thư viện lưu cài đặt
class SecureVoiceStore implements VoiceStore {
  const SecureVoiceStore([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  @override
  Future<TtsVoice?> read() async {
    try {
      final saved = await _storage.read(key: _key);
      return saved == null ? null : TtsVoice.fromJson(jsonDecode(saved));
    } on PlatformException catch (error) {
      debugPrint('Không đọc được giọng đã chọn: ${error.code}');
      return null;
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> write(TtsVoice? voice) => voice == null
      ? _storage.delete(key: _key)
      : _storage.write(key: _key, value: jsonEncode(voice.toJson()));
}

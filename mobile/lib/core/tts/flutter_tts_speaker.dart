import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'speaker.dart';

class FlutterTtsSpeaker implements Speaker {
  final _tts = FlutterTts();

  @override
  Future<void> speak(String text) => _guard(() async {
    await _tts.setLanguage('vi-VN');
    await _tts.speak(text);
  });

  @override
  Future<void> stop() => _guard(() async {
    await _tts.stop();
  });

  // Máy không có giọng đọc thì chuông vẫn kêu, màn vẫn dùng được
  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on PlatformException catch (error) {
      debugPrint('Không đọc to được: ${error.code}');
    }
  }
}

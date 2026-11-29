import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'speaker.dart';
import 'tts_voice.dart';
import 'voice_store.dart';

class FlutterTtsSpeaker implements Speaker {
  FlutterTtsSpeaker(this._store);

  final VoiceStore _store;
  final _tts = FlutterTts();

  @override
  Future<void> speak(String text) =>
      _guard(() async => _say(text, await _store.read()));

  @override
  Future<void> sample(String text, TtsVoice? voice) => _guard(() async {
    await _tts.stop();
    await _say(text, voice);
  });

  @override
  Future<List<TtsVoice>> voices() async =>
      vietnameseVoices(await _tts.getVoices);

  @override
  Future<void> stop() => _guard(() async {
    await _tts.stop();
  });

  // Đặt ngôn ngữ trước đưa máy về giọng mặc định. Giọng đã chọn bị gỡ khỏi máy
  // thì lệnh sau không làm gì, vẫn đọc được bằng giọng mặc định
  Future<void> _say(String text, TtsVoice? voice) async {
    await _tts.setLanguage('vi-VN');
    if (voice != null) await _tts.setVoice(voice.toJson());
    await _tts.speak(text);
  }

  // Máy không có giọng đọc thì chuông vẫn kêu, màn vẫn dùng được
  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on PlatformException catch (error) {
      debugPrint('Không đọc to được: ${error.code}');
    }
  }
}

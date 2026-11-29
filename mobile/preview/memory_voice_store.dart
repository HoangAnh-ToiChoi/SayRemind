import 'package:flutter/services.dart';
import 'package:sayremind/core/tts/tts_voice.dart';
import 'package:sayremind/core/tts/voice_store.dart';

class MemoryVoiceStore implements VoiceStore {
  TtsVoice? value;
  var failsWrite = false;

  @override
  Future<TtsVoice?> read() async => value;

  @override
  Future<void> write(TtsVoice? voice) async {
    if (failsWrite) throw PlatformException(code: 'write');
    value = voice;
  }
}

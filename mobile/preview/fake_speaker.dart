import 'package:sayremind/core/tts/speaker.dart';
import 'package:sayremind/core/tts/tts_voice.dart';

/// Chỉ ghi lại câu cần đọc; màn báo thức đã hiện câu đó.
class FakeSpeaker implements Speaker {
  final List<String> spoken = [];
  final List<TtsVoice?> samples = [];
  var stops = 0;
  var available = <TtsVoice>[
    const TtsVoice(name: 'vi-vn-x-gft-local', locale: 'vi-VN'),
    const TtsVoice(name: 'vi-vn-x-vid-local', locale: 'vi-VN'),
  ];

  /// Khác null thì [voices] ném lỗi này.
  Exception? failure;

  @override
  Future<void> speak(String text) async => spoken.add(text);

  @override
  Future<void> sample(String text, TtsVoice? voice) async => samples.add(voice);

  @override
  Future<List<TtsVoice>> voices() async {
    final error = failure;
    if (error != null) throw error;
    return available;
  }

  @override
  Future<void> stop() async => stops++;
}

import 'package:sayremind/core/tts/speaker.dart';

/// Chỉ ghi lại câu cần đọc; màn báo thức đã hiện câu đó.
class FakeSpeaker implements Speaker {
  final List<String> spoken = [];
  var stops = 0;

  @override
  Future<void> speak(String text) async => spoken.add(text);

  @override
  Future<void> stop() async => stops++;
}

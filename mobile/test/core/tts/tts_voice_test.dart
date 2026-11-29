import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/tts/tts_voice.dart';

void main() {
  Map<String, String> raw(
    String name, {
    String locale = 'vi-VN',
    String network = '0',
    String features = '',
  }) => {
    'name': name,
    'locale': locale,
    'network_required': network,
    'features': features,
  };

  test('chỉ giữ giọng tiếng Việt chạy được khi mất mạng, xếp theo tên', () {
    final voices = vietnameseVoices([
      raw('vi-vn-x-vid-local'),
      raw('en-us-x-sfg-local', locale: 'en-US'),
      raw('vi-vn-x-vie-network', network: '1'),
      raw('vi-vn-x-vif-local', features: 'abc\tnotInstalled'),
      raw('vi-vn-x-gft-local', locale: 'vi_VN'),
    ]);

    expect(voices.map((voice) => voice.name), [
      'vi-vn-x-gft-local',
      'vi-vn-x-vid-local',
    ]);
    expect(voices.first.locale, 'vi_VN');
  });

  test('máy trả dữ liệu lạ thì bỏ qua, không ném', () {
    expect(vietnameseVoices(null), isEmpty);
    expect(vietnameseVoices('abc'), isEmpty);
    expect(
      vietnameseVoices([
        1,
        {'name': 'thiếu ngôn ngữ'},
        {'locale': 'vi-VN'},
        raw(''),
      ]),
      isEmpty,
    );
  });

  test('đổi qua lại JSON; JSON hỏng thì là giọng mặc định', () {
    const voice = TtsVoice(name: 'vi-vn-x-vid-local', locale: 'vi-VN');

    expect(TtsVoice.fromJson(voice.toJson()), voice);
    expect(TtsVoice.fromJson(const {'name': 'x'}), isNull);
    expect(TtsVoice.fromJson('x'), isNull);
  });
}

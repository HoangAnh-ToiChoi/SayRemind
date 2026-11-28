import 'package:flutter_test/flutter_test.dart';
import 'package:sayremind/core/speech/speech_input.dart';

void main() {
  const cases = {
    'error_no_match': SpeechFailure.noSpeech,
    'error_speech_timeout': SpeechFailure.noSpeech,
    'error_network': SpeechFailure.network,
    'error_network_timeout': SpeechFailure.network,
    'error_server': SpeechFailure.network,
    'error_permission': SpeechFailure.permissionDenied,
    'error_language_not_supported': SpeechFailure.unavailable,
    'error_language_unavailable': SpeechFailure.unavailable,
    'error_busy': SpeechFailure.failed,
    'error_la': SpeechFailure.failed,
  };

  for (final entry in cases.entries) {
    test('${entry.key} -> ${entry.value.name}', () {
      expect(speechFailureFor(entry.key), entry.value);
    });
  }
}

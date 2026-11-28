import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'speech_input.dart';
import 'speech_to_text_input.dart';

final speechInputProvider = Provider<SpeechInput>((ref) => SpeechToTextInput());

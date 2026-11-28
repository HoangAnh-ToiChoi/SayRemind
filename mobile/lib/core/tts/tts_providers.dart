import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'flutter_tts_speaker.dart';
import 'speaker.dart';

final speakerProvider = Provider<Speaker>((ref) => FlutterTtsSpeaker());

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'flutter_tts_speaker.dart';
import 'speaker.dart';
import 'voice_store.dart';

final voiceStoreProvider = Provider<VoiceStore>(
  (ref) => const SecureVoiceStore(),
);

final speakerProvider = Provider<Speaker>(
  (ref) => FlutterTtsSpeaker(ref.watch(voiceStoreProvider)),
);

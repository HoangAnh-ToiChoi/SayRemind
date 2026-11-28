import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/permissions/app_permission.dart';
import '../../../core/permissions/permissions_provider.dart';
import '../../../core/reminders/manual_entry.dart';
import '../../../core/reminders/reminders_provider.dart';
import '../../../core/speech/speech_input.dart';
import '../../../core/speech/speech_providers.dart';
import '../../../core/tts/speaker.dart';
import '../../../core/tts/tts_providers.dart';
import '../helpers/fallback_entry.dart';
import '../helpers/voice_card.dart';
import '../helpers/voice_text.dart';
import 'voice_request.dart';
import 'voice_state.dart';

final voiceProvider = NotifierProvider.autoDispose<VoiceNotifier, VoiceState>(
  VoiceNotifier.new,
);

/// Một lượt: nghe, gửi AI, đưa đề xuất. Việc lưu do thẻ xác nhận làm.
class VoiceNotifier extends Notifier<VoiceState> {
  late SpeechInput _speech;
  late Speaker _speaker;
  // Đổi mỗi lượt: kết quả về muộn của lượt cũ bị bỏ
  int _turn = 0;
  bool _speaking = false;

  @override
  VoiceState build() {
    _speech = ref.watch(speechInputProvider);
    _speaker = ref.watch(speakerProvider);
    // Giữ danh sách sống để tra lịch mà AI nhắc tới
    ref.listen(remindersProvider, (_, _) {});
    final lifecycle = AppLifecycleListener(onHide: pause);
    ref.onDispose(() {
      lifecycle.dispose();
      unawaited(_speech.cancel());
      unawaited(_silence());
    });
    unawaited(Future.microtask(_hear));
    return const VoiceListening();
  }

  /// Nghe lại từ đầu.
  Future<void> listen() async {
    if (state is VoiceListening || state is VoiceThinking) return;
    state = const VoiceListening();
    await _silence();
    await _hear();
  }

  Future<void> _hear() async {
    if (!ref.mounted) return;
    final turn = ++_turn;
    await _speech.start((event) {
      if (_isCurrent(turn)) _on(event);
    });
  }

  bool _isCurrent(int turn) => ref.mounted && turn == _turn;

  void _on(SpeechEvent event) {
    final listening = state;
    if (listening is! VoiceListening) return;
    switch (event) {
      case SpeechWords(:final text, :final isFinal):
        state = VoiceListening(text: text, level: listening.level);
        if (isFinal) unawaited(_send());
      case SpeechLevel(:final level):
        state = VoiceListening(text: listening.text, level: level);
      case SpeechDone() || SpeechError(failure: SpeechFailure.noSpeech):
        unawaited(_send());
      case SpeechError(failure: SpeechFailure.unavailable):
        state = const VoiceFallback(speechUnavailableEntry);
      case SpeechError(:final failure):
        state = VoiceProblem(issueFor(failure), heard: listening.text);
    }
  }

  /// Người dùng bấm "Xong".
  Future<void> finish() async {
    final listening = state;
    if (listening is! VoiceListening) return;
    if (listening.text.trim().isEmpty) return pause();
    await _speech.stop();
  }

  /// Ngừng nghe giữa chừng (app xuống nền, hoặc chưa nói gì đã bấm Xong).
  void pause() {
    unawaited(_silence());
    final listening = state;
    if (listening is! VoiceListening) return;
    _turn++;
    unawaited(_speech.cancel());
    state = VoiceProblem(VoiceIssue.nothingHeard, heard: listening.text);
  }

  void typeInstead() {
    final heard = state.heardSoFar.trim();
    _turn++;
    unawaited(_speech.cancel());
    state = VoiceFallback(ManualEntry(text: heard));
  }

  Future<void> allowMicrophone() async {
    final gateway = ref.read(permissionGatewayProvider);
    try {
      await gateway.request(AppPermission.microphone);
      final granted = await gateway.isGranted(AppPermission.microphone);
      if (granted && ref.mounted) await listen();
    } on PlatformException catch (error) {
      debugPrint('Không xin được quyền micro: ${error.code}');
    }
  }

  Future<void> _send() async {
    final listening = state;
    if (listening is! VoiceListening) return;
    final heard = clipSpoken(listening.text);
    if (heard.isEmpty) {
      state = const VoiceProblem(VoiceIssue.nothingHeard);
      return;
    }
    final turn = ++_turn;
    state = VoiceThinking(heard);
    unawaited(_speech.cancel());
    final next = await requestProposal(ref, heard, () => _isCurrent(turn));
    if (next == null) return;
    state = next;
    if (next case VoiceProposal(card: AnswerCard(:final text))) _speak(text);
  }

  void _speak(String text) {
    _speaking = true;
    unawaited(_speaker.speak(text));
  }

  // Chỉ ngắt tiếng do màn này đọc, không cắt lời màn báo thức
  Future<void> _silence() async {
    if (!_speaking) return;
    _speaking = false;
    await _speaker.stop();
  }
}

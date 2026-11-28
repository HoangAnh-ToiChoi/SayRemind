import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'speech_input.dart';

const _localeId = 'vi_VN';
const _listenFor = Duration(seconds: 30);
const _pauseFor = Duration(seconds: 3);
// Có máy im luôn, không báo xong cũng không báo lỗi
const _giveUpAfter = Duration(seconds: 35);
// Android báo độ to (dB) khoảng từ -2 tới 10
const _minLevel = -2.0;
const _levelRange = 12.0;

class SpeechToTextInput implements SpeechInput {
  final _speech = SpeechToText();
  void Function(SpeechEvent event)? _listener;
  Timer? _watchdog;

  @override
  Future<void> start(void Function(SpeechEvent event) onEvent) async {
    _listener = onEvent;
    try {
      // Gói chỉ nhận hai hàm này ở lần khởi tạo đầu, nên chúng chuyển tiếp tới
      // lượt nghe hiện tại. Khởi tạo cũng là lúc Android hỏi quyền micro
      final ready = await _speech.initialize(
        onError: (error) =>
            _emit(SpeechError(speechFailureFor(error.errorMsg))),
        onStatus: (status) {
          if (status == SpeechToText.doneStatus) _emit(const SpeechDone());
        },
      );
      if (_listener != onEvent) return;
      if (!ready) {
        final allowed = await _speech.hasPermission;
        _emit(
          SpeechError(
            allowed
                ? SpeechFailure.unavailable
                : SpeechFailure.permissionDenied,
          ),
        );
        return;
      }
      await _listen();
      // Rời màn trong lúc máy đang mở micro
      if (_listener == null) await _speech.cancel();
    } on PlatformException catch (error) {
      debugPrint('Không nhận được giọng nói: ${error.code}');
      _emit(const SpeechError(SpeechFailure.unavailable));
    } on ListenFailedException {
      _emit(const SpeechError(SpeechFailure.failed));
    }
  }

  Future<void> _listen() async {
    _watchdog?.cancel();
    _watchdog = Timer(_giveUpAfter, () => _emit(const SpeechDone()));
    await _speech.listen(
      onResult: (result) => _emit(
        SpeechWords(result.recognizedWords, isFinal: result.finalResult),
      ),
      onSoundLevelChange: (level) =>
          _emit(SpeechLevel(((level - _minLevel) / _levelRange).clamp(0, 1))),
      listenOptions: SpeechListenOptions(
        localeId: _localeId,
        listenFor: _listenFor,
        pauseFor: _pauseFor,
        cancelOnError: true,
        listenMode: ListenMode.dictation,
      ),
    );
  }

  @override
  Future<void> stop() => _guard(_speech.stop);

  @override
  Future<void> cancel() {
    _listener = null;
    _watchdog?.cancel();
    return _guard(_speech.cancel);
  }

  void _emit(SpeechEvent event) {
    if (event is SpeechDone || event is SpeechError) _watchdog?.cancel();
    _listener?.call(event);
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on PlatformException catch (error) {
      debugPrint('Không dừng được micro: ${error.code}');
    }
  }
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'first_words_wait.dart';
import 'speech_input.dart';

const _localeId = 'vi_VN';
const _listenFor = Duration(seconds: 30);
// Gói đếm khoảng lặng ngay từ lúc mở micro, nên đặt dài tới khi có chữ đầu
// tiên rồi mới rút ngắn
const _pauseAfterWords = Duration(seconds: 4);
// Nghỉ một nhịp để máy đóng hẳn micro cũ, và gộp "xong" với "lỗi" của cùng lượt
const _reopenDelay = Duration(milliseconds: 500);
// Có máy im luôn, không báo xong cũng không báo lỗi
const _giveUpAfter = Duration(seconds: 35);
// Android báo độ to (dB) khoảng từ -2 tới 10
const _minLevel = -2.0;
const _levelRange = 12.0;

class SpeechToTextInput implements SpeechInput {
  final _speech = SpeechToText();
  void Function(SpeechEvent event)? _listener;
  Timer? _watchdog;
  Timer? _reopen;
  var _wait = FirstWordsWait();

  @override
  Future<void> start(void Function(SpeechEvent event) onEvent) async {
    _listener = onEvent;
    _stopReopening();
    _wait = FirstWordsWait();
    try {
      // Gói chỉ nhận hai hàm này ở lần khởi tạo đầu, nên chúng chuyển tiếp tới
      // lượt nghe hiện tại. Khởi tạo cũng là lúc Android hỏi quyền micro
      final ready = await _speech.initialize(
        onError: (error) =>
            _receive(SpeechError(speechFailureFor(error.errorMsg))),
        onStatus: (status) {
          if (status == SpeechToText.doneStatus) _receive(const SpeechDone());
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
      onResult: (result) => _receive(
        SpeechWords(result.recognizedWords, isFinal: result.finalResult),
      ),
      onSoundLevelChange: (level) =>
          _emit(SpeechLevel(((level - _minLevel) / _levelRange).clamp(0, 1))),
      listenOptions: SpeechListenOptions(
        localeId: _localeId,
        listenFor: _listenFor,
        pauseFor: _wait.heardWords ? _pauseAfterWords : waitForFirstWords,
        cancelOnError: true,
        listenMode: ListenMode.dictation,
      ),
    );
  }

  // Mọi tin từ máy đi qua đây
  void _receive(SpeechEvent event) {
    // Đang chờ mở lại: tin còn sót là của lượt vừa đóng
    if (_reopen != null) return;
    if (_wait.swallows(event)) {
      if (event is! SpeechWords) {
        _reopen = Timer(_reopenDelay, () => unawaited(_listenAgain()));
      }
      return;
    }
    // Gọi mỗi lần có chữ: gói tự co dần khoảng lặng, gọi lại để đủ như cũ
    if (event is SpeechWords && _wait.heardWords && _speech.isListening) {
      _speech.changePauseFor(_pauseAfterWords);
    }
    _emit(event);
  }

  Future<void> _listenAgain() async {
    await _guard(_speech.cancel);
    _reopen = null;
    if (_listener == null) return;
    try {
      await _listen();
      if (_listener == null) await _speech.cancel();
    } on PlatformException catch (error) {
      debugPrint('Không mở lại được micro: ${error.code}');
      _emit(const SpeechError(SpeechFailure.failed));
    } on ListenFailedException {
      _emit(const SpeechError(SpeechFailure.failed));
    }
  }

  void _stopReopening() {
    _reopen?.cancel();
    _reopen = null;
  }

  @override
  Future<void> stop() => _guard(_speech.stop);

  @override
  Future<void> cancel() {
    _listener = null;
    _watchdog?.cancel();
    _stopReopening();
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

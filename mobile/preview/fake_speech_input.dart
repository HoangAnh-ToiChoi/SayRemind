import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sayremind/core/speech/speech_input.dart';

/// Máy nghe giả: không dùng micro. Test và bản xem thử tự đưa "câu nói" vào.
class FakeSpeechInput implements SpeechInput {
  FakeSpeechInput({this.micAllowed, this.failure, this.silentAfter});

  /// null là luôn được dùng micro.
  final Future<bool> Function()? micAllowed;

  /// Khác null thì vừa bắt đầu nghe đã báo lỗi này.
  SpeechFailure? failure;

  /// Khác null thì sau chừng này máy tự ngừng mà không nghe được gì.
  final Duration? silentAfter;

  /// Đang chờ "câu nói", để bản xem thử hiện ô gõ.
  final listening = ValueNotifier(false);

  var starts = 0;
  var stops = 0;
  var cancels = 0;

  void Function(SpeechEvent event)? _listener;
  String _words = '';
  Timer? _silence;

  @override
  Future<void> start(void Function(SpeechEvent event) onEvent) async {
    starts++;
    _listener = onEvent;
    _words = '';
    final allowed = await micAllowed?.call() ?? true;
    if (_listener != onEvent) return;
    final error = allowed ? failure : SpeechFailure.permissionDenied;
    if (error != null) return emit(SpeechError(error));
    listening.value = true;
    final wait = silentAfter;
    if (wait != null) _silence = Timer(wait, () => emit(const SpeechDone()));
  }

  void emit(SpeechEvent event) {
    if (event is SpeechWords) _words = event.text;
    if (event is SpeechDone || event is SpeechError) _end();
    _listener?.call(event);
  }

  /// Nói trọn một câu.
  void say(String text) {
    emit(SpeechWords(text));
    emit(const SpeechLevel(0.7));
    _end();
    emit(SpeechWords(text, isFinal: true));
  }

  @override
  Future<void> stop() async {
    stops++;
    _end();
    emit(
      _words.isEmpty ? const SpeechDone() : SpeechWords(_words, isFinal: true),
    );
  }

  @override
  Future<void> cancel() async {
    cancels++;
    _listener = null;
    _end();
  }

  void _end() {
    _silence?.cancel();
    listening.value = false;
  }
}

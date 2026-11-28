import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'fake_account_backend.dart';
import 'fake_ai_backend.dart';
import 'fake_reminders_backend.dart';
import 'preview_options.dart';
import 'sample_data.dart';

// Đủ lâu để thấy khung chờ ở trạng thái bình thường
const _latency = Duration(milliseconds: 400);
const _aiPrefix = '/api/ai/';

/// Giả backend ở tầng mạng: ApiClient, interceptor và mọi service chạy code
/// thật. Màn mới gọi đường dẫn nào thì thêm đường dẫn đó vào [_route].
class PreviewApiAdapter implements HttpClientAdapter {
  PreviewApiAdapter(
    this.state, {
    this.latency = _latency,
    this.ai = PreviewAi.ok,
    bool deleteFails = false,
    this.hasAvatar = false,
  }) : _reminders = FakeRemindersBackend(empty: state == PreviewState.empty),
       _account = FakeAccountBackend(deleteFails: deleteFails);

  final PreviewState state;
  final Duration latency;
  final PreviewAi ai;
  final bool hasAvatar;
  final FakeRemindersBackend _reminders;
  final FakeAccountBackend _account;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    // Không bao giờ trả lời: giữ màn ở trạng thái đang tải
    if (state == PreviewState.loading) {
      return Completer<ResponseBody>().future;
    }
    await Future<void>.delayed(latency);
    if (state == PreviewState.error) {
      return _failure(500, 'SERVER_ERROR', 'Máy chủ đang lỗi.');
    }
    final path = options.uri.path;
    if (path.startsWith(_aiPrefix)) return _ai(options);
    final handled =
        _reminders.handle(options.method, path, options.data) ??
        _account.handle(options.method, path, options.data);
    if (handled == null) return _route('${options.method} $path');
    final error = handled.error;
    return error == null
        ? _success(handled.data)
        : _failure(handled.status, error, handled.message);
  }

  /// `?ai=` áp cho cả hiểu câu nói lẫn tóm tắt.
  ResponseBody _ai(RequestOptions options) {
    if (ai == PreviewAi.offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'bản xem thử giả mất mạng',
      );
    }
    if (ai == PreviewAi.down) {
      return _failure(502, 'AI_UNAVAILABLE', 'Trợ lý AI đang lỗi.');
    }
    if (ai == PreviewAi.quota) {
      return _failure(429, 'AI_QUOTA_EXCEEDED', 'Bạn đã hết lượt AI hôm nay.');
    }
    if (options.uri.path == '${_aiPrefix}summary') {
      return _success(fakeAiSummary(_reminders.openRows, DateTime.now()));
    }
    final body = options.data;
    final text = body is Map ? '${body['text']}' : '';
    return _success(fakeAiCommand(text, _reminders.openRows, DateTime.now()));
  }

  ResponseBody _route(String request) => switch (request) {
    'GET /api/auth/me' => _success(_user),
    'POST /api/auth/google' => _success({
      'accessToken': 'preview-access',
      'refreshToken': 'preview-refresh',
      'user': _user,
    }),
    _ => _failure(404, 'NOT_FOUND', 'Bản xem thử chưa giả $request'),
  };

  Map<String, Object?> get _user => sampleUserWith(hasAvatar: hasAvatar);

  ResponseBody _success(Object? data) =>
      _json(200, {'success': true, 'data': data});

  ResponseBody _failure(int status, String error, String message) =>
      _json(status, {'success': false, 'error': error, 'message': message});

  ResponseBody _json(int status, Object body) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

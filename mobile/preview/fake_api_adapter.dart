import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'fake_ai_backend.dart';
import 'fake_reminders_backend.dart';
import 'preview_options.dart';
import 'sample_data.dart';

// Đủ lâu để thấy khung chờ ở trạng thái bình thường
const _latency = Duration(milliseconds: 400);
const _aiCommandPath = '/api/ai/command';

/// Giả backend ở tầng mạng: ApiClient, interceptor và mọi service chạy code
/// thật. Màn mới gọi đường dẫn nào thì thêm đường dẫn đó vào [_route].
class PreviewApiAdapter implements HttpClientAdapter {
  PreviewApiAdapter(
    this.state, {
    this.latency = _latency,
    this.ai = PreviewAi.ok,
  }) : _reminders = FakeRemindersBackend(empty: state == PreviewState.empty);

  final PreviewState state;
  final Duration latency;
  final PreviewAi ai;
  final FakeRemindersBackend _reminders;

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
    if (options.uri.path == _aiCommandPath) return _command(options);
    final reminder = _reminders.handle(
      options.method,
      options.uri.path,
      options.data,
    );
    if (reminder == null) {
      return _route('${options.method} ${options.uri.path}');
    }
    final error = reminder.error;
    return error == null
        ? _success(reminder.data)
        : _failure(reminder.status, error, reminder.message);
  }

  ResponseBody _command(RequestOptions options) {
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
    final body = options.data;
    final text = body is Map ? '${body['text']}' : '';
    return _success(fakeAiCommand(text, _reminders.openRows, DateTime.now()));
  }

  ResponseBody _route(String request) {
    final empty = state == PreviewState.empty;
    final now = DateTime.now();
    return switch (request) {
      'GET /api/settings' => _success(sampleSettings),
      'GET /api/auth/me' => _success(sampleUser),
      'POST /api/auth/google' => _success({
        'accessToken': 'preview-access',
        'refreshToken': 'preview-refresh',
        'user': sampleUser,
      }),
      'POST /api/auth/logout' => _success(null),
      'POST /api/ai/summary' => _success(
        empty ? emptySummary : sampleSummary(now),
      ),
      _ => _failure(404, 'NOT_FOUND', 'Bản xem thử chưa giả $request'),
    };
  }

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

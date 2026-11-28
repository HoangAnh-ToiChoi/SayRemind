import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Ghi lại request tại thời điểm gửi vì dio dùng lại (và sửa) RequestOptions khi gửi lại.
class SentRequest {
  SentRequest(RequestOptions options)
    : path = options.path,
      authorization = options.headers['Authorization'] as String?,
      body = options.data;

  final String path;
  final String? authorization;
  final Object? body;
}

typedef FakeHandler = Future<ResponseBody> Function(RequestOptions options);

class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.handler);

  final FakeHandler handler;
  final List<SentRequest> requests = [];

  List<SentRequest> sentTo(String path) =>
      requests.where((r) => r.path == path).toList();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(SentRequest(options));
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody jsonBody(int status, Object body) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

ResponseBody ok(Object? data) => jsonBody(200, {'success': true, 'data': data});

/// Đúng dạng lỗi của backend: `error` là mã chữ, `code` có thể là số.
ResponseBody apiError(int status, String error, {Object? code}) =>
    jsonBody(status, {
      'success': false,
      'message': 'lỗi $error',
      'code': code ?? error,
      'error': error,
    });

Never networkError(RequestOptions options) =>
    throw DioException.connectionError(
      requestOptions: options,
      reason: 'mất mạng',
    );

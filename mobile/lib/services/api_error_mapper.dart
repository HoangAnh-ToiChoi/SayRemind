import 'package:dio/dio.dart';

import 'api_exception.dart';

/// Mã lỗi luôn lấy ở `error`. Không đọc `code`: backend trả nó lúc là chữ,
/// lúc là số HTTP.
String? errorCodeOf(Object? body) {
  final error = body is Map ? body['error'] : null;
  return error is String ? error : null;
}

ApiException toApiException(DioException exception) {
  final cause = exception.error;
  if (cause is ApiException) return cause;
  final response = exception.response;
  if (response == null) return ApiException.network;
  final body = response.data;
  final message = body is Map ? body['message'] : null;
  return ApiException(
    message: message is String ? message : 'Có lỗi xảy ra. Thử lại sau.',
    code: errorCodeOf(body) ?? ApiException.unknownCode,
    statusCode: response.statusCode,
  );
}

/// Bóc `data` khỏi `{ success, data, message, meta }`.
Object? unwrapData(Object? body) {
  if (body is Map && body['success'] == true) return body['data'];
  throw ApiException.invalidResponse;
}

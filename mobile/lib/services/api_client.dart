import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/auth_storage/auth_providers.dart';
import '../core/auth_storage/auth_storage.dart';
import 'api_error_mapper.dart';
import 'token_refresh_interceptor.dart';

/// Đổi bằng `--dart-define=API_BASE_URL=...`; 10.0.2.2 là máy tính nhìn từ emulator.
const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:5000/api',
);

// Rộng vì server miễn phí có thể đang ngủ, phải chờ nó thức dậy
const _connectTimeout = Duration(seconds: 15);
const _receiveTimeout = Duration(seconds: 30);

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(
    storage: ref.watch(authStorageProvider),
    onSignedOut: () =>
        ref.read(authStatusProvider.notifier).markSessionExpired(),
  ),
);

/// Cửa duy nhất ra backend. Trả về phần `data`; lỗi luôn là ApiException.
class ApiClient {
  ApiClient({
    required AuthStorage storage,
    required void Function() onSignedOut,
    String baseUrl = apiBaseUrl,
    HttpClientAdapter? adapter,
  }) : _dio = _createDio(baseUrl, adapter) {
    _dio.interceptors.add(
      TokenRefreshInterceptor(
        storage: storage,
        onSignedOut: onSignedOut,
        client: _dio,
        refreshClient: _createDio(baseUrl, adapter),
      ),
    );
  }

  final Dio _dio;

  Future<Object?> get(String path, {Map<String, Object?>? query}) =>
      _send('GET', path, query: query);

  Future<Object?> post(String path, {Object? body}) =>
      _send('POST', path, body: body);

  Future<Object?> patch(String path, {Object? body}) =>
      _send('PATCH', path, body: body);

  Future<Object?> delete(String path) => _send('DELETE', path);

  Future<Object?> _send(
    String method,
    String path, {
    Object? body,
    Map<String, Object?>? query,
  }) async {
    try {
      final response = await _dio.request<Object?>(
        path,
        data: body,
        queryParameters: query,
        options: Options(method: method),
      );
      return unwrapData(response.data);
    } on DioException catch (error) {
      throw toApiException(error);
    }
  }

  static Dio _createDio(String baseUrl, HttpClientAdapter? adapter) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: _connectTimeout,
        receiveTimeout: _receiveTimeout,
      ),
    );
    if (adapter != null) dio.httpClientAdapter = adapter;
    return dio;
  }
}

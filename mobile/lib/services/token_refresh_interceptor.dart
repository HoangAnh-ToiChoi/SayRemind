import 'package:dio/dio.dart';

import '../core/auth_storage/auth_storage.dart';
import 'api_error_mapper.dart';
import 'api_exception.dart';

const _authHeader = 'Authorization';
const _retriedKey = 'retriedAfterRefresh';
const _refreshPath = '/auth/refresh';
const _publicPaths = {'/auth/google', _refreshPath};

String _bearer(String token) => 'Bearer $token';

/// Gắn access token; access hết hạn thì refresh đúng một lần rồi gửi lại.
class TokenRefreshInterceptor extends Interceptor {
  TokenRefreshInterceptor({
    required this.storage,
    required this.onSignedOut,
    required this.client,
    required this.refreshClient,
  });

  final AuthStorage storage;
  final void Function() onSignedOut;

  /// Dio chính, dùng để gửi lại request.
  final Dio client;

  /// Dio không gắn interceptor này, để lời gọi refresh không tự lặp.
  final Dio refreshClient;

  // Refresh token xoay vòng: hai lời gọi song song thì lời sau bị 401
  Future<void>? _refreshing;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (_publicPaths.contains(options.path)) return handler.next(options);
    try {
      final tokens = await storage.read();
      if (tokens != null) {
        options.headers[_authHeader] = _bearer(tokens.accessToken);
      }
      handler.next(options);
    } on Exception catch (error) {
      handler.reject(DioException(requestOptions: options, error: error));
    }
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (!_shouldRefresh(err)) return handler.next(err);
    final options = err.requestOptions;
    try {
      await _refreshOnce(options.headers[_authHeader]);
      options.extra[_retriedKey] = true;
      options.headers.remove(_authHeader);
      handler.resolve(await client.fetch<Object?>(options));
    } on DioException catch (error) {
      handler.next(error);
    } on Exception catch (error) {
      handler.next(DioException(requestOptions: options, error: error));
    }
  }

  bool _shouldRefresh(DioException err) {
    final options = err.requestOptions;
    return err.response?.statusCode == 401 &&
        errorCodeOf(err.response?.data) == 'ACCESS_TOKEN_EXPIRED' &&
        options.extra[_retriedKey] != true &&
        !_publicPaths.contains(options.path);
  }

  Future<void> _refreshOnce(Object? sentHeader) {
    return _refreshing ??= _refresh(sentHeader).whenComplete(() {
      _refreshing = null;
    });
  }

  Future<void> _refresh(Object? sentHeader) async {
    final tokens = await storage.read();
    if (tokens == null) return;
    // 401 về trễ: request khác đã đổi token xong, chỉ cần gửi lại
    if (sentHeader != _bearer(tokens.accessToken)) return;

    final Response<Object?> response;
    try {
      response = await refreshClient.post<Object?>(
        _refreshPath,
        data: {'refreshToken': tokens.refreshToken},
      );
    } on DioException catch (error) {
      // Chỉ 401 mới chắc phiên đã chết; mất mạng hay server lỗi thì giữ token
      if (error.response?.statusCode == 401) await _endSession(tokens);
      rethrow;
    }

    final fresh = _parseTokens(response.data);
    // Đăng xuất / đăng nhập lại trong lúc chờ thì bỏ cặp vừa nhận
    if (await _isCurrent(tokens)) await storage.save(fresh);
  }

  Future<void> _endSession(AuthTokens used) async {
    if (!await _isCurrent(used)) return;
    await storage.clear();
    onSignedOut();
  }

  Future<bool> _isCurrent(AuthTokens used) async {
    final latest = await storage.read();
    return latest?.refreshToken == used.refreshToken;
  }

  AuthTokens _parseTokens(Object? body) {
    if (unwrapData(body) case {
      'accessToken': final String access,
      'refreshToken': final String refresh,
    }) {
      return AuthTokens(accessToken: access, refreshToken: refresh);
    }
    throw ApiException.invalidResponse;
  }
}

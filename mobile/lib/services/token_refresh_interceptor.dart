import 'dart:async';

import 'package:dio/dio.dart';

import '../core/auth_storage/auth_storage.dart';
import 'api_error_mapper.dart';
import 'api_exception.dart';

const _authHeader = 'Authorization';
const _retriedKey = 'retriedAfterRefresh';
const _refreshPath = '/auth/refresh';
const _accountPath = '/auth/me';
const _publicPaths = {'/auth/google', _refreshPath};
// Gửi lại cũng vô ích: giữ token này thì người dùng kẹt, phải đăng nhập lại
const _rejectedCodes = {'ACCESS_TOKEN_INVALID', 'ACCESS_TOKEN_MISSING'};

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

  /// Được chờ: trạng thái phải đổi xong trước khi lỗi tới nơi gọi.
  final FutureOr<void> Function() onSignedOut;

  /// Dio chính, dùng để gửi lại request.
  final Dio client;

  /// Dio không gắn interceptor này, để lời gọi refresh không tự lặp.
  final Dio refreshClient;

  // Refresh token xoay vòng: hai lời gọi song song thì lời sau bị 401
  Future<void>? _refreshing;

  // Dấu vết xoay vòng của phiên đang dùng: header đã bị thay và access mới nhất.
  // Nhờ nó phân biệt "token vừa được refresh" với "đã đăng nhập tài khoản khác"
  final Set<Object?> _rotatedHeaders = {};
  String? _rotatedTo;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_needsToken(options)) return handler.next(options);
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
    final options = err.requestOptions;
    if (err.response?.statusCode != 401 || !_needsToken(options)) {
      return handler.next(err);
    }
    final sentHeader = options.headers[_authHeader];
    final code = errorCodeOf(err.response?.data);
    final canRefresh =
        code == 'ACCESS_TOKEN_EXPIRED' && options.extra[_retriedKey] != true;
    try {
      if (_rejectedCodes.contains(code)) await _endRejectedSession(sentHeader);
      // Chính lệnh xóa tài khoản phải refresh: refresh đó bỏ cờ chờ, mà lệnh
      // sắp gửi lại vẫn cần cờ phòng khi mất câu trả lời hay tắt app
      final attemptAt = _isAccountDelete(options)
          ? await storage.readAttemptAt()
          : null;
      if (!canRefresh || !await _renewFor(sentHeader)) return handler.next(err);
      if (attemptAt != null) {
        await storage.savePending(PendingCleanup.deleteAttempt, at: attemptAt);
      }
      options.extra[_retriedKey] = true;
      options.headers.remove(_authHeader);
      handler.resolve(await client.fetch<Object?>(options));
    } on DioException catch (error) {
      handler.next(error);
    } on Exception catch (error) {
      handler.next(DioException(requestOptions: options, error: error));
    }
  }

  bool _isAccountDelete(RequestOptions options) =>
      options.method == 'DELETE' && options.path == _accountPath;

  /// Token chỉ đi tới đúng máy chủ của mình, kể cả khi request dùng URL đầy đủ.
  bool _needsToken(RequestOptions options) {
    if (_publicPaths.contains(options.path)) return false;
    final base = Uri.parse(client.options.baseUrl);
    final target = options.uri;
    return target.scheme == base.scheme &&
        target.host == base.host &&
        target.port == base.port;
  }

  /// Trả true nếu request mang [sentHeader] được gửi lại bằng token hiện tại.
  Future<bool> _renewFor(Object? sentHeader) async {
    final tokens = await storage.read();
    if (tokens != null && sentHeader == _bearer(tokens.accessToken)) {
      await _refreshOnce(tokens);
    }
    final latest = await storage.read();
    if (latest == null) {
      await onSignedOut();
      return false;
    }
    // Khác phiên thì bỏ: không chạy lệnh của tài khoản cũ bằng tài khoản mới
    return latest.accessToken == _rotatedTo &&
        _rotatedHeaders.contains(sentHeader);
  }

  Future<void> _refreshOnce(AuthTokens tokens) {
    return _refreshing ??= _refresh(tokens).whenComplete(() {
      _refreshing = null;
    });
  }

  Future<void> _refresh(AuthTokens tokens) async {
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
    if (!await _isCurrent(tokens)) return;
    await storage.save(fresh);
    // Server chỉ cấp token mới khi tài khoản còn
    await forgetDeleteAttempt(storage);
    if (tokens.accessToken != _rotatedTo) _rotatedHeaders.clear();
    _rotatedHeaders.add(_bearer(tokens.accessToken));
    _rotatedTo = fresh.accessToken;
  }

  Future<void> _endRejectedSession(Object? sentHeader) async {
    final tokens = await storage.read();
    // Phản hồi trễ của phiên cũ không được đăng xuất phiên mới
    if (tokens != null && sentHeader != _bearer(tokens.accessToken)) return;
    await storage.clear();
    await onSignedOut();
  }

  Future<void> _endSession(AuthTokens used) async {
    if (!await _isCurrent(used)) return;
    await storage.clear();
    await onSignedOut();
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

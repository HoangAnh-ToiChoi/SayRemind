import 'fake_reminders_backend.dart';
import 'sample_data.dart';

FakeResult _ok(Object? data) =>
    (status: 200, data: data, error: null, message: 'OK');

/// Cài đặt, đăng xuất và xóa tài khoản giả. Cài đặt giữ trong bộ nhớ.
class FakeAccountBackend {
  FakeAccountBackend({this.deleteFails = false});

  /// `?delete=fail`: server không xóa được tài khoản.
  final bool deleteFails;
  final Map<String, Object?> _settings = {...sampleSettings};

  /// Trả null nếu đường dẫn không thuộc nhóm này.
  FakeResult? handle(String method, String path, Object? body) =>
      switch ('$method $path') {
        'GET /api/settings' => _ok({..._settings}),
        'PATCH /api/settings' => _update(body),
        'POST /api/auth/logout' => _ok(null),
        'DELETE /api/auth/me' => _delete(),
        _ => null,
      };

  FakeResult _update(Object? body) {
    if (body is Map) _settings.addAll(body.cast<String, Object?>());
    return _ok({..._settings});
  }

  FakeResult _delete() => deleteFails
      ? (
          status: 500,
          data: null,
          error: 'INTERNAL_SERVER_ERROR',
          message: 'Máy chủ chưa xóa được tài khoản. Thử lại sau.',
        )
      : _ok(null);
}

import '../../../core/google_auth/google_auth_client.dart';
import '../../../services/api_exception.dart';

/// Câu hiện trên banner lỗi đăng nhập.
String loginErrorMessage(Object error) => switch (error) {
  ApiException(:final message) => message,
  GoogleAuthException(:final message) => message,
  _ => 'Không đăng nhập được. Thử lại.',
};

import 'package:sayremind/core/google_auth/google_auth_client.dart';

// Đủ lâu để thấy trạng thái đang đăng nhập
const _latency = Duration(milliseconds: 800);

/// Thay hộp chọn tài khoản Google: bấm là xong.
class PreviewGoogleAuthClient implements GoogleAuthClient {
  PreviewGoogleAuthClient({this.fails = false, this.latency = _latency});

  final bool fails;
  final Duration latency;

  @override
  Future<String?> requestIdToken() async {
    await Future<void>.delayed(latency);
    if (fails) {
      throw const GoogleAuthException('Không đăng nhập được bằng Google.');
    }
    return 'preview-id-token';
  }

  @override
  Future<void> signOut() async {}
}

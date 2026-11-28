/// Trạng thái ép lên mọi API giả, chọn bằng `?state=` trên URL.
enum PreviewState { data, empty, error, loading }

/// Đọc từ URL của bản xem thử, ví dụ `?state=empty&auth=out`.
/// Tham số đặt trước dấu `#`; giá trị lạ thì dùng mặc định (data, đã đăng nhập).
class PreviewOptions {
  const PreviewOptions({
    this.state = PreviewState.data,
    this.signedIn = true,
    this.loginFails = false,
    this.cached = false,
    this.ring = false,
  });

  factory PreviewOptions.fromUri(Uri uri) {
    final query = uri.queryParameters;
    return PreviewOptions(
      state:
          PreviewState.values.asNameMap()[query['state']] ?? PreviewState.data,
      signedIn: query['auth'] != 'out',
      loginFails: query['login'] == 'fail',
      cached: query['cache'] == '1',
      ring: query['ring'] == '1',
    );
  }

  final PreviewState state;
  final bool signedIn;

  /// `?login=fail`: bước đăng nhập Google giả báo lỗi.
  final bool loginFails;

  /// `?cache=1`: máy đã có bản lưu (thử cùng `state=error` / `loading`).
  final bool cached;

  /// `?ring=1`: mở app lúc một báo thức đang kêu.
  final bool ring;
}

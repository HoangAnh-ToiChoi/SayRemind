/// Trạng thái ép lên mọi API giả, chọn bằng `?state=` trên URL.
enum PreviewState { data, empty, error, loading }

/// `?ai=`: AI giả bình thường, lỗi (502), hết lượt (429) hay mất mạng.
enum PreviewAi { ok, down, quota, offline }

/// `?mic=`: nghe được, chưa cho micro, im lặng hay máy không có bộ nhận giọng.
enum PreviewMic { ok, denied, silent, unavailable }

/// `?avatar=`: không có ảnh, ảnh giả tải được, hay đường dẫn ảnh tải hỏng.
enum PreviewAvatar { none, photo, broken }

/// Đọc từ URL của bản xem thử, ví dụ `?state=empty&auth=out`.
/// Tham số đặt trước dấu `#`; giá trị lạ thì dùng mặc định (data, đã đăng nhập).
class PreviewOptions {
  const PreviewOptions({
    this.state = PreviewState.data,
    this.signedIn = true,
    this.loginFails = false,
    this.cached = false,
    this.ring = false,
    this.ai = PreviewAi.ok,
    this.mic = PreviewMic.ok,
    this.deleteFails = false,
    this.unsent = false,
    this.avatar = PreviewAvatar.none,
    this.allGranted = false,
    this.guide = false,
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
      ai: PreviewAi.values.asNameMap()[query['ai']] ?? PreviewAi.ok,
      mic: PreviewMic.values.asNameMap()[query['mic']] ?? PreviewMic.ok,
      deleteFails: query['delete'] == 'fail',
      unsent: query['unsent'] == '1',
      avatar:
          PreviewAvatar.values.asNameMap()[query['avatar']] ??
          PreviewAvatar.none,
      allGranted: query['perm'] == 'ok',
      guide: query['guide'] == '1',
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

  final PreviewAi ai;
  final PreviewMic mic;

  /// `?delete=fail`: xóa tài khoản bị server từ chối.
  final bool deleteFails;

  /// `?unsent=1`: còn một nút Xong chưa gửi được (thử hộp đăng xuất).
  final bool unsent;

  final PreviewAvatar avatar;

  /// `?perm=ok`: mọi quyền đã bật. Mặc định thiếu toàn màn hình và pin.
  final bool allGranted;

  /// `?guide=1`: mở app vào hướng dẫn cách dùng.
  final bool guide;
}

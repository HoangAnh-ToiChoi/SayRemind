/// Trạng thái ép lên mọi API giả, chọn bằng `?state=` trên URL.
enum PreviewState { data, empty, error, loading }

/// Đọc từ URL của bản xem thử, ví dụ `?state=empty&auth=out`.
/// Tham số đặt trước dấu `#`; giá trị lạ thì dùng mặc định (data, đã đăng nhập).
class PreviewOptions {
  const PreviewOptions({this.state = PreviewState.data, this.signedIn = true});

  factory PreviewOptions.fromUri(Uri uri) {
    final query = uri.queryParameters;
    return PreviewOptions(
      state:
          PreviewState.values.asNameMap()[query['state']] ?? PreviewState.data,
      signedIn: query['auth'] != 'out',
    );
  }

  final PreviewState state;
  final bool signedIn;
}

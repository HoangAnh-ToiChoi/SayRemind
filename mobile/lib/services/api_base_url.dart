/// Bản phát hành chỉ được gọi HTTPS, nếu không token đi trần trên mạng.
/// Ném lỗi ngay lúc khởi động để bản build sai không tới tay người dùng.
void ensureSecureBaseUrl(String url, {required bool isRelease}) {
  if (!isRelease) return;
  if (Uri.tryParse(url)?.scheme == 'https') return;
  throw StateError(
    'Bản release cần --dart-define=API_BASE_URL=https://... (đang là "$url")',
  );
}

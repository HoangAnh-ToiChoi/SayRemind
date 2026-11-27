// Client ID Google được phép đăng nhập (web + android), cách nhau bằng dấu phẩy
// Rỗng là lỗi cấu hình: ném lỗi thay vì để verifyIdToken chạy với audience trống
function getGoogleClientIds() {
  const ids = (process.env.GOOGLE_CLIENT_IDS || '')
    .split(',')
    .map(id => id.trim())
    .filter(Boolean);
  if (!ids.length) throw new Error('GOOGLE_CLIENT_IDS phải có ít nhất một client ID');
  return ids;
}

export { getGoogleClientIds };

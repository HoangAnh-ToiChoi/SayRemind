// Client ID Google được phép đăng nhập (web + android), cách nhau bằng dấu phẩy
const getGoogleClientIds = () => (process.env.GOOGLE_CLIENT_IDS || '')
  .split(',')
  .map(id => id.trim())
  .filter(Boolean);

export { getGoogleClientIds };

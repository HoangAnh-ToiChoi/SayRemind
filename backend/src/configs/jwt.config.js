// Mọi cấu hình JWT đọc ở đây (hàm, không phải hằng số, để test đổi env được)
const MIN_SECRET_LENGTH = 32;

function getJwtSecret() {
  const secret = process.env.JWT_SECRET;
  if (!secret || secret.length < MIN_SECRET_LENGTH) throw new Error(`JWT_SECRET phải có ít nhất ${MIN_SECRET_LENGTH} ký tự`);
  return secret;
}

// Access ngắn để lộ token cũng ít hại; refresh xoay vòng nên chỉ ai bỏ app 7 ngày mới phải đăng nhập lại
const getAccessTtl = () => '30m';
const getRefreshTtlDays = () => 7;

export { getJwtSecret, getAccessTtl, getRefreshTtlDays };

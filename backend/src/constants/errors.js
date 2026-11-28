const authorization = Object.freeze({
  ACCESS_TOKEN_MISSING: { statusCode: 401, code: 'ACCESS_TOKEN_MISSING', message: 'Vui lòng đăng nhập để tiếp tục.' },
  ACCESS_TOKEN_EXPIRED: { statusCode: 401, code: 'ACCESS_TOKEN_EXPIRED', message: 'Phiên đăng nhập đã hết hạn.' },
  ACCESS_TOKEN_INVALID: { statusCode: 401, code: 'ACCESS_TOKEN_INVALID', message: 'Access token không hợp lệ.' },
});

// Đăng nhập Google và phiên (refresh token)
const auth = Object.freeze({
  GOOGLE_TOKEN_INVALID: { statusCode: 401, code: 'GOOGLE_TOKEN_INVALID', message: 'Đăng nhập Google không hợp lệ hoặc đã hết hạn.' },
  GOOGLE_EMAIL_UNVERIFIED: { statusCode: 401, code: 'GOOGLE_EMAIL_UNVERIFIED', message: 'Email Google chưa được xác minh.' },
  REFRESH_TOKEN_INVALID: { statusCode: 401, code: 'REFRESH_TOKEN_INVALID', message: 'Phiên đăng nhập không còn hiệu lực, vui lòng đăng nhập lại.' },
  USER_NOT_FOUND: { statusCode: 404, code: 'USER_NOT_FOUND', message: 'Không tìm thấy tài khoản.' },
});

// Lịch nhắc
const reminder = Object.freeze({
  NOT_FOUND: { statusCode: 404, code: 'REMINDER_NOT_FOUND', message: 'Không tìm thấy lịch nhắc.' },
  IN_PAST: { statusCode: 400, code: 'REMINDER_IN_PAST', message: 'Lịch không lặp phải có giờ nhắc ở tương lai.' },
  REPEATING_CANNOT_DONE: { statusCode: 400, code: 'REMINDER_REPEATING_CANNOT_DONE', message: 'Lịch lặp không thể đánh dấu xong.' },
});

// Trợ lý AI; app thấy hai mã này thì chuyển sang nhập tay
const ai = Object.freeze({
  AI_UNAVAILABLE: { statusCode: 502, code: 'AI_UNAVAILABLE', message: 'Trợ lý AI đang không phản hồi, vui lòng thử lại hoặc nhập tay.' },
  AI_QUOTA_EXCEEDED: { statusCode: 429, code: 'AI_QUOTA_EXCEEDED', message: 'Bạn đã dùng hết lượt AI hôm nay.' },
});

// Lỗi chung của server (errorHandle.controller dùng khi gặp lỗi không phải AppError)
const common = Object.freeze({
  INTERNAL_SERVER_ERROR: { statusCode: 500, code: 'INTERNAL_SERVER_ERROR', message: 'Lỗi máy chủ, vui lòng thử lại sau' },
  VALIDATION_ERROR: { statusCode: 400, code: 'VALIDATION_ERROR', message: 'Dữ liệu không hợp lệ' },
  MALFORMED_JSON: { statusCode: 400, code: 'MALFORMED_JSON', message: 'Request body không phải JSON hợp lệ' },
  PAYLOAD_TOO_LARGE: { statusCode: 413, code: 'PAYLOAD_TOO_LARGE', message: 'Dữ liệu gửi lên quá lớn.' },
  ROUTE_NOT_FOUND: { statusCode: 404, code: 'ROUTE_NOT_FOUND', message: 'Endpoint not found' },
  TOO_MANY_REQUESTS: { statusCode: 429, code: 'TOO_MANY_REQUESTS', message: 'Quá nhiều yêu cầu, vui lòng thử lại sau.' },
});

// Mã lỗi của Postgres/Supabase (khóa là SQLSTATE)
const postgres = Object.freeze({
  23505: { statusCode: 409, code: 'DUPLICATE_ENTRY', message: 'Dữ liệu đã tồn tại (unique constraint violation)' },
  23503: { statusCode: 400, code: 'INVALID_REFERENCE', message: 'Tham chiếu không hợp lệ (foreign key violation)' },
  '22P02': { statusCode: 400, code: 'INVALID_DATA_FORMAT', message: 'Dữ liệu có định dạng không hợp lệ' },
});

/**
 * AppError — lỗi nghiệp vụ của ứng dụng (isOperational = true), được `appError` ở errorHandle.controller đổi thành response.
 * Chỉ một cách tạo: truyền định nghĩa dựng sẵn ở file này, không tự gõ chữ hay mã ở nơi ném lỗi.
 *   throw new AppError(authorization.ACCESS_TOKEN_EXPIRED);
 *   throw new AppError(nhom.dinhNghiaCoThamSo(x));   // định nghĩa có phần thay đổi thì là hàm
 * `code` (FE đọc) và `errorCode` (trường `error` của response) đều lấy từ `definition.code`.
 */
class AppError extends Error {
  constructor({ statusCode, code, message, details = null }) {
    super(message);
    this.statusCode = statusCode;
    this.isOperational = true;
    this.code = code;
    this.errorCode = code;
    this.details = details;
  }
}

// AppError cần `new` ở mọi nơi nên xuất theo tên (ngoại lệ của quy ước "chỉ export default bản dùng chung")
export { authorization, auth, reminder, ai, common, postgres, AppError };

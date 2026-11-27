const authorization = Object.freeze({
  ACCESS_TOKEN_MISSING: { statusCode: 401, code: 'ACCESS_TOKEN_MISSING', message: 'Vui lòng đăng nhập để tiếp tục.' },
  ACCESS_TOKEN_EXPIRED: { statusCode: 401, code: 'ACCESS_TOKEN_EXPIRED', message: 'Phiên đăng nhập đã hết hạn.' },
  ACCESS_TOKEN_INVALID: { statusCode: 401, code: 'ACCESS_TOKEN_INVALID', message: 'Access token không hợp lệ.' },
});

// Lỗi chung của server (errorHandle.controller dùng khi gặp lỗi không phải AppError)
const common = Object.freeze({
  INTERNAL_SERVER_ERROR: { statusCode: 500, code: 'INTERNAL_SERVER_ERROR', message: 'Lỗi máy chủ, vui lòng thử lại sau' },
  VALIDATION_ERROR: { statusCode: 400, code: 'VALIDATION_ERROR', message: 'Dữ liệu không hợp lệ' },
  MALFORMED_JSON: { statusCode: 400, code: 'MALFORMED_JSON', message: 'Request body không phải JSON hợp lệ' },
  ROUTE_NOT_FOUND: { statusCode: 404, code: 'ROUTE_NOT_FOUND', message: 'Endpoint not found' },
  INVALID_TOKEN: { statusCode: 401, code: 'INVALID_TOKEN', message: 'Token không hợp lệ' },
  TOKEN_EXPIRED: { statusCode: 401, code: 'TOKEN_EXPIRED', message: 'Phiên đăng nhập đã hết hạn' },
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
export { authorization, common, postgres, AppError };

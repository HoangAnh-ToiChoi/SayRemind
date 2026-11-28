import { ZodError } from 'zod';
import { isTest } from '~/configs/server.config.js';
import { authorization, common, postgres } from '~/constants/errors.js';

// Lỗi Supabase là object không có stack; không ghi details vì có thể chứa dữ liệu người dùng
export function describeError(err) {
  return err.stack ?? `${err.code} ${err.message}`;
}

/**
 * Hàm phụ là `static #` và gọi qua tên class vì app.js gắn `notFound` / `handle` vào Express không bind `this`.
 * Mỗi mapper nhận một lỗi, nhận ra thì trả { statusCode, code, errorCode, message, details }, không thì null.
 * `code` là số HTTP (hoặc mã chữ của AppError); `errorCode` là mã chuẩn UPPER_SNAKE_CASE.
 */
class ErrorHandleController {
  /** Cho test và nơi khác cần đổi lỗi mà không qua response. */
  resolve(err) {
    return ErrorHandleController.#resolveError(err);
  }

  /** Route không khớp. */
  notFound(req, res) {
    return res.error(ErrorHandleController.#build(common.ROUTE_NOT_FOUND));
  }

  /** Điểm cuối của mọi lỗi: đổi lỗi thành response chuẩn; lỗi 5xx ghi ra stderr (trừ khi chạy test). */
  handle(err, req, res, _next) {
    const resolved = ErrorHandleController.#resolveError(err);
    if (resolved.statusCode >= 500 && !isTest()) process.stderr.write(`Server error: ${err.stack}\n`);
    return res.error(resolved);
  }

  /** Đổi một lỗi bất kỳ thành thông tin response, thử lần lượt từng mapper. Lỗi không nhận ra → 500, không lộ chi tiết nội bộ. */
  static #resolveError(err) {
    const resolved = ErrorHandleController.#zodError(err)
      ?? ErrorHandleController.#postgresError(err)
      ?? ErrorHandleController.#jwtError(err)
      ?? ErrorHandleController.#bodyParserError(err)
      ?? ErrorHandleController.#appError(err);
    return resolved ?? ErrorHandleController.#build(common.INTERNAL_SERVER_ERROR);
  }

  static #build({ statusCode, code, message }, details = null) {
    return { statusCode, code: statusCode, errorCode: code, message, details };
  }

  static #ownEntry(table, key) {
    return typeof key === 'string' && Object.hasOwn(table, key) && table[key];
  }

  static #zodError(err) {
    if (!(err instanceof ZodError)) return null;
    const details = err.issues.map(issue => ({
      field: issue.path.join('.'),
      message: issue.message,
    }));
    return ErrorHandleController.#build(common.VALIDATION_ERROR, details);
  }

  static #postgresError(err) {
    const mapped = ErrorHandleController.#ownEntry(postgres, err.code);
    return mapped ? ErrorHandleController.#build(mapped) : null;
  }

  static #jwtError(err) {
    if (err.name === 'JsonWebTokenError') return ErrorHandleController.#build(authorization.ACCESS_TOKEN_INVALID);
    if (err.name === 'TokenExpiredError') return ErrorHandleController.#build(authorization.ACCESS_TOKEN_EXPIRED);
    return null;
  }

  static #bodyParserError(err) {
    if (err.type === 'entity.parse.failed') return ErrorHandleController.#build(common.MALFORMED_JSON);
    if (err.type === 'entity.too.large') return ErrorHandleController.#build(common.PAYLOAD_TOO_LARGE);
    return null;
  }

  static #appError(err) {
    if (!err.isOperational) return null;
    const statusCode = err.statusCode || 400;
    return {
      statusCode,
      code: err.code || statusCode,
      errorCode: err.errorCode || 'BAD_REQUEST',
      message: err.message,
      details: err.details ?? null,
    };
  }
}

export default new ErrorHandleController();

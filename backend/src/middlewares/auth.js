import jwt from 'jsonwebtoken';
import { getJwtSecret } from '~/configs/jwt.config.js';
import { AppError, authorization } from '~/constants/errors.js';

const BEARER_PREFIX = 'Bearer ';

const extractToken = req => {
  const header = req.headers.authorization || '';
  return header.startsWith(BEARER_PREFIX) ? header.slice(BEARER_PREFIX.length) : null;
};

const verifyAccess = token => {
  // Lấy ngoài try: thiếu cấu hình phải ra 500, không được đổ lỗi cho token
  const secret = getJwtSecret();
  try {
    return jwt.verify(token, secret, { algorithms: ['HS256'] });
  } catch (error) {
    if (error.name === 'TokenExpiredError') throw new AppError(authorization.ACCESS_TOKEN_EXPIRED);
    throw new AppError(authorization.ACCESS_TOKEN_INVALID);
  }
};

// App mobile gửi token bằng header, không cookie
const auth = (req, res, next) => {
  const token = extractToken(req);
  if (!token) throw new AppError(authorization.ACCESS_TOKEN_MISSING);
  const { sub, sid } = verifyAccess(token);
  if (!sub) throw new AppError(authorization.ACCESS_TOKEN_INVALID);
  req.user = { id: sub, sid };
  next();
};

export { auth };

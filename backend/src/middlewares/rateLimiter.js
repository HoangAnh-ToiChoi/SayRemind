import rateLimit from 'express-rate-limit';
import { RATE_LIMITS } from '~/constants/rateLimit.js';
import { common } from '~/constants/errors.js';

const { TOO_MANY_REQUESTS: definition } = common;
const tooManyRequests = { statusCode: definition.statusCode, message: definition.message, code: definition.statusCode, errorCode: definition.code };

const createLimiter = ({ max, windowMs, ...options }) => rateLimit({
  windowMs,
  max,
  standardHeaders: true,
  legacyHeaders: false,
  ...options,
  handler: (req, res) => res.error(tooManyRequests),
});

const apiLimiter = createLimiter(RATE_LIMITS.general);
const authLimiter = createLimiter(RATE_LIMITS.auth);
// Gắn sau auth. Đếm theo tài khoản: đổi mạng không lách được, người chung wifi không bị chặn lây
const aiLimiter = createLimiter({ ...RATE_LIMITS.ai, keyGenerator: (req) => req.user.id });

export { apiLimiter, authLimiter, aiLimiter };

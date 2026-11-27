import rateLimit from 'express-rate-limit';
import { RATE_LIMITS } from '~/constants/rateLimit.js';
import { common } from '~/constants/errors.js';

const createLimiter = ({ max, windowMs }) => rateLimit({
  windowMs,
  max,
  standardHeaders: true,
  legacyHeaders: false,
  handler: (req, res) => res.error({ ...common.TOO_MANY_REQUESTS, code: common.TOO_MANY_REQUESTS.statusCode, errorCode: common.TOO_MANY_REQUESTS.code }),
});

const apiLimiter = createLimiter(RATE_LIMITS.general);
const authLimiter = createLimiter(RATE_LIMITS.auth);
const aiLimiter = createLimiter(RATE_LIMITS.ai);

export { apiLimiter, authLimiter, aiLimiter };

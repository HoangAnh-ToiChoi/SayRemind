import rateLimit from 'express-rate-limit';
import { RATE_LIMITS } from '~/constants/rateLimit.js';
import { common } from '~/constants/errors.js';

const { TOO_MANY_REQUESTS: definition } = common;
const tooManyRequests = { statusCode: definition.statusCode, message: definition.message, code: definition.statusCode, errorCode: definition.code };

const createLimiter = ({ max, windowMs }) => rateLimit({
  windowMs,
  max,
  standardHeaders: true,
  legacyHeaders: false,
  handler: (req, res) => res.error(tooManyRequests),
});

const apiLimiter = createLimiter(RATE_LIMITS.general);
const authLimiter = createLimiter(RATE_LIMITS.auth);
const aiLimiter = createLimiter(RATE_LIMITS.ai);

export { apiLimiter, authLimiter, aiLimiter };

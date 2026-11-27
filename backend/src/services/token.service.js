import crypto from 'node:crypto';
import jwt from 'jsonwebtoken';
import { getJwtSecret, getAccessTtl, getRefreshTtlDays } from '~/configs/jwt.config.js';
import hashUtil from '~/utils/hash.js';

const REFRESH_BYTES = 48;
const DAY_MS = 24 * 60 * 60 * 1000;

class TokenService {
  signAccess({ userId, sessionId }) {
    return jwt.sign({ sid: sessionId }, getJwtSecret(), {
      algorithm: 'HS256',
      subject: userId,
      expiresIn: getAccessTtl(),
    });
  }

  // Token gốc chỉ trả cho app; DB chỉ lưu hash để lộ DB cũng không dùng được token
  createRefreshToken() {
    const refreshToken = crypto.randomBytes(REFRESH_BYTES).toString('base64url');
    return {
      refreshToken,
      refreshTokenHash: hashUtil.sha256(refreshToken),
      expiresAt: new Date(Date.now() + getRefreshTtlDays() * DAY_MS),
    };
  }
}

export default new TokenService();

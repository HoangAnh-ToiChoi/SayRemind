import crypto from 'node:crypto';

// Refresh token đã đủ ngẫu nhiên (48 byte) nên SHA-256 nhanh là đủ, không cần bcrypt
class HashUtil {
  sha256(value) {
    return crypto.createHash('sha256').update(value).digest('hex');
  }
}

export default new HashUtil();

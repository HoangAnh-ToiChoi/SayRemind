import { OAuth2Client } from 'google-auth-library';
import { getGoogleClientIds } from '~/configs/google.config.js';
import { AppError, auth } from '~/constants/errors.js';

class GoogleVerifyService {
  #client = new OAuth2Client();

  async verify(idToken) {
    const payload = await this.#getPayload(idToken);
    // Chỉ `=== true`: thiếu trường hoặc false đều coi là chưa xác minh
    if (payload.email_verified !== true) throw new AppError(auth.GOOGLE_EMAIL_UNVERIFIED);
    return {
      googleSub: payload.sub,
      email: payload.email,
      fullName: payload.name ?? null,
      avatarUrl: payload.picture ?? null,
    };
  }

  // Thư viện ném nhiều loại lỗi (chữ ký, hết hạn, sai audience, mạng): đổi hết thành một lỗi 401.
  // Cố ý không log idToken.
  async #getPayload(idToken) {
    // Lấy ngoài try: thiếu cấu hình phải nổ 500, không được ngụy trang thành token sai
    const audience = getGoogleClientIds();
    let payload;
    try {
      const ticket = await this.#client.verifyIdToken({ idToken, audience });
      payload = ticket.getPayload();
    } catch {
      throw new AppError(auth.GOOGLE_TOKEN_INVALID);
    }
    if (!payload?.sub) throw new AppError(auth.GOOGLE_TOKEN_INVALID);
    return payload;
  }
}

export default new GoogleVerifyService();

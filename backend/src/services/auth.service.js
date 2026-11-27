import { AppError, auth } from '~/constants/errors.js';
import userModel from '~/models/user.model.js';
import sessionModel from '~/models/session.model.js';
import hashUtil from '~/utils/hash.js';
import googleVerifyService from '~/services/googleVerify.service.js';
import tokenService from '~/services/token.service.js';

class AuthService {
  async loginWithGoogle(idToken) {
    const profile = await googleVerifyService.verify(idToken);
    const user = await userModel.upsertByGoogleSub(profile);
    return this.#issueTokens(user);
  }

  // Xoay vòng: mỗi refresh token dùng đúng một lần
  async refresh(refreshToken) {
    const session = await sessionModel.findByHash(hashUtil.sha256(refreshToken));
    if (!session) throw new AppError(auth.REFRESH_TOKEN_INVALID);
    const deleted = await sessionModel.deleteById(session.id, session.user_id);
    // Hết hạn: đã xóa ở trên. Deleted = 0: request song song đã dùng token này trước
    if (!deleted || this.#isExpired(session)) throw new AppError(auth.REFRESH_TOKEN_INVALID);
    const user = await userModel.findById(session.user_id);
    if (!user) throw new AppError(auth.REFRESH_TOKEN_INVALID);
    return this.#issueTokens(user);
  }

  async logout(userId, sessionId) {
    await sessionModel.deleteByIdAndUser(sessionId, userId);
  }

  async getMe(userId) {
    const user = await userModel.findById(userId);
    if (!user) throw new AppError(auth.USER_NOT_FOUND);
    return user;
  }

  async deleteMe(userId) {
    await userModel.deleteById(userId);
  }

  #isExpired(session) {
    return new Date(session.expires_at) <= new Date();
  }

  async #issueTokens(user) {
    const { refreshToken, refreshTokenHash, expiresAt } = tokenService.createRefreshToken();
    const session = await sessionModel.create({ userId: user.id, refreshTokenHash, expiresAt });
    const accessToken = tokenService.signAccess({ userId: user.id, sessionId: session.id });
    return { accessToken, refreshToken, user };
  }
}

export default new AuthService();

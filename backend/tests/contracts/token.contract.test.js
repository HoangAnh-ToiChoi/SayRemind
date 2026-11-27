import { describe, it } from 'node:test';
import assert from 'node:assert/strict';
import jwt from 'jsonwebtoken';
import { auth } from '~/middlewares/auth.js';
import { createJsonApp, withServer, requestJson } from './helpers/http.js';

const { default: tokenService } = await import('~/services/token.service.js');
const { default: hashUtil } = await import('~/utils/hash.js');

const probeApp = () => createJsonApp(probe => probe.get('/probe', auth, (req, res) => res.success(req.user)));

describe('services/token.service.js', () => {
  it('access token HS256, hạn 15 phút, middleware auth đọc đúng sub/sid', async () => {
    const token = tokenService.signAccess({ userId: 'user-1', sessionId: 'sess-1' });
    const decoded = jwt.decode(token, { complete: true });
    assert.equal(decoded.header.alg, 'HS256');
    assert.equal(decoded.payload.exp - decoded.payload.iat, 15 * 60);
    await withServer(probeApp(), async ({ baseUrl }) => {
      const { status, json } = await requestJson(baseUrl, '/probe', { token });
      assert.equal(status, 200);
      assert.deepEqual(json.data, { id: 'user-1', sid: 'sess-1' });
    });
  });

  it('access token ký bằng khóa khác bị middleware từ chối', async () => {
    const forged = jwt.sign({ sid: 's' }, 'khac-khoa-khac-khoa-khac-khoa-khac-khoa', { subject: 'u' });
    await withServer(probeApp(), async ({ baseUrl }) => {
      const { status, json } = await requestJson(baseUrl, '/probe', { token: forged });
      assert.equal(status, 401);
      assert.equal(json.error, 'ACCESS_TOKEN_INVALID');
    });
  });

  it('refresh token 48 byte base64url, DB chỉ nhận SHA-256 hex, hạn 30 ngày', () => {
    const { refreshToken, refreshTokenHash, expiresAt } = tokenService.createRefreshToken();
    assert.equal(Buffer.from(refreshToken, 'base64url').length, 48);
    assert.match(refreshToken, /^[A-Za-z0-9_-]{64}$/);
    assert.match(refreshTokenHash, /^[0-9a-f]{64}$/);
    assert.equal(refreshTokenHash, hashUtil.sha256(refreshToken));
    const days = (expiresAt.getTime() - Date.now()) / 86400000;
    assert.ok(days > 29.99 && days <= 30);
  });

  it('hai refresh token liên tiếp khác nhau', () => {
    assert.notEqual(tokenService.createRefreshToken().refreshToken, tokenService.createRefreshToken().refreshToken);
  });
});

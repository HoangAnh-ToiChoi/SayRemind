import { describe, it, beforeEach, mock } from 'node:test';
import assert from 'node:assert/strict';
import jwt from 'jsonwebtoken';
import { mockService, srcUrl } from './helpers/mockService.js';
import { withServer, requestJson } from './helpers/http.js';

// Bỏ giới hạn tốc độ để test không phụ thuộc số lần gọi
const passThrough = (req, res, next) => next();
mock.module(srcUrl('middlewares/rateLimiter.js'), {
  namedExports: { authLimiter: passThrough, apiLimiter: passThrough, aiLimiter: passThrough },
});
const googleRef = mockService(srcUrl('services/googleVerify.service.js'));
const userRef = mockService(srcUrl('models/user.model.js'));
const sessionRef = mockService(srcUrl('models/session.model.js'));

const { default: app } = await import('~/app.js');
const { AppError, auth } = await import('~/constants/errors.js');
const { default: hashUtil } = await import('~/utils/hash.js');
const { default: tokenService } = await import('~/services/token.service.js');

const IDTOKEN = 'i'.repeat(40);
const profile = { googleSub: 'g-1', email: 'a@b.com', fullName: 'An', avatarUrl: 'http://img/a.png' };
const userRow = { id: 'user-1', email: 'a@b.com', full_name: 'An', avatar_url: 'http://img/a.png' };

let sessions;
let users;
let calls;

beforeEach(() => {
  sessions = new Map();
  users = new Map([['user-1', { ...userRow }]]);
  calls = { upsert: [], deletedUsers: [], deletedSessions: [] };
  let seq = 0;
  googleRef.current = { verify: async () => profile };
  userRef.current = {
    upsertByGoogleSub: async input => { calls.upsert.push(input); return { ...userRow, full_name: input.fullName }; },
    findById: async id => users.get(id) ?? null,
    deleteById: async id => { calls.deletedUsers.push(id); users.delete(id); },
  };
  sessionRef.current = {
    create: async ({ userId, refreshTokenHash, expiresAt }) => {
      seq += 1;
      const row = { id: `sess-${seq}`, user_id: userId, refresh_token_hash: refreshTokenHash, expires_at: expiresAt.toISOString() };
      sessions.set(row.id, row);
      return row;
    },
    findByHash: async hash => [...sessions.values()].find(s => s.refresh_token_hash === hash) ?? null,
    deleteById: async (id, userId) => (sessions.delete(id) ? 1 : 0),
    deleteByIdAndUser: async (id, userId) => {
      calls.deletedSessions.push({ id, userId });
      return sessions.delete(id) ? 1 : 0;
    },
  };
});

const post = (baseUrl, path, body, token) => requestJson(baseUrl, `/api/auth${path}`, { method: 'POST', body, token });
const login = async baseUrl => (await post(baseUrl, '/google', { idToken: IDTOKEN })).json.data;

describe('POST /api/auth/google', () => {
  it('user mới: 200, trả cặp token + user, DB chỉ lưu hash', async () => {
    await withServer(app, async ({ baseUrl }) => {
      const { status, json } = await post(baseUrl, '/google', { idToken: IDTOKEN });
      assert.equal(status, 200);
      assert.deepEqual(json.data.user, userRow);
      const claims = jwt.decode(json.data.accessToken);
      assert.equal(claims.sub, 'user-1');
      assert.equal(claims.sid, 'sess-1');
      const [row] = sessions.values();
      assert.equal(row.refresh_token_hash, hashUtil.sha256(json.data.refreshToken));
      assert.notEqual(row.refresh_token_hash, json.data.refreshToken);
      assert.deepEqual(calls.upsert, [profile]);
    });
  });

  it('user cũ: cập nhật tên theo Google, vẫn đăng nhập được', async () => {
    googleRef.current = { verify: async () => ({ ...profile, fullName: 'An Mới' }) };
    await withServer(app, async ({ baseUrl }) => {
      const { status, json } = await post(baseUrl, '/google', { idToken: IDTOKEN });
      assert.equal(status, 200);
      assert.equal(json.data.user.full_name, 'An Mới');
      assert.equal(calls.upsert[0].fullName, 'An Mới');
    });
  });

  it('idToken sai → 401 GOOGLE_TOKEN_INVALID, không tạo phiên', async () => {
    googleRef.current = { verify: async () => { throw new AppError(auth.GOOGLE_TOKEN_INVALID); } };
    await withServer(app, async ({ baseUrl }) => {
      const { status, json } = await post(baseUrl, '/google', { idToken: IDTOKEN });
      assert.equal(status, 401);
      assert.equal(json.error, 'GOOGLE_TOKEN_INVALID');
      assert.equal(sessions.size, 0);
    });
  });

  it('email chưa xác minh → 401 GOOGLE_EMAIL_UNVERIFIED', async () => {
    googleRef.current = { verify: async () => { throw new AppError(auth.GOOGLE_EMAIL_UNVERIFIED); } };
    await withServer(app, async ({ baseUrl }) => {
      const { status, json } = await post(baseUrl, '/google', { idToken: IDTOKEN });
      assert.equal(status, 401);
      assert.equal(json.error, 'GOOGLE_EMAIL_UNVERIFIED');
    });
  });

  it('thiếu hoặc sai dạng idToken → 400 VALIDATION_ERROR', async () => {
    await withServer(app, async ({ baseUrl }) => {
      for (const body of [{}, { idToken: 'ngan' }, { idToken: 123 }]) {
        const { status, json } = await post(baseUrl, '/google', body);
        assert.equal(status, 400);
        assert.equal(json.error, 'VALIDATION_ERROR');
      }
    });
  });
});

describe('POST /api/auth/refresh', () => {
  it('đúng → cặp mới, session cũ bị xóa, dùng lại token cũ → 401', async () => {
    await withServer(app, async ({ baseUrl }) => {
      const first = await login(baseUrl);
      const { status, json } = await post(baseUrl, '/refresh', { refreshToken: first.refreshToken });
      assert.equal(status, 200);
      assert.notEqual(json.data.refreshToken, first.refreshToken);
      assert.equal(jwt.decode(json.data.accessToken).sub, 'user-1');
      assert.equal(sessions.has('sess-1'), false);
      assert.equal(sessions.size, 1);
      const reuse = await post(baseUrl, '/refresh', { refreshToken: first.refreshToken });
      assert.equal(reuse.status, 401);
      assert.equal(reuse.json.error, 'REFRESH_TOKEN_INVALID');
    });
  });

  it('không thấy session → 401 REFRESH_TOKEN_INVALID', async () => {
    await withServer(app, async ({ baseUrl }) => {
      const { status, json } = await post(baseUrl, '/refresh', { refreshToken: 'r'.repeat(64) });
      assert.equal(status, 401);
      assert.equal(json.error, 'REFRESH_TOKEN_INVALID');
    });
  });

  it('hết hạn → 401 và session bị xóa', async () => {
    await withServer(app, async ({ baseUrl }) => {
      const first = await login(baseUrl);
      sessions.get('sess-1').expires_at = new Date(Date.now() - 1000).toISOString();
      const { status, json } = await post(baseUrl, '/refresh', { refreshToken: first.refreshToken });
      assert.equal(status, 401);
      assert.equal(json.error, 'REFRESH_TOKEN_INVALID');
      assert.equal(sessions.size, 0);
    });
  });

  it('hai request cùng token: bên xóa trượt (0 dòng) bị 401, không phát token mới', async () => {
    await withServer(app, async ({ baseUrl }) => {
      const first = await login(baseUrl);
      sessionRef.current.deleteById = async () => 0;
      const { status, json } = await post(baseUrl, '/refresh', { refreshToken: first.refreshToken });
      assert.equal(status, 401);
      assert.equal(json.error, 'REFRESH_TOKEN_INVALID');
      assert.equal(sessions.size, 1);
    });
  });

  it('user không còn → 401 REFRESH_TOKEN_INVALID (không 404)', async () => {
    await withServer(app, async ({ baseUrl }) => {
      const first = await login(baseUrl);
      users.clear();
      const { status, json } = await post(baseUrl, '/refresh', { refreshToken: first.refreshToken });
      assert.equal(status, 401);
      assert.equal(json.error, 'REFRESH_TOKEN_INVALID');
    });
  });

  it('xóa session kèm đúng user_id của session', async () => {
    await withServer(app, async ({ baseUrl }) => {
      const first = await login(baseUrl);
      const seen = [];
      const realDelete = sessionRef.current.deleteById;
      sessionRef.current.deleteById = async (id, userId) => { seen.push([id, userId]); return realDelete(id, userId); };
      await post(baseUrl, '/refresh', { refreshToken: first.refreshToken });
      assert.deepEqual(seen, [['sess-1', 'user-1']]);
    });
  });

  it('refreshToken sai dạng → 400', async () => {
    await withServer(app, async ({ baseUrl }) => {
      const { status, json } = await post(baseUrl, '/refresh', { refreshToken: 'ngan' });
      assert.equal(status, 400);
      assert.equal(json.error, 'VALIDATION_ERROR');
    });
  });
});

describe('POST /api/auth/logout', () => {
  it('xóa đúng session của token đang dùng', async () => {
    await withServer(app, async ({ baseUrl }) => {
      const { accessToken } = await login(baseUrl);
      const { status } = await post(baseUrl, '/logout', undefined, accessToken);
      assert.equal(status, 200);
      assert.deepEqual(calls.deletedSessions, [{ id: 'sess-1', userId: 'user-1' }]);
      assert.equal(sessions.size, 0);
    });
  });

  it('không có token → 401', async () => {
    await withServer(app, async ({ baseUrl }) => {
      const { status } = await post(baseUrl, '/logout');
      assert.equal(status, 401);
    });
  });
});

describe('GET/DELETE /api/auth/me', () => {
  const authed = (baseUrl, method) => requestJson(baseUrl, '/api/auth/me', {
    method, token: tokenService.signAccess({ userId: 'user-1', sessionId: 'sess-9' }),
  });

  it('me trả đúng 4 trường', async () => {
    await withServer(app, async ({ baseUrl }) => {
      const { status, json } = await authed(baseUrl, 'GET');
      assert.equal(status, 200);
      assert.deepEqual(json.data, userRow);
    });
  });

  it('me khi user đã bị xóa → 404 USER_NOT_FOUND', async () => {
    users.clear();
    await withServer(app, async ({ baseUrl }) => {
      const { status, json } = await authed(baseUrl, 'GET');
      assert.equal(status, 404);
      assert.equal(json.error, 'USER_NOT_FOUND');
    });
  });

  it('me không có token → 401', async () => {
    await withServer(app, async ({ baseUrl }) => {
      const { status } = await requestJson(baseUrl, '/api/auth/me');
      assert.equal(status, 401);
    });
  });

  it('DELETE me gọi xóa đúng user', async () => {
    await withServer(app, async ({ baseUrl }) => {
      const { status } = await authed(baseUrl, 'DELETE');
      assert.equal(status, 200);
      assert.deepEqual(calls.deletedUsers, ['user-1']);
    });
  });
});

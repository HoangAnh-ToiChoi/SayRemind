import { describe, it } from 'node:test';
import assert from 'node:assert/strict';
import jwt from 'jsonwebtoken';
import { z } from 'zod';
import app from '~/app.js';
import { auth } from '~/middlewares/auth.js';
import validate from '~/middlewares/validate.js';
import { getJwtSecret } from '~/configs/jwt.config.js';
import { createJsonApp, withServer, requestJson } from './helpers/http.js';

const signToken = options => jwt.sign({ sid: 'session-1' }, getJwtSecret(), { algorithm: 'HS256', subject: 'user-1', ...options });

// Route thử chỉ dựng trong test: kiểm tra validate + auth qua cùng response/errorHandle với app thật
const buildProbeApp = () => createJsonApp(probe => {
  probe.post('/probe/validate', validate(z.object({ title: z.string().min(1) })), (req, res) => res.success(req.body));
  probe.get('/probe/auth', auth, (req, res) => res.success(req.user));
});

describe('response và lỗi chuẩn', () => {
  it('GET /api/health trả 200 đúng dạng', async () => {
    await withServer(app, async ({ baseUrl }) => {
      const { status, json } = await requestJson(baseUrl, '/api/health');
      assert.equal(status, 200);
      assert.equal(json.success, true);
      assert.deepEqual(json.data, { status: 'ok' });
    });
  });

  it('route lạ trả 404 đúng dạng lỗi', async () => {
    await withServer(app, async ({ baseUrl }) => {
      const { status, json } = await requestJson(baseUrl, '/api/khongTonTai');
      assert.equal(status, 404);
      assert.equal(json.success, false);
      assert.equal(json.code, 404);
      assert.equal(json.error, 'ROUTE_NOT_FOUND');
      assert.equal(typeof json.message, 'string');
    });
  });

  it('validate sai đầu vào trả 400 VALIDATION_ERROR có errors', async () => {
    await withServer(buildProbeApp(), async ({ baseUrl }) => {
      const { status, json } = await requestJson(baseUrl, '/probe/validate', { method: 'POST', body: { title: '' } });
      assert.equal(status, 400);
      assert.equal(json.success, false);
      assert.equal(json.error, 'VALIDATION_ERROR');
      assert.equal(json.errors[0].field, 'title');
    });
  });

  it('validate đúng đầu vào cho đi tiếp', async () => {
    await withServer(buildProbeApp(), async ({ baseUrl }) => {
      const { status, json } = await requestJson(baseUrl, '/probe/validate', { method: 'POST', body: { title: 'Uống thuốc' } });
      assert.equal(status, 200);
      assert.deepEqual(json.data, { title: 'Uống thuốc' });
    });
  });

  it('auth không token trả 401', async () => {
    await withServer(buildProbeApp(), async ({ baseUrl }) => {
      const { status, json } = await requestJson(baseUrl, '/probe/auth');
      assert.equal(status, 401);
      assert.equal(json.success, false);
      assert.equal(json.error, 'ACCESS_TOKEN_MISSING');
    });
  });

  it('auth token hết hạn trả 401 ACCESS_TOKEN_EXPIRED', async () => {
    await withServer(buildProbeApp(), async ({ baseUrl }) => {
      const { status, json } = await requestJson(baseUrl, '/probe/auth', { token: signToken({ expiresIn: -10 }) });
      assert.equal(status, 401);
      assert.equal(json.error, 'ACCESS_TOKEN_EXPIRED');
    });
  });

  it('auth token sai trả 401 ACCESS_TOKEN_INVALID', async () => {
    await withServer(buildProbeApp(), async ({ baseUrl }) => {
      const { status, json } = await requestJson(baseUrl, '/probe/auth', { token: 'khong-phai-jwt' });
      assert.equal(status, 401);
      assert.equal(json.error, 'ACCESS_TOKEN_INVALID');
    });
  });

  it('auth token đúng chữ ký nhưng thiếu sub trả 401 ACCESS_TOKEN_INVALID', async () => {
    await withServer(buildProbeApp(), async ({ baseUrl }) => {
      const token = jwt.sign({ sid: 'session-1' }, getJwtSecret(), { algorithm: 'HS256', expiresIn: '5m' });
      const { status, json } = await requestJson(baseUrl, '/probe/auth', { token });
      assert.equal(status, 401);
      assert.equal(json.error, 'ACCESS_TOKEN_INVALID');
    });
  });

  it('auth token ký thuật toán khác HS256 trả 401 ACCESS_TOKEN_INVALID', async () => {
    await withServer(buildProbeApp(), async ({ baseUrl }) => {
      const { status, json } = await requestJson(baseUrl, '/probe/auth', { token: signToken({ algorithm: 'HS512' }) });
      assert.equal(status, 401);
      assert.equal(json.error, 'ACCESS_TOKEN_INVALID');
    });
  });

  it('auth token đúng gắn req.user = { id, sid }', async () => {
    await withServer(buildProbeApp(), async ({ baseUrl }) => {
      const { status, json } = await requestJson(baseUrl, '/probe/auth', { token: signToken({ expiresIn: '5m' }) });
      assert.equal(status, 200);
      assert.deepEqual(json.data, { id: 'user-1', sid: 'session-1' });
    });
  });
});

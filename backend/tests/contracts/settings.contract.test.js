import { describe, it, beforeEach } from 'node:test';
import assert from 'node:assert/strict';
import { mockService, srcUrl } from './helpers/mockService.js';
import { withServer, requestJson } from './helpers/http.js';

const settingsRef = mockService(srcUrl('models/userSettings.model.js'));

const { default: app } = await import('~/app.js');
const { default: tokenService } = await import('~/services/token.service.js');

const USER_A = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
const USER_B = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
const tokenA = tokenService.signAccess({ userId: USER_A, sessionId: 's-a' });

// Giá trị mặc định của DB (migration 001_init); cột time trả dạng HH:MM:SS
const DB_DEFAULTS = { summary_time: '07:00:00', summary_enabled: true, timezone: 'Asia/Ho_Chi_Minh' };

let rows;
let writes;

beforeEach(() => {
  rows = new Map();
  writes = [];
  settingsRef.current = {
    findSettings: async (userId) => (rows.has(userId) ? { ...rows.get(userId) } : null),
    createDefault: async (userId) => {
      writes.push(['createDefault', userId]);
      if (!rows.has(userId)) rows.set(userId, { ...DB_DEFAULTS });
    },
    upsert: async (userId, fields) => {
      writes.push(['upsert', userId, fields]);
      rows.set(userId, { ...DB_DEFAULTS, ...rows.get(userId), ...fields });
      return { ...rows.get(userId) };
    },
  };
});

const call = (baseUrl, { method = 'GET', body, token = tokenA } = {}) =>
  requestJson(baseUrl, '/api/settings', { method, body, token });
const patch = (baseUrl, body) => call(baseUrl, { method: 'PATCH', body });

describe('auth /api/settings', () => {
  for (const method of ['GET', 'PATCH']) {
    it(`${method} không token → 401 ACCESS_TOKEN_MISSING`, async () => {
      await withServer(app, async ({ baseUrl }) => {
        const body = method === 'PATCH' ? { summary_enabled: false } : undefined;
        const { status, json } = await call(baseUrl, { method, body, token: null });
        assert.equal(status, 401);
        assert.equal(json.error, 'ACCESS_TOKEN_MISSING');
        assert.deepEqual(writes, []);
      });
    });
  }
});

describe('GET /api/settings', () => {
  it('chưa có dòng → tạo mặc định cho đúng user, giờ dạng HH:MM', async () => {
    await withServer(app, async ({ baseUrl }) => {
      const { status, json } = await call(baseUrl);
      assert.equal(status, 200);
      assert.deepEqual(json.data, { summary_time: '07:00', summary_enabled: true, timezone: 'Asia/Ho_Chi_Minh' });
      assert.deepEqual(writes, [['createDefault', USER_A]]);
    });
  });

  it('đã có dòng → trả đúng dòng của mình, không ghi gì', async () => {
    rows.set(USER_A, { summary_time: '21:45:00', summary_enabled: false, timezone: 'Europe/Paris' });
    rows.set(USER_B, { ...DB_DEFAULTS });
    await withServer(app, async ({ baseUrl }) => {
      const { json } = await call(baseUrl);
      assert.deepEqual(json.data, { summary_time: '21:45', summary_enabled: false, timezone: 'Europe/Paris' });
      assert.deepEqual(writes, []);
    });
  });
});

describe('PATCH /api/settings', () => {
  it('đổi hợp lệ → upsert đúng user và trả bản mới', async () => {
    await withServer(app, async ({ baseUrl }) => {
      const body = { summary_time: '23:59', summary_enabled: false, timezone: 'America/New_York' };
      const { status, json } = await patch(baseUrl, body);
      assert.equal(status, 200);
      assert.deepEqual(json.data, body);
      assert.deepEqual(writes, [['upsert', USER_A, body]]);
    });
  });

  it('đổi một trường → giữ nguyên trường khác, bỏ trường lạ (user_id)', async () => {
    rows.set(USER_A, { summary_time: '06:30:00', summary_enabled: true, timezone: 'Europe/Paris' });
    await withServer(app, async ({ baseUrl }) => {
      const { json } = await patch(baseUrl, { summary_time: '00:00', user_id: USER_B });
      assert.deepEqual(json.data, { summary_time: '00:00', summary_enabled: true, timezone: 'Europe/Paris' });
      assert.deepEqual(writes, [['upsert', USER_A, { summary_time: '00:00' }]]);
    });
  });

  const invalid = {
    'body rỗng': [{}, null],
    'chỉ có trường lạ': [{ foo: 1 }, null],
    'timezone sai': [{ timezone: 'Mars/Olympus' }, 'timezone'],
    'timezone rỗng': [{ timezone: '' }, 'timezone'],
    'timezone quá 64 ký tự': [{ timezone: 'a'.repeat(65) }, 'timezone'],
    'timezone dạng offset': [{ timezone: '+07:00' }, 'timezone'],
    'giờ thiếu số 0': [{ summary_time: '7:00' }, 'summary_time'],
    'giờ 24:00': [{ summary_time: '24:00' }, 'summary_time'],
    'phút 60': [{ summary_time: '12:60' }, 'summary_time'],
    'giờ kèm giây': [{ summary_time: '07:00:00' }, 'summary_time'],
    'summary_enabled không phải boolean': [{ summary_enabled: 'true' }, 'summary_enabled'],
    'giá trị null': [{ summary_time: null }, 'summary_time'],
  };

  for (const [name, [body, field]] of Object.entries(invalid)) {
    it(`${name} → 400 VALIDATION_ERROR, không ghi DB`, async () => {
      await withServer(app, async ({ baseUrl }) => {
        const { status, json } = await patch(baseUrl, body);
        assert.equal(status, 400);
        assert.equal(json.error, 'VALIDATION_ERROR');
        if (field) assert.equal(json.errors[0].field, field);
        assert.deepEqual(writes, []);
      });
    });
  }
});

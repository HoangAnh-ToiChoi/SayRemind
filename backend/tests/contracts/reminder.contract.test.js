import { describe, it, beforeEach, mock } from 'node:test';
import assert from 'node:assert/strict';
import { mockService, srcUrl } from './helpers/mockService.js';
import { withServer, requestJson } from './helpers/http.js';

// Đồng hồ giả: service lấy "bây giờ" qua utils/clock.js nên test cố định được
const NOW = new Date('2026-06-10T00:00:00.000Z');
mock.module(srcUrl('utils/clock.js'), { namedExports: { now: () => NOW } });
const reminderRef = mockService(srcUrl('models/reminder.model.js'));
const settingsRef = mockService(srcUrl('models/userSettings.model.js'));

const { default: app } = await import('~/app.js');
const { default: tokenService } = await import('~/services/token.service.js');

const USER_A = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
const USER_B = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
const ID_1 = '11111111-1111-4111-8111-111111111111';
const ID_2 = '22222222-2222-4222-8222-222222222222';
const ID_3 = '33333333-3333-4333-8333-333333333333';
const ID_MISSING = '99999999-9999-4999-8999-999999999999';
const FUTURE = '2026-06-20T08:00:00+07:00';
const PAST = '2026-06-01T08:00:00+07:00';

const tokenA = tokenService.signAccess({ userId: USER_A, sessionId: 's-a' });
const tokenB = tokenService.signAccess({ userId: USER_B, sessionId: 's-b' });

const row = (over) => ({
  id: ID_1, user_id: USER_A, title: 'Uống thuốc', note: null, remind_at: '2026-06-20T01:00:00.000Z',
  repeat: 'none', done: false, created_at: '2026-06-01T00:00:00Z', updated_at: '2026-06-01T00:00:00Z', ...over,
});

let rows;
let timezone;
let calls;

// Model giả: luôn lọc theo user_id như model thật
beforeEach(() => {
  rows = new Map();
  timezone = null;
  calls = { tzUsers: [], created: [], updated: [] };
  let seq = 100;
  settingsRef.current = { findTimezone: async (userId) => { calls.tzUsers.push(userId); return timezone; } };
  reminderRef.current = {
    listPending: async (userId) => [...rows.values()].filter(r => r.user_id === userId && !r.done),
    findById: async (id, userId) => {
      const found = rows.get(id);
      return found && found.user_id === userId ? { ...found } : null;
    },
    create: async (userId, fields) => {
      seq += 1;
      calls.created.push(fields);
      const created = row({ id: `00000000-0000-4000-8000-${String(seq).padStart(12, '0')}`, user_id: userId, ...fields });
      rows.set(created.id, created);
      return { ...created };
    },
    update: async (id, userId, fields) => {
      const found = rows.get(id);
      if (!found || found.user_id !== userId) return null;
      calls.updated.push(fields);
      rows.set(id, { ...found, ...fields });
      return { ...rows.get(id) };
    },
    remove: async (id, userId) => {
      const found = rows.get(id);
      if (!found || found.user_id !== userId) return false;
      rows.delete(id);
      return true;
    },
  };
});

const call = (baseUrl, path, { method = 'GET', body, token = tokenA } = {}) =>
  requestJson(baseUrl, `/api/reminders${path}`, { method, body, token });
const seed = (...list) => list.forEach(r => rows.set(r.id, r));

describe('auth', () => {
  it('không token → 401 ACCESS_TOKEN_MISSING', async () => {
    await withServer(app, async ({ baseUrl }) => {
      const { status, json } = await call(baseUrl, '', { token: null });
      assert.equal(status, 401);
      assert.equal(json.error, 'ACCESS_TOKEN_MISSING');
    });
  });
});

describe('GET /api/reminders', () => {
  it('trả lịch chưa xong kèm next_at; daily đã qua → lần kế tiếp; none đã qua → null', async () => {
    seed(
      row({ id: ID_1, title: 'none quá khứ', remind_at: '2026-06-01T01:00:00.000Z' }),
      row({ id: ID_2, title: 'daily', repeat: 'daily', remind_at: '2026-06-01T08:00:00.000Z' }),
      row({ id: ID_3, title: 'đã xong', done: true }),
    );
    await withServer(app, async ({ baseUrl }) => {
      const { status, json } = await call(baseUrl, '');
      assert.equal(status, 200);
      assert.equal(json.data.length, 2);
      const daily = json.data.find(r => r.id === ID_2);
      assert.equal(daily.next_at, '2026-06-10T08:00:00.000Z');
      assert.equal(json.data.find(r => r.id === ID_1).next_at, null);
    });
  });

  it('sắp theo next_at tăng dần, null xếp cuối', async () => {
    seed(
      row({ id: ID_1, remind_at: '2026-06-01T01:00:00.000Z' }),
      row({ id: ID_2, remind_at: '2026-06-25T01:00:00.000Z' }),
      row({ id: ID_3, remind_at: '2026-06-12T01:00:00.000Z' }),
    );
    await withServer(app, async ({ baseUrl }) => {
      const { json } = await call(baseUrl, '');
      assert.deepEqual(json.data.map(r => r.id), [ID_3, ID_2, ID_1]);
    });
  });

  it('có from/to: chỉ giữ lịch có ít nhất một lần kêu trong [from, to)', async () => {
    seed(
      row({ id: ID_1, remind_at: '2026-06-12T01:00:00.000Z' }),
      row({ id: ID_2, remind_at: '2026-07-20T01:00:00.000Z' }),
      row({ id: ID_3, repeat: 'weekly', remind_at: '2026-06-01T01:00:00.000Z' }),
    );
    await withServer(app, async ({ baseUrl }) => {
      const narrow = await call(baseUrl, '?from=2026-06-11T00:00:00Z&to=2026-06-13T00:00:00Z');
      assert.equal(narrow.status, 200);
      assert.deepEqual(narrow.json.data.map(r => r.id), [ID_1]);
      const wide = await call(baseUrl, '?from=2026-06-11T00:00:00Z&to=2026-06-20T00:00:00Z');
      assert.deepEqual(wide.json.data.map(r => r.id).sort(), [ID_1, ID_3].sort());
    });
  });

  it('dùng timezone trong user_settings (qua DST), không có thì mặc định Asia/Ho_Chi_Minh', async () => {
    seed(row({ id: ID_1, repeat: 'daily', remind_at: '2026-03-01T13:00:00.000Z' }));
    await withServer(app, async ({ baseUrl }) => {
      const vn = await call(baseUrl, '');
      assert.equal(vn.json.data[0].next_at, '2026-06-10T13:00:00.000Z');
      timezone = 'America/New_York';
      const ny = await call(baseUrl, '');
      assert.equal(ny.json.data[0].next_at, '2026-06-10T12:00:00.000Z');
      assert.deepEqual(calls.tzUsers, [USER_A, USER_A]);
    });
  });

  it('timezone hỏng trong DB → dùng mặc định, không 500', async () => {
    seed(row({ repeat: 'daily', remind_at: '2026-03-01T13:00:00.000Z' }));
    await withServer(app, async ({ baseUrl }) => {
      for (const broken of ['Mars/Olympus', '', 'khong hop le']) {
        timezone = broken;
        const { status, json } = await call(baseUrl, '');
        assert.equal(status, 200, broken);
        assert.equal(json.data[0].next_at, '2026-06-10T13:00:00.000Z');
      }
    });
  });

  it('user A không thấy lịch của user B', async () => {
    seed(row({ id: ID_1, user_id: USER_B }));
    await withServer(app, async ({ baseUrl }) => {
      const { json } = await call(baseUrl, '');
      assert.deepEqual(json.data ?? [], []);
    });
  });

  it('query sai → 400 VALIDATION_ERROR', async () => {
    await withServer(app, async ({ baseUrl }) => {
      const bad = [
        '?from=2026-06-11T00:00:00Z',
        '?to=2026-06-11T00:00:00Z',
        '?from=2026-06-12T00:00:00Z&to=2026-06-11T00:00:00Z',
        '?from=2026-06-11T00:00:00Z&to=2026-06-11T00:00:00Z',
        '?from=2026-01-01T00:00:00Z&to=2027-01-03T00:00:00Z',
        '?from=hom-qua&to=2026-06-11T00:00:00Z',
      ];
      for (const q of bad) {
        const { status, json } = await call(baseUrl, q);
        assert.equal(status, 400, q);
        assert.equal(json.error, 'VALIDATION_ERROR');
      }
    });
  });
});

describe('POST /api/reminders', () => {
  it('đúng → 201, repeat mặc định none, title được trim, kèm next_at', async () => {
    await withServer(app, async ({ baseUrl }) => {
      const body = { title: '  Họp nhóm  ', remind_at: FUTURE };
      const { status, json } = await call(baseUrl, '', { method: 'POST', body });
      assert.equal(status, 201);
      assert.equal(json.data.title, 'Họp nhóm');
      assert.equal(json.data.repeat, 'none');
      assert.equal(json.data.next_at, '2026-06-20T01:00:00.000Z');
      assert.equal(calls.created[0].repeat, 'none');
    });
  });

  it('note null và lịch lặp có remind_at quá khứ vẫn được tạo', async () => {
    await withServer(app, async ({ baseUrl }) => {
      const body = { title: 'Tập gym', note: null, remind_at: PAST, repeat: 'daily' };
      const { status, json } = await call(baseUrl, '', { method: 'POST', body });
      assert.equal(status, 201);
      assert.equal(json.data.next_at, '2026-06-10T01:00:00.000Z');
    });
  });

  it('repeat=none và remind_at ≤ now → 400 REMINDER_IN_PAST, không ghi DB', async () => {
    await withServer(app, async ({ baseUrl }) => {
      for (const remind_at of [PAST, NOW.toISOString()]) {
        const { status, json } = await call(baseUrl, '', { method: 'POST', body: { title: 'x', remind_at } });
        assert.equal(status, 400);
        assert.equal(json.error, 'REMINDER_IN_PAST');
      }
      assert.equal(calls.created.length, 0);
    });
  });

  it('user_id / done / id trong body POST bị bỏ, không tới model', async () => {
    await withServer(app, async ({ baseUrl }) => {
      const body = { title: 'x', remind_at: FUTURE, user_id: USER_B, done: true, id: ID_2 };
      const { status, json } = await call(baseUrl, '', { method: 'POST', body });
      assert.equal(status, 201);
      assert.deepEqual(Object.keys(calls.created[0]).sort(), ['note', 'remind_at', 'repeat', 'title']);
      assert.equal(json.data.user_id, USER_A);
      assert.notEqual(json.data.id, ID_2);
    });
  });

  it('đầu vào sai → 400 VALIDATION_ERROR', async () => {
    await withServer(app, async ({ baseUrl }) => {
      const bad = [
        {},
        { remind_at: FUTURE },
        { title: '   ', remind_at: FUTURE },
        { title: 'a'.repeat(121), remind_at: FUTURE },
        { title: 'x', note: 'n'.repeat(501), remind_at: FUTURE },
        { title: 'x', remind_at: '2026-06-20T08:00:00' },
        { title: 'x', remind_at: 'mai' },
        { title: 'x', remind_at: FUTURE, repeat: 'yearly' },
      ];
      for (const body of bad) {
        const { status, json } = await call(baseUrl, '', { method: 'POST', body });
        assert.equal(status, 400, JSON.stringify(body));
        assert.equal(json.error, 'VALIDATION_ERROR');
      }
    });
  });
});

describe('PATCH /api/reminders/:id', () => {
  it('đúng → 200, chỉ đổi trường được gửi, kèm next_at', async () => {
    seed(row());
    await withServer(app, async ({ baseUrl }) => {
      const { status, json } = await call(baseUrl, `/${ID_1}`, { method: 'PATCH', body: { title: ' Mới ' } });
      assert.equal(status, 200);
      assert.equal(json.data.title, 'Mới');
      assert.equal(json.data.remind_at, '2026-06-20T01:00:00.000Z');
      assert.equal(json.data.next_at, '2026-06-20T01:00:00.000Z');
    });
  });

  it('sửa lịch đã done sang remind_at tương lai → done=false', async () => {
    seed(row({ done: true, remind_at: '2026-06-01T01:00:00.000Z' }));
    await withServer(app, async ({ baseUrl }) => {
      const { status, json } = await call(baseUrl, `/${ID_1}`, { method: 'PATCH', body: { remind_at: FUTURE } });
      assert.equal(status, 200);
      assert.equal(json.data.done, false);
    });
  });

  it('lịch none đã lỡ: sửa riêng title/note → 200; gửi remind_at hoặc repeat mà vẫn quá khứ → 400', async () => {
    seed(row({ remind_at: '2026-06-01T01:00:00.000Z' }));
    await withServer(app, async ({ baseUrl }) => {
      const edit = await call(baseUrl, `/${ID_1}`, { method: 'PATCH', body: { title: 'Mới', note: 'ghi chú' } });
      assert.equal(edit.status, 200);
      assert.equal(edit.json.data.title, 'Mới');
      assert.equal(edit.json.data.next_at, null);
      for (const body of [{ remind_at: PAST }, { repeat: 'none' }]) {
        const { status, json } = await call(baseUrl, `/${ID_1}`, { method: 'PATCH', body });
        assert.equal(status, 400);
        assert.equal(json.error, 'REMINDER_IN_PAST');
      }
    });
  });

  it('sửa lịch đã done nhưng không đổi giờ → vẫn done', async () => {
    seed(row({ done: true, remind_at: '2026-06-01T01:00:00.000Z' }));
    await withServer(app, async ({ baseUrl }) => {
      const { json } = await call(baseUrl, `/${ID_1}`, { method: 'PATCH', body: { title: 'Đổi tên' } });
      assert.equal(json.data.done, true);
    });
  });

  it('lịch none đã done, đổi sang lặp → done=false và hiện lại trong GET', async () => {
    seed(row({ done: true, remind_at: '2026-06-01T01:00:00.000Z' }));
    await withServer(app, async ({ baseUrl }) => {
      const hidden = await call(baseUrl, '');
      assert.deepEqual(hidden.json.data, []);
      const { status, json } = await call(baseUrl, `/${ID_1}`, { method: 'PATCH', body: { repeat: 'daily' } });
      assert.equal(status, 200);
      assert.equal(json.data.done, false);
      const list = await call(baseUrl, '');
      assert.deepEqual(list.json.data.map(r => r.id), [ID_1]);
    });
  });

  it('user_id / done / id trong body PATCH bị bỏ, không tới model', async () => {
    seed(row());
    await withServer(app, async ({ baseUrl }) => {
      const body = { title: 'Mới', user_id: USER_B, done: true, id: ID_2 };
      const { status } = await call(baseUrl, `/${ID_1}`, { method: 'PATCH', body });
      assert.equal(status, 200);
      assert.deepEqual(calls.updated, [{ title: 'Mới' }]);
      const onlyExtra = await call(baseUrl, `/${ID_1}`, { method: 'PATCH', body: { done: true, user_id: USER_B } });
      assert.equal(onlyExtra.status, 400);
      assert.equal(calls.updated.length, 1);
    });
  });

  it('kết quả sau khi gộp là none + quá khứ → 400 REMINDER_IN_PAST, không ghi DB', async () => {
    seed(row({ repeat: 'daily', remind_at: '2026-06-01T01:00:00.000Z' }));
    await withServer(app, async ({ baseUrl }) => {
      const toNone = await call(baseUrl, `/${ID_1}`, { method: 'PATCH', body: { repeat: 'none' } });
      assert.equal(toNone.status, 400);
      assert.equal(toNone.json.error, 'REMINDER_IN_PAST');
      const toPast = await call(baseUrl, `/${ID_1}`, { method: 'PATCH', body: { repeat: 'none', remind_at: PAST } });
      assert.equal(toPast.status, 400);
      assert.equal(calls.updated.length, 0);
    });
  });

  it('body rỗng, trường sai, id sai định dạng → 400 VALIDATION_ERROR', async () => {
    seed(row());
    await withServer(app, async ({ baseUrl }) => {
      const cases = [
        [ID_1, {}],
        [ID_1, { title: '' }],
        [ID_1, { repeat: 'yearly' }],
        [ID_1, { remind_at: 'mai' }],
        ['khong-phai-uuid', { title: 'x' }],
      ];
      for (const [id, body] of cases) {
        const { status, json } = await call(baseUrl, `/${id}`, { method: 'PATCH', body });
        assert.equal(status, 400, `${id} ${JSON.stringify(body)}`);
        assert.equal(json.error, 'VALIDATION_ERROR');
      }
    });
  });

  it('không thấy hoặc của user khác → 404 REMINDER_NOT_FOUND', async () => {
    seed(row({ user_id: USER_B }));
    await withServer(app, async ({ baseUrl }) => {
      for (const id of [ID_1, ID_MISSING]) {
        const { status, json } = await call(baseUrl, `/${id}`, { method: 'PATCH', body: { title: 'x' } });
        assert.equal(status, 404);
        assert.equal(json.error, 'REMINDER_NOT_FOUND');
      }
      assert.equal(rows.get(ID_1).title, 'Uống thuốc');
    });
  });
});

describe('DELETE /api/reminders/:id', () => {
  it('đúng → 200 { id }, lịch biến mất', async () => {
    seed(row());
    await withServer(app, async ({ baseUrl }) => {
      const { status, json } = await call(baseUrl, `/${ID_1}`, { method: 'DELETE' });
      assert.equal(status, 200);
      assert.deepEqual(json.data, { id: ID_1 });
      assert.equal(rows.size, 0);
    });
  });

  it('không thấy hoặc của user khác → 404, lịch của B còn nguyên', async () => {
    seed(row({ user_id: USER_B }));
    await withServer(app, async ({ baseUrl }) => {
      for (const id of [ID_1, ID_MISSING]) {
        const { status, json } = await call(baseUrl, `/${id}`, { method: 'DELETE' });
        assert.equal(status, 404);
        assert.equal(json.error, 'REMINDER_NOT_FOUND');
      }
      assert.equal(rows.size, 1);
      const owner = await call(baseUrl, `/${ID_1}`, { method: 'DELETE', token: tokenB });
      assert.equal(owner.status, 200);
    });
  });

  it('id sai định dạng → 400', async () => {
    await withServer(app, async ({ baseUrl }) => {
      const { status, json } = await call(baseUrl, '/abc', { method: 'DELETE' });
      assert.equal(status, 400);
      assert.equal(json.error, 'VALIDATION_ERROR');
    });
  });
});

describe('PATCH /api/reminders/:id/done', () => {
  it('lịch không lặp → 200, done=true', async () => {
    seed(row());
    await withServer(app, async ({ baseUrl }) => {
      const { status, json } = await call(baseUrl, `/${ID_1}/done`, { method: 'PATCH' });
      assert.equal(status, 200);
      assert.equal(json.data.done, true);
      assert.equal(rows.get(ID_1).done, true);
    });
  });

  it('lịch lặp → 400 REMINDER_REPEATING_CANNOT_DONE, không ghi DB', async () => {
    seed(row({ repeat: 'weekly' }));
    await withServer(app, async ({ baseUrl }) => {
      const { status, json } = await call(baseUrl, `/${ID_1}/done`, { method: 'PATCH' });
      assert.equal(status, 400);
      assert.equal(json.error, 'REMINDER_REPEATING_CANNOT_DONE');
      assert.equal(rows.get(ID_1).done, false);
    });
  });

  it('không thấy hoặc của user khác → 404', async () => {
    seed(row({ user_id: USER_B }));
    await withServer(app, async ({ baseUrl }) => {
      for (const id of [ID_1, ID_MISSING]) {
        const { status, json } = await call(baseUrl, `/${id}/done`, { method: 'PATCH' });
        assert.equal(status, 404);
        assert.equal(json.error, 'REMINDER_NOT_FOUND');
      }
      assert.equal(rows.get(ID_1).done, false);
    });
  });

  it('id sai định dạng → 400', async () => {
    await withServer(app, async ({ baseUrl }) => {
      const { status } = await call(baseUrl, '/abc/done', { method: 'PATCH' });
      assert.equal(status, 400);
    });
  });
});

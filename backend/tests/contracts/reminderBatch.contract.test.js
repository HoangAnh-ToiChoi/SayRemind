import { describe, it, beforeEach, mock } from 'node:test';
import assert from 'node:assert/strict';
import { mockService, srcUrl } from './helpers/mockService.js';
import { withServer, requestJson } from './helpers/http.js';

const NOW = new Date('2026-06-10T00:00:00.000Z');
mock.module(srcUrl('utils/clock.js'), { namedExports: { now: () => NOW } });
const reminderRef = mockService(srcUrl('models/reminder.model.js'));
const settingsRef = mockService(srcUrl('models/userSettings.model.js'));

const { default: app } = await import('~/app.js');
const { default: tokenService } = await import('~/services/token.service.js');

const USER_A = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
const USER_B = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
const tokenA = tokenService.signAccess({ userId: USER_A, sessionId: 's-a' });
const FUTURE = '2026-06-20T08:00:00+07:00';
const PAST = '2026-06-01T08:00:00+07:00';

let calls;

beforeEach(() => {
  calls = [];
  settingsRef.current = { findTimezone: async () => null };
  reminderRef.current = {
    createMany: async (userId, rows) => {
      calls.push({ userId, rows });
      return rows.map((fields, index) => ({ id: `id-${index}`, user_id: userId, done: false, ...fields }));
    },
  };
});

const send = (body, token = tokenA) => withServer(app, ({ baseUrl }) =>
  requestJson(baseUrl, '/api/reminders/batch', { method: 'POST', body, token }));
const item = (over = {}) => ({ title: 'Đi học', remind_at: FUTURE, repeat: 'weekly', ...over });

describe('POST /api/reminders/batch', () => {
  it('201: lưu một lần gọi, giờ đổi sang UTC, trả đủ lịch kèm next_at', async () => {
    const { status, json } = await send({ items: [item(), item({ title: 'Học thêm', note: 'phòng 2' })] });

    assert.equal(status, 201);
    assert.equal(calls.length, 1);
    assert.equal(calls[0].userId, USER_A);
    assert.deepEqual(calls[0].rows, [
      { title: 'Đi học', note: null, remind_at: '2026-06-20T01:00:00.000Z', repeat: 'weekly' },
      { title: 'Học thêm', note: 'phòng 2', remind_at: '2026-06-20T01:00:00.000Z', repeat: 'weekly' },
    ]);
    assert.equal(json.data.length, 2);
    assert.equal(json.data[0].next_at, '2026-06-20T01:00:00.000Z');
  });

  it('user_id gửi trong body bị bỏ, luôn lấy từ token', async () => {
    await send({ items: [item({ user_id: USER_B, id: 'x', done: true })], user_id: USER_B });

    assert.equal(calls[0].userId, USER_A);
    assert.deepEqual(Object.keys(calls[0].rows[0]).sort(), ['note', 'remind_at', 'repeat', 'title']);
  });

  it('một lịch một lần đã qua giờ thì không lưu lịch nào', async () => {
    const { status, json } = await send({ items: [item(), item({ repeat: 'none', remind_at: PAST })] });

    assert.equal(status, 400);
    assert.equal(json.error, 'REMINDER_IN_PAST');
    assert.equal(calls.length, 0);
  });

  const bad = {
    'không có items': {},
    'items rỗng': { items: [] },
    'quá 14 lịch': { items: Array.from({ length: 15 }, () => item()) },
    'một phần tử thiếu title': { items: [item(), item({ title: ' ' })] },
    'repeat lạ': { items: [item({ repeat: 'yearly' })] },
    'giờ thiếu múi giờ': { items: [item({ remind_at: '2026-06-20T08:00:00' })] },
  };
  for (const [name, body] of Object.entries(bad)) {
    it(`${name} → 400, không đụng database`, async () => {
      const { status, json } = await send(body);

      assert.equal(status, 400);
      assert.equal(json.error, 'VALIDATION_ERROR');
      assert.equal(calls.length, 0);
    });
  }

  it('không token → 401', async () => {
    const { status } = await send({ items: [item()] }, null);

    assert.equal(status, 401);
    assert.equal(calls.length, 0);
  });
});

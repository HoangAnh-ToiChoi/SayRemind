import { describe, it, beforeEach } from 'node:test';
import assert from 'node:assert/strict';
import { mockSupabase } from './helpers/mockService.js';

const supabaseRef = mockSupabase();
const { default: userSettingsModel } = await import('~/models/userSettings.model.js');

const USER = 'user-1';
let calls;

// Supabase giả: ghi lại mọi bước của chuỗi truy vấn, await chuỗi thì trả `result`
const fakeSupabase = (result) => {
  const query = new Proxy({}, {
    get: (_, name) => {
      if (name === 'then') return resolve => resolve(result);
      return (...args) => { calls.push([name, ...args]); return query; };
    },
  });
  return query;
};

beforeEach(() => {
  calls = [];
  supabaseRef.current = fakeSupabase({ data: null, error: null });
});

const stepsOf = name => calls.filter(c => c[0] === name).map(c => c.slice(1));
const assertExplicitColumns = () => {
  assert.equal(stepsOf('select').length, 1);
  assert.ok(stepsOf('select').every(([columns]) => columns && !columns.includes('*')));
};

describe('userSettings.model luôn gắn với user', () => {
  const reads = {
    findTimezone: () => userSettingsModel.findTimezone(USER),
    findSettings: () => userSettingsModel.findSettings(USER),
  };
  const writes = {
    createDefault: () => userSettingsModel.createDefault(USER),
    upsert: () => userSettingsModel.upsert(USER, { summary_enabled: false }),
  };

  for (const [name, run] of Object.entries(reads)) {
    it(`${name} gọi eq('user_id', userId) và không SELECT *`, async () => {
      await run();
      assert.deepEqual(stepsOf('eq'), [['user_id', USER]]);
      assertExplicitColumns();
    });
  }

  it('createDefault chỉ gửi user_id và không ghi đè dòng đã có', async () => {
    await userSettingsModel.createDefault(USER);
    assert.deepEqual(stepsOf('upsert'), [[{ user_id: USER }, { onConflict: 'user_id', ignoreDuplicates: true }]]);
  });

  it('upsert ghi user_id của người gọi, không để fields ghi đè, trả cột cụ thể', async () => {
    await userSettingsModel.upsert(USER, { summary_enabled: false, user_id: 'user-khac' });
    assert.deepEqual(stepsOf('upsert'), [[{ summary_enabled: false, user_id: USER }, { onConflict: 'user_id' }]]);
    assertExplicitColumns();
  });

  it('lỗi từ Supabase được ném ra ở mọi hàm', async () => {
    const failure = new Error('db');
    supabaseRef.current = fakeSupabase({ data: null, error: failure });
    for (const run of Object.values({ ...reads, ...writes })) await assert.rejects(run(), failure);
  });

  it('bộ ca phủ đủ mọi hàm của model', () => {
    const methods = Object.getOwnPropertyNames(Object.getPrototypeOf(userSettingsModel)).filter(m => m !== 'constructor');
    assert.deepEqual(methods.sort(), Object.keys({ ...reads, ...writes }).sort());
  });
});

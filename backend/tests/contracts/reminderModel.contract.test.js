import { describe, it, beforeEach } from 'node:test';
import assert from 'node:assert/strict';
import { mockSupabase } from './helpers/mockService.js';

const supabaseRef = mockSupabase();
const { default: reminderModel } = await import('~/models/reminder.model.js');
const { MAX_PENDING_REMINDERS } = await import('~/constants/reminder.js');

const USER = 'user-1';
let calls;

// Supabase giả: ghi lại mọi bước của chuỗi truy vấn, await chuỗi thì trả kết quả rỗng
const fakeSupabase = () => {
  const query = new Proxy({}, {
    get: (_, name) => {
      if (name === 'then') return resolve => resolve({ data: [], error: null });
      return (...args) => { calls.push([name, ...args]); return query; };
    },
  });
  return query;
};

beforeEach(() => {
  calls = [];
  supabaseRef.current = fakeSupabase();
});

const stepsOf = name => calls.filter(c => c[0] === name).map(c => c.slice(1));
const assertFilteredByUser = () => {
  assert.ok(stepsOf('eq').some(([column, value]) => column === 'user_id' && value === USER), 'thiếu lọc user_id');
};

describe('reminder.model luôn lọc theo user', () => {
  const cases = {
    listPending: () => reminderModel.listPending(USER),
    findById: () => reminderModel.findById('r-1', USER),
    update: () => reminderModel.update('r-1', USER, { title: 'x' }),
    remove: () => reminderModel.remove('r-1', USER),
  };

  for (const [name, run] of Object.entries(cases)) {
    it(`${name} gọi eq('user_id', userId) và không SELECT *`, async () => {
      await run();
      assertFilteredByUser();
      assert.ok(stepsOf('select').every(([columns]) => columns && !columns.includes('*')));
    });
  }

  it('create ghi user_id của người gọi, không để fields ghi đè', async () => {
    await reminderModel.create(USER, { title: 'x', user_id: 'user-khac' });
    assert.equal(stepsOf('insert')[0][0].user_id, USER);
  });

  it('createMany ghi một lệnh, dòng nào cũng mang user_id của người gọi', async () => {
    await reminderModel.createMany(USER, [{ title: 'x', user_id: 'user-khac' }, { title: 'y' }]);
    const inserts = stepsOf('insert');
    assert.equal(inserts.length, 1);
    assert.deepEqual(inserts[0][0].map(row => row.user_id), [USER, USER]);
    assert.ok(stepsOf('select').every(([columns]) => columns && !columns.includes('*')));
  });

  it('listPending có order theo remind_at và limit rõ ràng', async () => {
    await reminderModel.listPending(USER);
    assert.deepEqual(stepsOf('order'), [['remind_at']]);
    assert.deepEqual(stepsOf('limit'), [[MAX_PENDING_REMINDERS]]);
    assert.equal(MAX_PENDING_REMINDERS, 1000);
  });

  it('bộ ca phủ đủ mọi hàm của model', () => {
    const methods = Object.getOwnPropertyNames(Object.getPrototypeOf(reminderModel)).filter(m => m !== 'constructor');
    assert.deepEqual(methods.sort(), [...Object.keys(cases), 'create', 'createMany'].sort());
  });
});

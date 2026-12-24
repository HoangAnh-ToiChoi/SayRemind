import { describe, it } from 'node:test';
import assert from 'node:assert/strict';
import { toolArgsSchemas } from '~/validations/ai.validation.js';

const { default: aiWeeklyService } = await import('~/services/aiWeekly.service.js');

// Thứ Bảy 28/11/2026 09:00 giờ Việt Nam
const AT = new Date('2026-11-28T02:00:00.000Z');
const TZ = 'Asia/Ho_Chi_Minh';

const slot = (weekday, time) => ({ weekday, time });
const propose = (slots, extra = {}, context = {}) =>
  aiWeeklyService.toProposal({ title: 'Đi học', slots, ...extra }, { timezone: TZ, at: AT, ...context });
const times = (proposal) => proposal.payload.items.map((item) => item.remind_at);

describe('services/aiWeekly.service.js', () => {
  it('mỗi thứ một giờ: mỗi cặp là một lịch hằng tuần, server tự tính ngày', () => {
    const proposal = propose([slot(6, '11:00'), slot(3, '07:00')]);

    assert.deepEqual(proposal, {
      action: 'create_many',
      payload: {
        items: [
          { title: 'Đi học', remind_at: '2026-12-02T07:00:00+07:00', repeat: 'weekly' },
          // Hôm nay thứ Bảy, 11:00 còn ở phía trước
          { title: 'Đi học', remind_at: '2026-11-28T11:00:00+07:00', repeat: 'weekly' },
        ],
      },
    });
  });

  it('nhiều thứ cùng giờ; hôm nay đúng thứ mà giờ đã qua thì sang tuần sau', () => {
    const proposal = propose([slot(2, '05:30'), slot(4, '05:30'), slot(6, '05:30')]);

    assert.deepEqual(times(proposal), [
      '2026-12-01T05:30:00+07:00', '2026-12-03T05:30:00+07:00', '2026-12-05T05:30:00+07:00',
    ]);
  });

  it('đúng phút hiện tại coi như đã qua', () => {
    const proposal = propose([slot(6, '09:00')]);

    assert.equal(proposal.payload.remind_at, '2026-12-05T09:00:00+07:00');
  });

  it('chỉ một cặp (kể cả bị lặp lại) → create thường, giữ ghi chú', () => {
    const proposal = propose([slot(1, '08:00'), slot(1, '08:00')], { note: 'mang laptop' });

    assert.deepEqual(proposal, {
      action: 'create',
      payload: { title: 'Đi học', note: 'mang laptop', remind_at: '2026-11-30T08:00:00+07:00', repeat: 'weekly' },
    });
  });

  it('hai giờ trong cùng một thứ là hai lịch, xếp theo giờ', () => {
    const proposal = propose([slot(1, '13:00'), slot(1, '07:00')]);

    assert.deepEqual(times(proposal), ['2026-11-30T07:00:00+07:00', '2026-11-30T13:00:00+07:00']);
  });

  it('đủ 7 thứ cùng một giờ → một lịch hằng ngày', () => {
    const proposal = propose([1, 2, 3, 4, 5, 6, 7].map((day) => slot(day, '06:00')));

    assert.deepEqual(proposal, {
      action: 'create',
      payload: { title: 'Đi học', remind_at: '2026-11-29T06:00:00+07:00', repeat: 'daily' },
    });
  });

  it('đủ 7 thứ nhưng có giờ khác → vẫn là từng lịch tuần', () => {
    const slots = [1, 2, 3, 4, 5, 6].map((day) => slot(day, '06:00'));

    assert.equal(propose([...slots, slot(7, '09:00')]).payload.items.length, 7);
  });

  it('ngày tính theo múi giờ người dùng, không theo giờ UTC', () => {
    // 02:00 UTC thứ Bảy vẫn là thứ Sáu 21:00 ở New York
    const proposal = propose([slot(5, '22:00')], {}, { timezone: 'America/New_York' });

    assert.equal(proposal.payload.remind_at, '2026-11-27T22:00:00-05:00');
  });
});

describe('validations/ai: create_reminder nhận slots', () => {
  const parse = (args) => toolArgsSchemas.create_reminder.safeParse({ title: 'a', ...args }).success;

  it('có slots thì không cần remind_at và repeat', () => {
    assert.ok(parse({ slots: [slot('thu_tu', '07:00')] }));
  });

  it('tên thứ đổi thành số từ thứ Hai = 1 tới Chủ nhật = 7', () => {
    const names = ['thu_hai', 'thu_ba', 'thu_tu', 'thu_nam', 'thu_sau', 'thu_bay', 'chu_nhat'];
    const slots = names.map((name) => slot(name, '07:00'));
    const { data } = toolArgsSchemas.create_reminder.safeParse({ title: 'a', slots });
    assert.deepEqual(data.slots.map(({ weekday }) => weekday), [1, 2, 3, 4, 5, 6, 7]);
  });

  it('không có slots (hoặc rỗng) thì vẫn bắt buộc remind_at và repeat', () => {
    assert.ok(!parse({}));
    assert.ok(!parse({ slots: [] }));
    assert.ok(parse({ slots: [], remind_at: '2026-11-29T08:00:00+07:00', repeat: 'none' }));
  });

  const bad = {
    'thứ là số': [slot(3, '07:00')],
    'tên thứ lạ': [slot('thu_tam', '07:00')],
    'giờ 24:00': [slot('thu_hai', '24:00')],
    'giờ thiếu số 0': [slot('thu_hai', '7:00')],
    'phút 60': [slot('thu_hai', '07:60')],
    'quá 14 cặp': Array.from({ length: 15 }, () => slot('thu_hai', '07:00')),
  };
  for (const [name, slots] of Object.entries(bad)) {
    it(`${name} bị từ chối`, () => {
      assert.ok(!parse({ slots, remind_at: '2026-11-29T08:00:00+07:00', repeat: 'none' }));
    });
  }
});

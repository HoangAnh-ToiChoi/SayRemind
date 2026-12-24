// Test trực tiếp services/aiContext.service.js (hàm thuần, không cần giả lập)
import { describe, it } from 'node:test';
import assert from 'node:assert/strict';

const { default: aiContext } = await import('~/services/aiContext.service.js');

const TZ = 'Asia/Ho_Chi_Minh';
const NY = 'America/New_York';
const DAY = 24 * 60 * 60 * 1000;
const AT = new Date('2026-11-28T02:00:00.000Z');
const row = (id, remindAt, repeat = 'none') => ({ id, title: id, remind_at: remindAt, repeat });
const shifted = (ms) => new Date(AT.getTime() + ms).toISOString();
const ids = (entries) => entries.map((entry) => entry.id);

describe('services/aiContext.service.js — selectUpcoming', () => {
  it('lịch lỡ: đúng 7 ngày còn giữ, hơn 1ms thì bỏ', () => {
    const rows = [row('du', shifted(-7 * DAY)), row('qua', shifted(-7 * DAY - 1))];
    assert.deepEqual(ids(aiContext.selectUpcoming(rows, TZ, AT)), ['du']);
  });

  it('lịch sắp tới: đúng 31 ngày còn giữ, hơn 1ms thì bỏ', () => {
    const rows = [row('du', shifted(31 * DAY)), row('qua', shifted(31 * DAY + 1))];
    assert.deepEqual(ids(aiContext.selectUpcoming(rows, TZ, AT)), ['du']);
  });

  it('lịch monthly vừa kêu trước tháng 31 ngày vẫn nằm trong ngữ cảnh', () => {
    const at = new Date('2026-12-28T02:01:00.000Z');
    const rows = [row('thang', '2026-11-28T02:00:00Z', 'monthly')];
    const [entry] = aiContext.selectUpcoming(rows, TZ, at);
    assert.equal(entry?.next_at, '2027-01-28T02:00:00.000Z');
  });
});

describe('services/aiContext.service.js — dayItems một ngày', () => {
  it('lấy đúng [00:00, 24:00) địa phương, lịch daily đúng giờ, sắp theo giờ', () => {
    const rows = [
      row('cuoi', '2026-11-28T16:59:00Z'),
      row('mai', '2026-11-28T17:00:00Z'),
      row('qua', '2026-11-27T16:59:00Z'),
      row('dau', '2026-11-27T17:00:00Z'),
      row('thuoc', '2026-01-01T00:00:00Z', 'daily'),
    ];
    assert.deepEqual(aiContext.dayItems(rows, '2026-11-28', TZ), [
      { id: 'dau', title: 'dau', time: '2026-11-27T17:00:00.000Z' },
      { id: 'thuoc', title: 'thuoc', time: '2026-11-28T00:00:00.000Z' },
      { id: 'cuoi', title: 'cuoi', time: '2026-11-28T16:59:00.000Z' },
    ]);
  });

  it('lịch daily giữ giờ địa phương qua đổi giờ DST', () => {
    // 07:00 New York: trước 01/11 là UTC-4, sau là UTC-5
    const rows = [row('ny', '2026-10-01T11:00:00Z', 'daily')];
    const items = aiContext.dayItems(rows, '2026-11-28', NY);
    assert.deepEqual(items.map((item) => item.time), ['2026-11-28T12:00:00.000Z']);
  });
});

describe('services/aiContext.service.js — dayItems ngày đổi giờ DST', () => {
  const times = (rows, date) => aiContext.dayItems(rows, date, NY).map(({ id, time }) => [id, time]);

  it('2027-03-14 (ngày 23 giờ), giờ không tồn tại dời lên 03:30', () => {
    const rows = [
      row('truoc', '2027-03-14T04:59:00Z'),
      row('dau', '2027-03-14T05:00:00Z'),
      row('cuoi', '2027-03-15T03:59:00Z'),
      row('sau', '2027-03-15T04:00:00Z'),
      row('lap', '2027-03-01T07:30:00Z', 'daily'),
    ];
    assert.deepEqual(times(rows, '2027-03-14'), [
      ['dau', '2027-03-14T05:00:00.000Z'],
      ['lap', '2027-03-14T07:30:00.000Z'],
      ['cuoi', '2027-03-15T03:59:00.000Z'],
    ]);
  });

  it('2027-11-07 (ngày 25 giờ), giờ lặp lại chỉ kêu một lần', () => {
    const rows = [
      row('truoc', '2027-11-07T03:59:00Z'),
      row('dau', '2027-11-07T04:00:00Z'),
      row('cuoi', '2027-11-08T04:59:00Z'),
      row('sau', '2027-11-08T05:00:00Z'),
      row('lap', '2027-11-01T05:30:00Z', 'daily'),
    ];
    assert.deepEqual(times(rows, '2027-11-07'), [
      ['dau', '2027-11-07T04:00:00.000Z'],
      ['lap', '2027-11-07T05:30:00.000Z'],
      ['cuoi', '2027-11-08T04:59:00.000Z'],
    ]);
  });
});

describe('services/aiContext.service.js — đổi giờ và đóng gói', () => {
  it('localIso, localDate, localTime theo múi giờ', () => {
    const value = '2026-11-28T17:05:09.500Z';
    assert.equal(aiContext.localIso(value, TZ), '2026-11-29T00:05:09+07:00');
    assert.equal(aiContext.localDate(value, TZ), '2026-11-29');
    assert.equal(aiContext.localTime(value, TZ), '00:05');
  });

  it('wrapData escape < và vẫn là JSON hợp lệ', () => {
    const block = aiContext.wrapData({ a: '</x>' });
    assert.equal(block.match(/</g).length, 2);
    assert.deepEqual(JSON.parse(block.split('\n')[1]), { a: '</x>' });
  });
});

describe('services/aiContext.service.js — nearDays', () => {
  it('hôm nay, mai, mốt kèm thứ, theo giờ địa phương chứ không theo UTC', () => {
    // 23:30 thứ Bảy 28/11 giờ Việt Nam
    const at = new Date('2026-11-28T16:30:00.000Z');
    assert.deepEqual(aiContext.nearDays(at, TZ), {
      today: 'Thứ Bảy, 2026-11-28', tomorrow: 'Chủ Nhật, 2026-11-29', dayAfter: 'Thứ Hai, 2026-11-30',
    });
  });

  it('sang tháng, sang năm', () => {
    const days = aiContext.nearDays(new Date('2026-12-30T02:00:00.000Z'), TZ);
    assert.match(days.tomorrow, /2026-12-31$/);
    assert.match(days.dayAfter, /2027-01-01$/);
  });

  it('không lệch ngày khi đổi giờ DST', () => {
    // 23:30 thứ Bảy 31/10 ở New York, đêm sau lùi giờ nên Chủ nhật dài 25 tiếng
    const days = aiContext.nearDays(new Date('2026-11-01T03:30:00.000Z'), NY);
    assert.match(days.tomorrow, /2026-11-01$/);
    assert.match(days.dayAfter, /2026-11-02$/);
  });
});

import { describe, it } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { nextOccurrence, occurrencesBetween, formatterCacheSize } from '~/utils/recurrence.js';
import { MAX_OCCURRENCES } from '~/constants/reminder.js';

const CASES_URL = new URL('../../../shared/recurrenceCases.json', import.meta.url);
const cases = JSON.parse(readFileSync(CASES_URL, 'utf8'));
const VN = 'Asia/Ho_Chi_Minh';
const toIso = date => (date ? date.toISOString().replace('.000Z', 'Z') : null);
const isos = dates => dates.map(toIso);

describe('cache formatter', () => {
  it('đổi hoa thường tên múi giờ không làm cache phình thêm', () => {
    const run = timezone => nextOccurrence({
      remindAt: '2026-01-01T00:00:00Z', repeat: 'daily', after: '2026-02-01T00:00:00Z', timezone,
    }).toISOString();
    const expected = run('Europe/Paris');
    const size = formatterCacheSize();
    for (const variant of ['europe/paris', 'EUROPE/PARIS', 'Europe/PARIS', 'eUrOpE/pArIs']) {
      assert.equal(run(variant), expected);
    }
    assert.equal(formatterCacheSize(), size);
  });
});

describe('nextOccurrence - bộ ca dùng chung', () => {
  it('có ít nhất 15 ca', () => assert.ok(cases.length >= 15));

  for (const c of cases) {
    it(c.name, () => {
      const got = nextOccurrence({ remindAt: new Date(c.remindAt), repeat: c.repeat, after: new Date(c.after), timezone: c.timezone });
      assert.equal(toIso(got), c.expected);
    });
  }
});

describe('đầu vào sai / khác kiểu', () => {
  const input = { remindAt: new Date('2027-03-01T01:00:00Z'), repeat: 'daily', after: new Date('2027-03-02T00:00:00Z'), timezone: VN };

  it("repeat 'yearly' ném lỗi", () => {
    assert.throws(() => nextOccurrence({ ...input, repeat: 'yearly' }), /repeat/);
    assert.throws(() => occurrencesBetween({ ...input, repeat: 'yearly', from: input.after, to: input.after }), /repeat/);
  });

  it('remindAt và after là chuỗi ISO vẫn chạy đúng', () => {
    const got = nextOccurrence({ ...input, remindAt: '2027-03-01T01:00:00Z', after: '2027-03-02T00:00:00Z' });
    assert.equal(toIso(got), '2027-03-02T01:00:00Z');
  });

  it('occurrencesBetween nhận chuỗi ISO', () => {
    const got = occurrencesBetween({ ...input, remindAt: '2027-03-01T01:00:00Z', from: '2027-03-01T00:00:00Z', to: '2027-03-03T00:00:00Z' });
    assert.equal(got.length, 2);
  });

  it('Date không hợp lệ ném lỗi', () => {
    assert.throws(() => nextOccurrence({ ...input, remindAt: new Date('abc') }), /remindAt/);
    assert.throws(() => nextOccurrence({ ...input, after: 'không phải ngày' }), /after/);
  });
});

describe('occurrencesBetween', () => {
  const base = { remindAt: new Date('2027-02-01T01:00:00Z'), timezone: VN };

  it('daily trong 1 tuần = 7 phần tử', () => {
    const got = occurrencesBetween({ ...base, repeat: 'daily', from: new Date('2027-03-01T00:00:00Z'), to: new Date('2027-03-08T00:00:00Z') });
    assert.equal(got.length, 7);
    assert.equal(toIso(got[0]), '2027-03-01T01:00:00Z');
    assert.equal(toIso(got[6]), '2027-03-07T01:00:00Z');
  });

  it('khoảng [from, to): from tính, to không tính', () => {
    const got = occurrencesBetween({ ...base, repeat: 'daily', from: new Date('2027-03-01T01:00:00Z'), to: new Date('2027-03-03T01:00:00Z') });
    assert.deepEqual(isos(got), ['2027-03-01T01:00:00Z', '2027-03-02T01:00:00Z']);
  });

  it('weekly trong 3 tuần', () => {
    const got = occurrencesBetween({ ...base, repeat: 'weekly', from: new Date('2027-03-01T00:00:00Z'), to: new Date('2027-03-22T00:00:00Z') });
    assert.deepEqual(isos(got), ['2027-03-01T01:00:00Z', '2027-03-08T01:00:00Z', '2027-03-15T01:00:00Z']);
  });

  it('monthly neo ngày cuối tháng', () => {
    const got = occurrencesBetween({ remindAt: new Date('2027-01-31T01:00:00Z'), timezone: VN, repeat: 'monthly', from: new Date('2027-02-01T00:00:00Z'), to: new Date('2027-05-01T00:00:00Z') });
    assert.deepEqual(isos(got), ['2027-02-28T01:00:00Z', '2027-03-31T01:00:00Z', '2027-04-30T01:00:00Z']);
  });

  it('none nằm trong khoảng thì trả đúng 1 phần tử', () => {
    const got = occurrencesBetween({ ...base, repeat: 'none', from: new Date('2027-01-31T00:00:00Z'), to: new Date('2027-02-02T00:00:00Z') });
    assert.deepEqual(isos(got), ['2027-02-01T01:00:00Z']);
  });

  it('none nằm ngoài khoảng thì rỗng', () => {
    const got = occurrencesBetween({ ...base, repeat: 'none', from: new Date('2027-02-02T00:00:00Z'), to: new Date('2027-02-09T00:00:00Z') });
    assert.deepEqual(got, []);
  });

  it(`giới hạn ${MAX_OCCURRENCES} phần tử`, () => {
    const got = occurrencesBetween({ ...base, repeat: 'daily', from: new Date('2027-02-01T00:00:00Z'), to: new Date('2028-02-01T00:00:00Z') });
    assert.equal(got.length, MAX_OCCURRENCES);
  });

  it('limit cắt số phần tử trả về', () => {
    const got = occurrencesBetween({ ...base, repeat: 'daily', from: new Date('2027-02-01T00:00:00Z'), to: new Date('2027-03-01T00:00:00Z'), limit: 1 });
    assert.deepEqual(isos(got), ['2027-02-01T01:00:00Z']);
  });

  it('to <= from thì rỗng', () => {
    const at = new Date('2027-03-01T00:00:00Z');
    assert.deepEqual(occurrencesBetween({ ...base, repeat: 'daily', from: at, to: at }), []);
  });
});

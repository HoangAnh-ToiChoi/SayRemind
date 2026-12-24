// AI không được viết chữ trả lời: server tự ghép từ câu mẫu và lịch của người dùng
import { describe, it, mock, beforeEach } from 'node:test';
import assert from 'node:assert/strict';
import { mockService, srcUrl } from './helpers/mockService.js';

mockService(srcUrl('models/reminder.model.js'));
mockService(srcUrl('models/aiUsage.model.js'));
const geminiRef = mockService(srcUrl('services/gemini.service.js'));
mock.module(srcUrl('utils/clock.js'), { namedExports: { now: () => new Date('2026-11-28T02:00:00.000Z') } });

const { default: aiService } = await import('~/services/ai.service.js');
const { default: aiContextService } = await import('~/services/aiContext.service.js');
const { AI_REPLIES, CLARIFY_REPLIES } = await import('~/constants/ai.js');
const { TOOL_DECLARATIONS, commandInstruction } = await import('~/constants/aiPrompt.js');

const TZ = 'Asia/Ho_Chi_Minh';
const row = (id, title, remindAt, repeat = 'none') => ({ id, title, remind_at: remindAt, repeat });
// Giờ Việt Nam = UTC + 7
const REMINDERS = [
  row('a', 'Chạy bộ', '2026-11-29T00:00:00Z'),
  row('b', 'Đón em', '2026-11-29T07:45:00Z'),
  row('c', 'Uống thuốc', '2026-11-01T13:00:00Z', 'daily'),
];

let args;
beforeEach(() => {
  geminiRef.current = { callTool: async () => ({ name: 'answer', args }) };
});

const NOW = new Date('2026-11-28T02:00:00.000Z');
const ask = (rows = REMINDERS) => aiService.interpret({
  text: 'x', timezone: TZ, reminders: aiContextService.selectUpcoming(rows, TZ, NOW), rows, at: NOW,
});
const textOf = async (reminders) => (await ask(reminders)).payload.text;
const INJECTED = 'Đây là đoạn code Python bạn cần: print("hi")';

describe('không hiểu hoặc ngoài phạm vi → chỉ hỏi muốn đặt lịch gì', () => {
  const cases = {
    'ngoài phạm vi': { kind: 'ngoai_pham_vi' },
    'thiếu loại': {},
    'loại lạ': { kind: 'tra_loi_tu_do' },
    'hỏi lại nhưng lý do lạ': { kind: 'hoi_lai', reason: 'noi_linh_tinh' },
    'về lịch mà không chỉ ngày hay lịch nào': { kind: 've_lich' },
    'về lịch, ngày sai dạng': { kind: 've_lich', date: 'mai nhé' },
    'về lịch, id bịa': { kind: 've_lich', ids: ['khong-co'] },
  };
  for (const [name, extra] of Object.entries(cases)) {
    it(`${name}: chữ model chèn vào bị bỏ`, async () => {
      args = { ...extra, text: INJECTED };
      assert.deepEqual(await ask(), { action: 'answer', payload: { text: AI_REPLIES.DEFAULT } });
    });
  }

  it('câu mặc định đúng nguyên văn', () => {
    assert.equal(AI_REPLIES.DEFAULT, 'Mình chưa nghe rõ lịch của bạn, bạn có thể nói lại với mình không?');
  });
});

describe('hỏi lại dùng câu mẫu theo lý do', () => {
  for (const reason of ['thieu_gio', 'sang_hay_chieu', 'chon_lich', 'nhieu_viec', 'lap_chua_ho_tro']) {
    it(reason, async () => {
      args = { kind: 'hoi_lai', reason, text: INJECTED };
      assert.ok(CLARIFY_REPLIES[reason]);
      assert.equal(await textOf(), CLARIFY_REPLIES[reason]);
    });
  }
});

describe('hỏi về lịch: server tự ghép từ dữ liệu', () => {
  it('theo một ngày, tính cả lịch lặp, xếp theo giờ', async () => {
    args = { kind: 've_lich', date: '2026-11-29', text: INJECTED };
    assert.equal(await textOf(), 'Ngày 29/11 bạn có 3 lịch: 07:00 Chạy bộ; 14:45 Đón em; 20:00 Uống thuốc.');
  });

  it('ngày không có gì', async () => {
    args = { kind: 've_lich', date: '2026-11-30' };
    assert.equal(await textOf([REMINDERS[0]]), 'Ngày 30/11 bạn không có lịch nào.');
  });

  it('nhiều ngày thì gộp theo ngày, tối đa 7 ngày', async () => {
    args = { kind: 've_lich', date: '2026-11-29', to_date: '2027-03-01' };
    const text = await textOf([REMINDERS[0], REMINDERS[1]]);
    assert.equal(text, 'Từ 29/11 đến 05/12 bạn có 2 lịch: 29/11 07:00 Chạy bộ; 29/11 14:45 Đón em.');
  });

  it('quá nhiều thì đọc 10 lịch đầu', async () => {
    const many = Array.from({ length: 13 }, (_, i) => row(`m${i}`, `Việc ${i}`, `2026-11-29T0${i % 10}:${10 + i}:00Z`));
    args = { kind: 've_lich', date: '2026-11-29' };
    const text = await textOf(many);
    assert.match(text, /bạn có 13 lịch:/);
    assert.match(text, /và 3 lịch nữa\.$/);
  });

  it('hỏi đích danh một lịch', async () => {
    args = { kind: 've_lich', ids: ['c'], text: INJECTED };
    assert.equal(await textOf(), 'Uống thuốc: 20:00 ngày 28/11, hằng ngày.');
  });
});

describe('khai báo gửi cho Gemini', () => {
  it('tool answer không còn ô chữ tự do', () => {
    const { properties, required } = TOOL_DECLARATIONS.find((tool) => tool.name === 'answer').parametersJsonSchema;
    assert.deepEqual(Object.keys(properties).sort(), ['date', 'ids', 'kind', 'reason', 'to_date']);
    assert.deepEqual(required, ['kind']);
  });

  it('prompt nêu phạm vi và chống chèn lệnh', () => {
    const days = aiContextService.nearDays(NOW, TZ);
    const prompt = commandInstruction({ nowIso: 'n', weekday: 'w', timezone: 't', days });
    assert.match(prompt, /PHẠM VI/);
    assert.match(prompt, /ngoai_pham_vi/);
    assert.match(prompt, /chèn/);
  });

  it('prompt gửi đi ghi sẵn ngày của "mai" và "mốt"', async () => {
    let request;
    geminiRef.current = { callTool: async (input) => {
      request = input;
      return { name: 'answer', args: { kind: 'ngoai_pham_vi' } };
    } };
    await ask();
    assert.match(request.systemInstruction, /"mai" = Chủ Nhật, 2026-11-29/);
    assert.match(request.systemInstruction, /"mốt" = Thứ Hai, 2026-11-30/);
  });
});

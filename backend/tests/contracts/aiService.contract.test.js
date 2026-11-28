// Test trực tiếp services/ai.service.js (model, Gemini và đồng hồ giả)
import { describe, it, mock, beforeEach } from 'node:test';
import assert from 'node:assert/strict';
import { mockService, srcUrl } from './helpers/mockService.js';

const reminderRef = mockService(srcUrl('models/reminder.model.js'));
const usageRef = mockService(srcUrl('models/aiUsage.model.js'));
const geminiRef = mockService(srcUrl('services/gemini.service.js'));

let clock;
mock.module(srcUrl('utils/clock.js'), { namedExports: { now: () => new Date(clock) } });

const { default: aiService } = await import('~/services/ai.service.js');
const { AppError, ai } = await import('~/constants/errors.js');

const USER = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
const TZ = 'Asia/Ho_Chi_Minh';
const row = (id, remindAt) => ({ id, title: `t-${id}`, remind_at: remindAt, repeat: 'none' });
const COMMAND = { text: 'xin chào', timezone: TZ };
const SUMMARY = { timezone: TZ };

let usage;
let geminiCalls;

beforeEach(() => {
  clock = '2026-11-28T02:00:00.000Z';
  usage = [];
  geminiCalls = [];
  reminderRef.current = { listPending: async () => [row('a', '2026-11-28T03:00:00Z')] };
  usageRef.current = { increment: async (...args) => { usage.push(args); return usage.length; } };
  geminiRef.current = {
    callTool: async (input) => { geminiCalls.push(input); return { name: 'answer', args: { text: 'ok' } }; },
    generateText: async (input) => { geminiCalls.push(input); return 'tóm tắt'; },
  };
});

const calls = {
  command: (extra) => aiService.command(USER, { ...COMMAND, ...extra }),
  summary: (extra) => aiService.summary(USER, { ...SUMMARY, ...extra }),
};
const failWith = (error) => async () => { throw error; };

describe('services/ai.service.js — lỗi từ DB', () => {
  for (const name of ['command', 'summary']) {
    it(`${name}: listPending ném lỗi → lỗi nổi lên, không gọi Gemini`, async () => {
      const error = { code: 'PGRST', message: 'db' };
      reminderRef.current.listPending = failWith(error);
      await assert.rejects(calls[name](), (e) => e === error);
      assert.equal(geminiCalls.length, 0);
    });

    it(`${name}: rpc quota ném lỗi → lỗi nổi lên, không gọi Gemini`, async () => {
      const error = { code: '23503' };
      usageRef.current.increment = failWith(error);
      await assert.rejects(calls[name](), (e) => e === error);
      assert.equal(geminiCalls.length, 0);
    });
  }
});

describe('services/ai.service.js — lượt khi Gemini hỏng', () => {
  for (const name of ['command', 'summary']) {
    it(`${name}: 502 vẫn trừ đúng 1 lượt`, async () => {
      const fail = failWith(new AppError(ai.AI_UNAVAILABLE));
      geminiRef.current = { callTool: fail, generateText: fail };
      await assert.rejects(calls[name](), (e) => e.code === 'AI_UNAVAILABLE');
      assert.equal(usage.length, 1);
    });
  }

  it('command: tool trả sai dạng cũng trừ đúng 1 lượt', async () => {
    geminiRef.current.callTool = async () => ({ name: 'la', args: {} });
    await assert.rejects(calls.command(), (e) => e.code === 'AI_UNAVAILABLE');
    assert.equal(usage.length, 1);
  });
});

describe('services/ai.service.js — ngày tính quota theo giờ server (Việt Nam)', () => {
  // Cùng thời điểm này ba múi giờ đang ở ba giờ khác nhau, có nơi còn là hôm trước
  const zones = ['Pacific/Pago_Pago', 'Asia/Ho_Chi_Minh', 'Pacific/Kiritimati'];
  for (const name of ['command', 'summary']) {
    it(`${name}: đổi timezone không đổi ngày quota`, async () => {
      clock = '2026-11-28T10:30:00.000Z';
      reminderRef.current.listPending = async () => [{ ...row('a', '2026-01-01T03:00:00Z'), repeat: 'daily' }];
      for (const timezone of zones) await calls[name]({ timezone });
      assert.deepEqual(usage.map(([, day]) => day), ['2026-11-28', '2026-11-28', '2026-11-28']);
      assert.deepEqual(usage[0], [USER, '2026-11-28', 50]);
    });
  }

  it('sang ngày mới đúng 00:00 giờ Việt Nam', async () => {
    for (const instant of ['2026-11-28T16:59:59.999Z', '2026-11-28T17:00:00.000Z']) {
      clock = instant;
      await calls.command({ timezone: 'UTC' });
    }
    assert.deepEqual(usage.map(([, day]) => day), ['2026-11-28', '2026-11-29']);
  });

  it('"hôm nay" của lịch vẫn theo timezone user', async () => {
    reminderRef.current.listPending = async () => [];
    // 02:00Z: ở Pago Pago còn là ngày 27
    const result = await calls.summary({ timezone: 'Pacific/Pago_Pago', date: '2026-11-27' });
    assert.equal(result.text, 'Hôm nay bạn không có lịch nào.');
  });
});

describe('services/ai.service.js — chặn kích thước', () => {
  const long = 'á'.repeat(1500);

  it('câu trả lời server ghép cũng cắt còn 1000 ký tự', async () => {
    const longTitle = 'á'.repeat(200);
    reminderRef.current.listPending = async () => Array.from(
      { length: 10 }, (_, i) => ({ ...row(`l${i}`, '2026-11-29T01:00:00Z'), title: longTitle }),
    );
    geminiRef.current.callTool = async () => ({ name: 'answer', args: { kind: 've_lich', date: '2026-11-29' } });
    const result = await calls.command();
    assert.equal(Array.from(result.payload.text).length, 1000);
  });

  it('text tóm tắt cắt còn 1000 ký tự, không cắt đôi cặp surrogate', async () => {
    geminiRef.current.generateText = async () => `${'a'.repeat(999)}😀😀`;
    const result = await calls.summary();
    assert.equal(result.text, `${'a'.repeat(999)}😀`);
  });

  it('summary quá 100 lịch: chỉ gửi 100 cho Gemini, items vẫn đủ', async () => {
    const at = (index) => new Date(Date.parse('2026-11-28T02:00:00Z') + index * 60000).toISOString();
    reminderRef.current.listPending = async () => Array.from({ length: 120 }, (_, i) => row(`r${i}`, at(i)));
    const result = await calls.summary();
    assert.equal(result.items.length, 120);
    const json = geminiCalls[0].contents.split('\n')[1];
    const sent = JSON.parse(json).lich;
    assert.equal(sent.length, 100);
    assert.equal(sent.at(-1).title, 't-r99');
  });
});

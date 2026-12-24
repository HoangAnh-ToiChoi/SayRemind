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
  };
});

const calls = {
  command: (extra) => aiService.command(USER, { ...COMMAND, ...extra }),
};
const failWith = (error) => async () => { throw error; };

describe('services/ai.service.js — lỗi từ DB', () => {
  it('command: listPending ném lỗi → lỗi nổi lên, không gọi Gemini', async () => {
    const error = { code: 'PGRST', message: 'db' };
    reminderRef.current.listPending = failWith(error);
    await assert.rejects(calls.command(), (e) => e === error);
    assert.equal(geminiCalls.length, 0);
  });

  it('command: rpc quota ném lỗi → lỗi nổi lên, không gọi Gemini', async () => {
    const error = { code: '23503' };
    usageRef.current.increment = failWith(error);
    await assert.rejects(calls.command(), (e) => e === error);
    assert.equal(geminiCalls.length, 0);
  });
});

describe('services/ai.service.js — lượt khi Gemini hỏng', () => {
  it('command: 502 vẫn trừ đúng 1 lượt', async () => {
    geminiRef.current = { callTool: failWith(new AppError(ai.AI_UNAVAILABLE)) };
    await assert.rejects(calls.command(), (e) => e.code === 'AI_UNAVAILABLE');
    assert.equal(usage.length, 1);
  });

  it('command: tool trả sai dạng cũng trừ đúng 1 lượt', async () => {
    geminiRef.current.callTool = async () => ({ name: 'la', args: {} });
    await assert.rejects(calls.command(), (e) => e.code === 'AI_UNAVAILABLE');
    assert.equal(usage.length, 1);
  });
});

describe('services/ai.service.js — ngày tính quota theo giờ server (Việt Nam)', () => {
  // Cùng thời điểm này ba múi giờ đang ở ba giờ khác nhau, có nơi còn là hôm trước
  const zones = ['Pacific/Pago_Pago', 'Asia/Ho_Chi_Minh', 'Pacific/Kiritimati'];
  it('command: đổi timezone không đổi ngày quota', async () => {
    clock = '2026-11-28T10:30:00.000Z';
    for (const timezone of zones) await calls.command({ timezone });
    assert.deepEqual(usage.map(([, day]) => day), ['2026-11-28', '2026-11-28', '2026-11-28']);
    assert.deepEqual(usage[0], [USER, '2026-11-28', 50]);
  });

  it('sang ngày mới đúng 00:00 giờ Việt Nam', async () => {
    for (const instant of ['2026-11-28T16:59:59.999Z', '2026-11-28T17:00:00.000Z']) {
      clock = instant;
      await calls.command({ timezone: 'UTC' });
    }
    assert.deepEqual(usage.map(([, day]) => day), ['2026-11-28', '2026-11-29']);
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

  it('cắt câu trả lời không cắt đôi cặp surrogate', async () => {
    reminderRef.current.listPending = async () => Array.from(
      { length: 10 }, (_, i) => ({ ...row(`s${i}`, '2026-11-29T01:00:00Z'), title: '😀'.repeat(200) }),
    );
    geminiRef.current.callTool = async () => ({ name: 'answer', args: { kind: 've_lich', date: '2026-11-29' } });
    const { payload } = await calls.command();
    assert.equal(Array.from(payload.text).length, 1000);
    assert.ok(payload.text.isWellFormed());
  });
});

describe('services/ai.service.js — Gemini trả thiếu giờ thì hỏi lại một lần', () => {
  // Lịch hằng tuần mà quên cả slots lẫn remind_at: có thật, gặp ngày 2026-12-24
  const missingTime = { name: 'create_reminder', args: { title: 'Đổ rác', repeat: 'weekly' } };
  const complete = { name: 'create_reminder', args: { title: 'Đổ rác', slots: [{ weekday: 'thu_sau', time: '17:00' }] } };
  const replyWith = (...replies) => {
    geminiRef.current.callTool = async (input) => { geminiCalls.push(input); return replies.shift(); };
  };

  it('lần hai đủ giờ → ra lịch, chỉ trừ 1 lượt của người dùng', async () => {
    replyWith(missingTime, complete);
    const result = await calls.command();
    assert.equal(result.action, 'create');
    assert.equal(Date.parse(result.payload.remind_at), Date.parse('2026-12-04T17:00:00+07:00'));
    assert.equal(geminiCalls.length, 2);
    assert.equal(usage.length, 1);
  });

  it('lần hai vẫn thiếu → 502, không gọi lần ba', async () => {
    replyWith(missingTime, missingTime, complete);
    await assert.rejects(calls.command(), (e) => e.code === 'AI_UNAVAILABLE');
    assert.equal(geminiCalls.length, 2);
  });

  it('Gemini lỗi mạng hoặc quá giờ → không gọi lại', async () => {
    geminiRef.current.callTool = async (input) => {
      geminiCalls.push(input);
      throw new AppError(ai.AI_UNAVAILABLE);
    };
    await assert.rejects(calls.command(), (e) => e.code === 'AI_UNAVAILABLE');
    assert.equal(geminiCalls.length, 1);
  });
});

// Giả lập spam /ai/command với bộ chặn thật (các file test khác bỏ chặn)
import { describe, it, beforeEach } from 'node:test';
import assert from 'node:assert/strict';
import { mockService, srcUrl } from './helpers/mockService.js';
import { withServer, requestJson } from './helpers/http.js';

const reminderRef = mockService(srcUrl('models/reminder.model.js'));
const usageRef = mockService(srcUrl('models/aiUsage.model.js'));
const geminiRef = mockService(srcUrl('services/gemini.service.js'));

const { default: app } = await import('~/app.js');
const { default: tokenService } = await import('~/services/token.service.js');
const { RATE_LIMITS } = await import('~/constants/rateLimit.js');

const { max } = RATE_LIMITS.ai;
const tokenOf = (userId) => tokenService.signAccess({ userId, sessionId: 's' });

let geminiCalls;
let usageCalls;
beforeEach(() => {
  geminiCalls = 0;
  usageCalls = 0;
  reminderRef.current = { listPending: async () => [] };
  usageRef.current = { increment: async () => { usageCalls += 1; return usageCalls; } };
  geminiRef.current = {
    callTool: async () => { geminiCalls += 1; return { name: 'answer', args: { kind: 'ngoai_pham_vi' } }; },
  };
});

const speak = (baseUrl, token) => requestJson(baseUrl, '/api/ai/command', {
  method: 'POST', token, body: { text: 'nhắc tui đi chợ', timezone: 'Asia/Ho_Chi_Minh' },
});
const burst = (baseUrl, token, count) => Promise.all(Array.from({ length: count }, () => speak(baseUrl, token)));
const countOf = (results, status) => results.filter((result) => result.status === status).length;

describe('/ai/command — chống spam theo người dùng', () => {
  it('bắn dồn dập: quá mức thì 429, không tốn Gemini và không trừ lượt trong ngày', async () => {
    await withServer(app, async ({ baseUrl }) => {
      const results = await burst(baseUrl, tokenOf('spammer'), max + 10);
      assert.equal(countOf(results, 200), max);
      assert.equal(countOf(results, 429), 10);
      assert.equal(results.find(({ status }) => status === 429).json.error, 'TOO_MANY_REQUESTS');
      assert.equal(geminiCalls, max);
      assert.equal(usageCalls, max);
    });
  });

  it('đổi token mới vẫn bị chặn; người khác cùng mạng thì không', async () => {
    await withServer(app, async ({ baseUrl }) => {
      await burst(baseUrl, tokenOf('spammer2'), max + 1);
      const renewed = tokenService.signAccess({ userId: 'spammer2', sessionId: 'phien-moi' });
      assert.equal((await speak(baseUrl, renewed)).status, 429);
      assert.equal((await speak(baseUrl, tokenOf('hang-xom'))).status, 200);
    });
  });

  it('mức cho phép đủ cho người nói liên tục nhưng không quá 6 câu mỗi phút', () => {
    assert.deepEqual(RATE_LIMITS.ai, { max: 6, windowMs: 60 * 1000 });
  });
});

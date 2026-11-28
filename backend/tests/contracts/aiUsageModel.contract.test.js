import { describe, it } from 'node:test';
import assert from 'node:assert/strict';
import { mockSupabase } from './helpers/mockService.js';

const supabaseRef = mockSupabase();
const { default: aiUsageModel } = await import('~/models/aiUsage.model.js');

describe('models/aiUsage.model.js', () => {
  it('gọi rpc increment_ai_usage đúng tham số và trả số lượt', async () => {
    const calls = [];
    supabaseRef.current = { rpc: async (...args) => { calls.push(args); return { data: 3, error: null }; } };
    assert.equal(await aiUsageModel.increment('u1', '2026-11-28', 50), 3);
    assert.deepEqual(calls, [['increment_ai_usage', { p_user: 'u1', p_day: '2026-11-28', p_limit: 50 }]]);
  });

  it('rpc trả lỗi → ném lỗi', async () => {
    const error = { code: '23503' };
    supabaseRef.current = { rpc: async () => ({ data: null, error }) };
    await assert.rejects(aiUsageModel.increment('u1', '2026-11-28', 50), (e) => e === error);
  });
});

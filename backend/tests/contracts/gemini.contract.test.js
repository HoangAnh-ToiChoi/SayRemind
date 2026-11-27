import { describe, it, mock, beforeEach } from 'node:test';
import assert from 'node:assert/strict';

// Giả lập SDK Gemini: test không bao giờ gọi mạng
let generate;
const clientOptions = [];
const requests = [];
mock.module('@google/genai', {
  namedExports: {
    FunctionCallingConfigMode: { ANY: 'ANY' },
    GoogleGenAI: class {
      constructor(options) {
        clientOptions.push(options);
        this.models = { generateContent: (request) => { requests.push(request); return generate(request); } };
      }
    },
  },
});

const { default: geminiService } = await import('~/services/gemini.service.js');
const { AI_TIMEOUT_MS } = await import('~/constants/ai.js');

const DECLARATIONS = [{ name: 'answer' }, { name: 'create_reminder' }];
const INPUT = { systemInstruction: 'hướng dẫn', contents: 'dữ liệu' };
const callTool = () => geminiService.callTool({ ...INPUT, declarations: DECLARATIONS });
const generateText = () => geminiService.generateText(INPUT);
const unavailable = (e) => e.statusCode === 502 && e.code === 'AI_UNAVAILABLE';

beforeEach(() => {
  requests.length = 0;
  clientOptions.length = 0;
});

describe('services/gemini.service.js — callTool', () => {
  it('bắt buộc gọi tool, gửi systemInstruction, model, khóa và abortSignal', async () => {
    generate = async () => ({ functionCalls: [{ name: 'answer', args: { text: 'ok' } }] });
    assert.deepEqual(await callTool(), { name: 'answer', args: { text: 'ok' } });
    const [{ model, contents, config }] = requests;
    assert.equal(model, process.env.GEMINI_MODEL);
    assert.equal(contents, 'dữ liệu');
    assert.equal(config.systemInstruction, 'hướng dẫn');
    assert.deepEqual(config.tools, [{ functionDeclarations: DECLARATIONS }]);
    assert.deepEqual(config.toolConfig, {
      functionCallingConfig: { mode: 'ANY', allowedFunctionNames: ['answer', 'create_reminder'] },
    });
    assert.ok(config.abortSignal instanceof AbortSignal);
    assert.deepEqual(clientOptions, [{ apiKey: process.env.GEMINI_API_KEY }]);
  });

  it('SDK ném lỗi → 502, giữ lỗi gốc ở cause', async () => {
    const original = new Error('quota Google');
    generate = async () => { throw original; };
    await assert.rejects(callTool(), (e) => unavailable(e) && e.cause === original);
  });

  it('quá AI_TIMEOUT_MS → hủy request và trả 502', async (t) => {
    // Rút ngắn đồng hồ: ghi lại thời hạn được yêu cầu rồi hủy ngay
    const timeout = t.mock.method(AbortSignal, 'timeout', () => AbortSignal.abort());
    generate = async ({ config }) => {
      config.abortSignal.throwIfAborted();
      return { functionCalls: [{ name: 'answer', args: {} }] };
    };
    await assert.rejects(callTool(), unavailable);
    assert.deepEqual(timeout.mock.calls[0].arguments, [AI_TIMEOUT_MS]);
  });

  const badResponses = {
    'không có functionCall': {},
    'danh sách functionCall rỗng': { functionCalls: [] },
    'gọi 2 tool': { functionCalls: [{ name: 'answer', args: {} }, { name: 'answer', args: {} }] },
  };
  for (const [name, response] of Object.entries(badResponses)) {
    it(`${name} → 502`, async () => {
      generate = async () => response;
      await assert.rejects(callTool(), unavailable);
    });
  }

  it('thiếu GEMINI_API_KEY → lỗi cấu hình (500), không đổi thành 502', async () => {
    const saved = process.env.GEMINI_API_KEY;
    delete process.env.GEMINI_API_KEY;
    try {
      await assert.rejects(callTool(), (e) => !e.isOperational && /GEMINI_API_KEY/.test(e.message));
      assert.equal(requests.length, 0);
    } finally {
      process.env.GEMINI_API_KEY = saved;
    }
  });
});

describe('services/gemini.service.js — generateText', () => {
  it('trả text đã trim, không gửi tool', async () => {
    generate = async () => ({ text: '  Chào bạn. \n' });
    assert.equal(await generateText(), 'Chào bạn.');
    const [{ config }] = requests;
    assert.equal(config.tools, undefined);
    assert.equal(config.toolConfig, undefined);
    assert.ok(config.abortSignal instanceof AbortSignal);
  });

  for (const text of [undefined, '', '   ']) {
    it(`text ${JSON.stringify(text)} → 502`, async () => {
      generate = async () => ({ text });
      await assert.rejects(generateText(), unavailable);
    });
  }

  it('SDK ném lỗi → 502', async () => {
    generate = async () => { throw new Error('mạng'); };
    await assert.rejects(generateText(), unavailable);
  });
});

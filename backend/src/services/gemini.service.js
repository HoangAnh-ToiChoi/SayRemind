import { GoogleGenAI, FunctionCallingConfigMode } from '@google/genai';
import { getGeminiApiKey, getGeminiModel } from '~/configs/gemini.config.js';
import { AI_TIMEOUT_MS, MAX_OUTPUT_TOKENS } from '~/constants/ai.js';
import { AppError, ai } from '~/constants/errors.js';

// Chỗ duy nhất gọi SDK Gemini
class GeminiService {
  // Bắt model trả lời bằng đúng một tool; chưa kiểm tên và tham số (nơi gọi kiểm)
  async callTool({ systemInstruction, contents, declarations }) {
    const allowedFunctionNames = declarations.map((declaration) => declaration.name);
    const functionCallingConfig = { mode: FunctionCallingConfigMode.ANY, allowedFunctionNames };
    const config = {
      systemInstruction,
      tools: [{ functionDeclarations: declarations }],
      toolConfig: { functionCallingConfig },
    };
    const response = await this.#generate(contents, config);
    const calls = response.functionCalls ?? [];
    if (calls.length !== 1) throw this.#unavailable('NoSingleToolCall');
    const [{ name, args }] = calls;
    return { name, args };
  }

  async generateText({ systemInstruction, contents }) {
    const response = await this.#generate(contents, { systemInstruction });
    const text = response.text?.trim();
    if (!text) throw this.#unavailable('EmptyText');
    return text;
  }

  async #generate(contents, config) {
    // Tạo client ngoài try: thiếu khóa là lỗi cấu hình (500), không được giả dạng AI bận
    const client = this.#createClient();
    const limits = { maxOutputTokens: MAX_OUTPUT_TOKENS, abortSignal: AbortSignal.timeout(AI_TIMEOUT_MS) };
    const request = { model: getGeminiModel(), contents, config: { ...config, ...limits } };
    try {
      return await client.models.generateContent(request);
    } catch (cause) {
      // Bắt để đổi mọi lỗi mạng / quá giờ / phía Google thành một mã 502, app dựa vào đó mở form tay.
      // `cause` đầy đủ chỉ để script chạy tay đọc lý do; server chỉ log tên lỗi và status.
      const error = this.#unavailable(cause?.name, cause?.status);
      throw Object.assign(error, { cause });
    }
  }

  // Log đủ để biết vì sao 502 trên production. KHÔNG ghi message / body: có thể chứa dữ liệu người dùng
  #unavailable(name, status = '-') {
    process.stderr.write(`Gemini lỗi: ${name} status=${status}\n`);
    return new AppError(ai.AI_UNAVAILABLE);
  }

  #createClient() {
    const apiKey = getGeminiApiKey();
    if (!apiKey) throw new Error('Thiếu GEMINI_API_KEY');
    return new GoogleGenAI({ apiKey });
  }
}

export default new GeminiService();

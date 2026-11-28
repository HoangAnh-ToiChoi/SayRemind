import {
  AI_DAILY_LIMIT, AI_REPLIES, ANSWER_MAX_CHARS, CLARIFY_REPLIES, MAX_CONTEXT_REMINDERS, TOOL_ACTIONS,
} from '~/constants/ai.js';
import { commandInstruction, SUMMARY_INSTRUCTION, TOOL_DECLARATIONS } from '~/constants/aiPrompt.js';
import { AppError, ai } from '~/constants/errors.js';
import { DEFAULT_TIMEZONE } from '~/constants/reminder.js';
import aiUsageModel from '~/models/aiUsage.model.js';
import reminderModel from '~/models/reminder.model.js';
import aiAnswerService from '~/services/aiAnswer.service.js';
import aiContextService from '~/services/aiContext.service.js';
import geminiService from '~/services/gemini.service.js';
import { toolArgsSchemas } from '~/validations/ai.validation.js';
import { now } from '~/utils/clock.js';

// Chỉ đề xuất: không hàm nào ở đây ghi vào bảng reminders
class AiService {
  async command(userId, { text, timezone }) {
    // Giờ hiện tại lấy ở server, không tin giờ client gửi lên
    const at = now();
    await this.#consumeQuota(userId, at);
    const rows = await reminderModel.listPending(userId);
    const reminders = aiContextService.selectUpcoming(rows, timezone, at);
    // Câu hỏi về một ngày xa hơn cửa sổ gửi cho model vẫn phải trả lời đủ: ghép từ toàn bộ lịch chưa xong
    return this.interpret({ text, timezone, reminders, at, rows });
  }

  // Tách khỏi quota và DB để script thử prompt gọi được
  async interpret(input) {
    const call = await geminiService.callTool(this.#commandRequest(input));
    const args = this.#parseArgs(call);
    return this.#toProposal(TOOL_ACTIONS[call.name], args, input);
  }

  // Ngày không có lịch thì trả câu cố định: không gọi Gemini, không tính lượt
  async summary(userId, { date, timezone }) {
    const at = now();
    const today = aiContextService.localDate(at, timezone);
    const day = date ?? today;
    const rows = await reminderModel.listPending(userId);
    const items = aiContextService.dayItems(rows, day, timezone);
    if (!items.length) return this.#emptySummary(day === today);
    await this.#consumeQuota(userId, at);
    const data = { hom_nay: today, ngay: day, lich: this.#summaryLines(items, timezone) };
    const contents = aiContextService.wrapData(data);
    const reply = await geminiService.generateText({ systemInstruction: SUMMARY_INSTRUCTION, contents });
    return { text: this.#cap(reply), items };
  }

  // Ngày quota cố định theo giờ Việt Nam (reset 00:00), không theo timezone client gửi:
  // nếu theo client thì đổi timezone là mở được thêm ngày mới để lách giới hạn
  async #consumeQuota(userId, at) {
    const day = aiContextService.localDate(at, DEFAULT_TIMEZONE);
    const count = await aiUsageModel.increment(userId, day, AI_DAILY_LIMIT);
    if (count === -1) throw new AppError(ai.AI_QUOTA_EXCEEDED);
  }

  #commandRequest({ text, timezone, reminders, at }) {
    const nowIso = aiContextService.localIso(at, timezone);
    const weekday = aiContextService.weekday(at, timezone);
    const lich = reminders.map((entry) => aiContextService.toPromptReminder(entry, timezone));
    return {
      systemInstruction: commandInstruction({ nowIso, weekday, timezone }),
      contents: aiContextService.wrapData({ cau_noi: text, lich }),
      declarations: TOOL_DECLARATIONS,
    };
  }

  // Kết quả của model là dữ liệu không tin cậy. Dùng safeParse vì ZodError sẽ thành 400 (đổ lỗi cho app)
  #parseArgs({ name, args }) {
    if (!Object.hasOwn(toolArgsSchemas, name)) throw new AppError(ai.AI_UNAVAILABLE);
    const parsed = toolArgsSchemas[name].safeParse(args);
    if (!parsed.success) throw new AppError(ai.AI_UNAVAILABLE);
    return parsed.data;
  }

  // Sửa / xóa chỉ được trỏ vào lịch đã gửi cho model (vốn đã lọc theo user)
  #toProposal(action, payload, { reminders, rows, timezone }) {
    if (action === 'create') return { action, payload };
    if (action === 'answer') {
      const text = aiAnswerService.compose(payload, { upcoming: reminders, all: rows ?? reminders, timezone });
      return { action, payload: { text } };
    }
    const current = reminders.find((entry) => entry.id === payload.id);
    if (!current) return { action: 'answer', payload: { text: CLARIFY_REPLIES.chon_lich } };
    return { action, payload: { ...payload, current } };
  }

  // Đếm theo ký tự Unicode để không cắt đôi một cặp surrogate
  #cap(text) {
    const characters = Array.from(text);
    return characters.slice(0, ANSWER_MAX_CHARS).join('');
  }

  #emptySummary(isToday) {
    const text = isToday ? AI_REPLIES.NOTHING_TODAY : AI_REPLIES.NOTHING_THAT_DAY;
    return { text, items: [] };
  }

  // Model chỉ cần tên và giờ địa phương HH:MM
  #summaryLines(items, timezone) {
    const sent = items.slice(0, MAX_CONTEXT_REMINDERS);
    return sent.map(({ title, time }) => ({ title, gio: aiContextService.localTime(time, timezone) }));
  }
}

export default new AiService();

import { AI_DAILY_LIMIT, CLARIFY_REPLIES, TOOL_ACTIONS } from '~/constants/ai.js';
import { commandInstruction, TOOL_DECLARATIONS } from '~/constants/aiPrompt.js';
import { AppError, ai } from '~/constants/errors.js';
import { DEFAULT_TIMEZONE } from '~/constants/reminder.js';
import aiUsageModel from '~/models/aiUsage.model.js';
import reminderModel from '~/models/reminder.model.js';
import aiAnswerService from '~/services/aiAnswer.service.js';
import aiContextService from '~/services/aiContext.service.js';
import aiWeeklyService from '~/services/aiWeekly.service.js';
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
    const request = this.#commandRequest(input);
    // Model đôi khi quên tham số (vd lịch hằng tuần thiếu giờ), hỏi lại thường đủ.
    // Chỉ một lần: hai lượt chờ tối đa vẫn nằm trong 30 giây app chịu đợi
    const call = await this.#validCall(request) ?? await this.#validCall(request);
    if (!call) throw new AppError(ai.AI_UNAVAILABLE);
    return this.#toProposal(TOOL_ACTIONS[call.name], call.args, input);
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
    const days = aiContextService.nearDays(at, timezone);
    const lich = reminders.map((entry) => aiContextService.toPromptReminder(entry, timezone));
    return {
      systemInstruction: commandInstruction({ nowIso, weekday, timezone, days }),
      contents: aiContextService.wrapData({ cau_noi: text, lich }),
      declarations: TOOL_DECLARATIONS,
    };
  }

  // Kết quả của model là dữ liệu không tin cậy. Dùng safeParse vì ZodError sẽ thành 400 (đổ lỗi cho app)
  // Trả null khi sai dạng
  async #validCall(request) {
    const { name, args } = await geminiService.callTool(request);
    if (!Object.hasOwn(toolArgsSchemas, name)) return null;
    const parsed = toolArgsSchemas[name].safeParse(args);
    return parsed.success ? { name, args: parsed.data } : null;
  }

  // Sửa / xóa chỉ được trỏ vào lịch đã gửi cho model (vốn đã lọc theo user)
  #toProposal(action, payload, { reminders, rows, timezone, at }) {
    if (action === 'create') return this.#toCreate(payload, { timezone, at });
    if (action === 'answer') {
      const text = aiAnswerService.compose(payload, { upcoming: reminders, all: rows ?? reminders, timezone });
      return { action, payload: { text } };
    }
    const current = reminders.find((entry) => entry.id === payload.id);
    if (!current) return { action: 'answer', payload: { text: CLARIFY_REPLIES.chon_lich } };
    return { action, payload: { ...payload, current } };
  }

  #toCreate({ slots, ...payload }, context) {
    if (!slots?.length) return { action: 'create', payload };
    return aiWeeklyService.toProposal({ ...payload, slots }, context);
  }

}

export default new AiService();

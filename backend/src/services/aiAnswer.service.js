import {
  AI_REPLIES, ANSWER_KINDS, ANSWER_LIST_MAX, ANSWER_MAX_CHARS, ANSWER_MAX_DAYS, CLARIFY_REPLIES, REPEAT_LABELS,
} from '~/constants/ai.js';
import { DAY_MS } from '~/constants/reminder.js';
import aiContextService from '~/services/aiContext.service.js';

const ISO_DATE = /^\d{4}-\d{2}-\d{2}$/;

// Ghép câu trả lời cho người dùng. Không dùng một chữ tự do nào của model: model chỉ chọn
// loại, lý do, ngày hoặc id, nên chèn lệnh vào câu nói cũng không bắt app trả lời chuyện khác được
class AiAnswerService {
  // `upcoming`: lịch đã tính lần nhắc kế tiếp (next_at). `all`: mọi lịch chưa xong, kể cả ngoài cửa sổ gửi model
  compose(choice, { upcoming, all, timezone }) {
    const text = this.#byKind(choice, { upcoming, all, timezone }) ?? AI_REPLIES.DEFAULT;
    return this.#cap(text);
  }

  // Tóm tắt buổi sáng: `items` là mọi lần nhắc trong ngày, đã xếp theo giờ
  summary(items, { date, isToday, timezone }) {
    if (!items.length) return isToday ? AI_REPLIES.NOTHING_TODAY : AI_REPLIES.NOTHING_THAT_DAY;
    const when = isToday ? 'Hôm nay' : `Ngày ${this.#shortDate(date)}`;
    const found = items.map((item) => ({ title: item.title, time: aiContextService.localTime(item.time, timezone) }));
    return this.#cap(`${when} bạn có ${found.length} lịch: ${this.#list(found, true)}.`);
  }

  // Đếm theo ký tự Unicode để không cắt đôi một cặp surrogate
  #cap(text) {
    return Array.from(text).slice(0, ANSWER_MAX_CHARS).join('');
  }

  #byKind(choice, { upcoming, all, timezone }) {
    if (choice.kind === ANSWER_KINDS.CLARIFY) return this.#clarify(choice.reason);
    if (choice.kind !== ANSWER_KINDS.SCHEDULE) return null;
    if (choice.ids?.length) return this.#named(choice.ids, upcoming, timezone);
    return this.#range(choice, all, timezone);
  }

  #clarify(reason) {
    return Object.hasOwn(CLARIFY_REPLIES, reason ?? '') ? CLARIFY_REPLIES[reason] : null;
  }

  #named(ids, reminders, timezone) {
    const found = reminders.filter((entry) => ids.includes(entry.id));
    if (!found.length) return null;
    const lines = found.slice(0, ANSWER_LIST_MAX).map((entry) => this.#describe(entry, timezone));
    return `${lines.join('; ')}.`;
  }

  #describe(entry, timezone) {
    const at = entry.next_at ?? entry.remind_at;
    const time = aiContextService.localTime(at, timezone);
    const day = this.#shortDate(aiContextService.localDate(at, timezone));
    return `${entry.title}: ${time} ngày ${day}, ${REPEAT_LABELS[entry.repeat]}`;
  }

  #range({ date, to_date: toDate }, reminders, timezone) {
    if (!this.#isDate(date)) return null;
    const days = this.#days(date, toDate);
    const found = days.flatMap((day) => this.#dayEntries(reminders, day, timezone));
    const single = days.length === 1;
    const when = single ? `Ngày ${this.#shortDate(date)}` : `Từ ${this.#shortDate(date)} đến ${this.#shortDate(days.at(-1))}`;
    if (!found.length) return `${when} bạn không có lịch nào.`;
    return `${when} bạn có ${found.length} lịch: ${this.#list(found, single)}.`;
  }

  #dayEntries(reminders, day, timezone) {
    return aiContextService.dayItems(reminders, day, timezone).map((item) => ({
      day, title: item.title, time: aiContextService.localTime(item.time, timezone),
    }));
  }

  #list(found, single) {
    const shown = found.slice(0, ANSWER_LIST_MAX).map((item) => {
      const prefix = single ? '' : `${this.#shortDate(item.day)} `;
      return `${prefix}${item.time} ${item.title}`;
    });
    const rest = found.length - shown.length;
    return rest > 0 ? `${shown.join('; ')}; và ${rest} lịch nữa` : shown.join('; ');
  }

  // Các ngày từ `from` tới `to`, chặn độ dài; `to` thiếu hoặc sai thì chỉ một ngày
  #days(from, to) {
    const start = Date.parse(`${from}T00:00:00Z`);
    const end = this.#isDate(to) ? Date.parse(`${to}T00:00:00Z`) : start;
    const span = Math.round((end - start) / DAY_MS) + 1;
    const count = Math.min(Math.max(span, 1), ANSWER_MAX_DAYS);
    return Array.from({ length: count }, (_, i) => new Date(start + i * DAY_MS).toISOString().slice(0, 10));
  }

  #isDate(value) {
    return typeof value === 'string' && ISO_DATE.test(value) && !Number.isNaN(Date.parse(`${value}T00:00:00Z`));
  }

  // YYYY-MM-DD → DD/MM
  #shortDate(date) {
    const [, month, day] = date.split('-');
    return `${day}/${month}`;
  }
}

export default new AiAnswerService();

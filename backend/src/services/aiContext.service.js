import { MAX_CONTEXT_REMINDERS, UPCOMING_DAYS, MISSED_DAYS } from '~/constants/ai.js';
import { DATA_TAG } from '~/constants/aiPrompt.js';
import { DAY_MS } from '~/constants/reminder.js';
import { localToUtc, offsetMs, nextOccurrence, occurrencesBetween } from '~/utils/recurrence.js';

const MINUTE_MS = 60 * 1000;

// Chuẩn bị dữ liệu đưa vào prompt: chọn lịch, đổi giờ, đóng gói
class AiContextService {
  // ISO theo giờ địa phương kèm offset: model khỏi phải tự đổi từ UTC
  localIso(value, timezone) {
    const date = new Date(value);
    const offset = offsetMs(date, timezone);
    const wall = new Date(date.getTime() + offset).toISOString();
    return `${wall.slice(0, 19)}${this.#offsetText(offset)}`;
  }

  // YYYY-MM-DD tại múi giờ đó
  localDate(value, timezone) {
    return this.localIso(value, timezone).slice(0, 10);
  }

  weekday(date, timezone) {
    return new Intl.DateTimeFormat('vi-VN', { weekday: 'long', timeZone: timezone }).format(date);
  }

  // Quá nhiều thì giữ lịch gần hiện tại nhất, rồi xếp lại theo thời gian
  selectUpcoming(rows, timezone, at) {
    const entries = rows.map((row) => this.#entry(row, timezone, at));
    const relevant = entries.filter((entry) => this.#isRelevant(entry, at));
    relevant.sort((a, b) => this.#distance(a, at) - this.#distance(b, at));
    const kept = relevant.slice(0, MAX_CONTEXT_REMINDERS);
    return kept.sort((a, b) => this.#time(a) - this.#time(b));
  }

  // Mọi lần kêu trong ngày địa phương [00:00, 24:00)
  dayItems(rows, date, timezone) {
    const range = { ...this.#dayRange(date, timezone), timezone };
    const items = rows.flatMap((row) => this.#occurrences(row, range));
    return items.sort((a, b) => a.time.localeCompare(b.time));
  }

  toPromptReminder(entry, timezone) {
    const nextAt = entry.next_at && this.localIso(entry.next_at, timezone);
    return { ...entry, remind_at: this.localIso(entry.remind_at, timezone), next_at: nextAt };
  }

  // Escape "<" (vẫn là JSON hợp lệ) để dữ liệu không thể tự đóng thẻ
  wrapData(data) {
    const json = JSON.stringify(data).replaceAll('<', '\\u003c');
    return `<${DATA_TAG}>\n${json}\n</${DATA_TAG}>`;
  }

  #offsetText(offset) {
    const total = Math.abs(Math.round(offset / MINUTE_MS));
    const hours = String(Math.floor(total / 60)).padStart(2, '0');
    const minutes = String(total % 60).padStart(2, '0');
    return `${offset < 0 ? '-' : '+'}${hours}:${minutes}`;
  }

  #entry({ id, title, remind_at: remindAt, repeat }, timezone, at) {
    const next = nextOccurrence({ remindAt, repeat, after: at, timezone });
    return { id, title, remind_at: remindAt, repeat, next_at: next ? next.toISOString() : null };
  }

  // Lịch đã lỡ không còn next_at nên lấy giờ nhắc gốc
  #time(entry) {
    return Date.parse(entry.next_at ?? entry.remind_at);
  }

  #distance(entry, at) {
    return Math.abs(this.#time(entry) - at.getTime());
  }

  #isRelevant(entry, at) {
    const delta = this.#time(entry) - at.getTime();
    return delta >= -MISSED_DAYS * DAY_MS && delta <= UPCOMING_DAYS * DAY_MS;
  }

  // Nửa đêm kế tiếp tính theo lịch địa phương (ngày đổi giờ DST không dài đúng 24h)
  #dayRange(date, timezone) {
    const [year, month, day] = date.split('-').map(Number);
    const from = localToUtc({ year, month, day }, timezone);
    const to = localToUtc({ year, month, day: day + 1 }, timezone);
    return { from, to };
  }

  #occurrences({ id, title, remind_at: remindAt, repeat }, range) {
    const times = occurrencesBetween({ ...range, remindAt, repeat });
    return times.map((time) => ({ id, title, time: time.toISOString() }));
  }
}

export default new AiContextService();

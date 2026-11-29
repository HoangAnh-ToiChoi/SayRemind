import { DAYS_PER_WEEK } from '~/constants/reminder.js';
import aiContextService from '~/services/aiContext.service.js';
import { localToUtc } from '~/utils/recurrence.js';

// Model chỉ chọn thứ và giờ; ngày do server tính vì model hay cộng ngày sai
class AiWeeklyService {
  // slots: [{ weekday: 1..7 (thứ Hai là 1), time: 'HH:mm' }]
  toProposal({ title, note, slots }, context) {
    const text = note === undefined ? { title } : { title, note };
    const unique = this.#unique(slots);
    if (this.#isEveryDay(unique)) {
      const remindAt = this.#firstDaily(unique[0].time, context);
      return { action: 'create', payload: { ...text, remind_at: remindAt, repeat: 'daily' } };
    }
    const items = unique.map((slot) => ({ ...text, remind_at: this.#firstWeekly(slot, context), repeat: 'weekly' }));
    if (items.length === 1) return { action: 'create', payload: items[0] };
    return { action: 'create_many', payload: { items } };
  }

  // Bỏ cặp trùng, xếp từ thứ Hai rồi theo giờ
  #unique(slots) {
    const byKey = new Map(slots.map((slot) => [`${slot.weekday} ${slot.time}`, slot]));
    const keys = [...byKey.keys()].sort();
    return keys.map((key) => byKey.get(key));
  }

  // Bảy ngày khác nhau, cùng một giờ
  #isEveryDay(slots) {
    if (slots.length !== DAYS_PER_WEEK) return false;
    const days = new Set(slots.map((slot) => slot.weekday));
    return days.size === DAYS_PER_WEEK && slots.every((slot) => slot.time === slots[0].time);
  }

  #firstWeekly({ weekday, time }, context) {
    const today = this.#todayWeekday(context);
    const ahead = (weekday - today + DAYS_PER_WEEK) % DAYS_PER_WEEK;
    return this.#firstAfterNow(time, { ahead, step: DAYS_PER_WEEK }, context);
  }

  #firstDaily(time, context) {
    return this.#firstAfterNow(time, { ahead: 0, step: 1 }, context);
  }

  // Giờ đó của ngày cách hôm nay `ahead` ngày; đã qua thì cộng thêm một chu kỳ
  #firstAfterNow(time, { ahead, step }, { timezone, at }) {
    const soonest = this.#instant(time, ahead, { timezone, at });
    const chosen = soonest > at ? soonest : this.#instant(time, ahead + step, { timezone, at });
    return aiContextService.localIso(chosen, timezone);
  }

  #instant(time, ahead, { timezone, at }) {
    const [year, month, day] = this.#today({ timezone, at });
    const [hour, minute] = time.split(':').map(Number);
    return localToUtc({ year, month, day: day + ahead, hour, minute }, timezone);
  }

  #today({ timezone, at }) {
    const date = aiContextService.localDate(at, timezone);
    return date.split('-').map(Number);
  }

  // 1 = thứ Hai … 7 = Chủ nhật
  #todayWeekday(context) {
    const [year, month, day] = this.#today(context);
    const sundayFirst = new Date(Date.UTC(year, month - 1, day)).getUTCDay();
    return sundayFirst || DAYS_PER_WEEK;
  }
}

export default new AiWeeklyService();

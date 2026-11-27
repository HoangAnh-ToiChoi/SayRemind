import { AppError, reminder } from '~/constants/errors.js';
import { DEFAULT_TIMEZONE } from '~/constants/reminder.js';
import reminderModel from '~/models/reminder.model.js';
import userSettingsModel from '~/models/userSettings.model.js';
import { now } from '~/utils/clock.js';
import { nextOccurrence, occurrencesBetween } from '~/utils/recurrence.js';

class ReminderService {
  async list(userId, { from, to }) {
    const timezone = await this.#timezone(userId);
    const rows = await reminderModel.listPending(userId);
    const inRange = rows.filter((row) => !from || this.#hasOccurrence(row, { from, to }, timezone));
    return inRange.map((row) => this.#withNextAt(row, timezone)).sort(this.#byNextAt);
  }

  async create(userId, body) {
    this.#assertNotPast(body);
    const fields = { ...body, note: body.note ?? null, remind_at: new Date(body.remind_at).toISOString() };
    const created = await reminderModel.create(userId, fields);
    return this.#withNextAt(created, await this.#timezone(userId));
  }

  async update(userId, id, patch) {
    const existing = await this.#getOrThrow(id, userId);
    // Chỉ kiểm quá khứ khi người dùng đổi giờ/kiểu lặp; sửa title/note của lịch đã lỡ thì cho qua
    if (patch.remind_at || patch.repeat) this.#assertNotPast({ ...existing, ...patch });
    const updated = await reminderModel.update(id, userId, this.#patchFields(patch));
    if (!updated) throw new AppError(reminder.NOT_FOUND);
    return this.#withNextAt(updated, await this.#timezone(userId));
  }

  async remove(userId, id) {
    const removed = await reminderModel.remove(id, userId);
    if (!removed) throw new AppError(reminder.NOT_FOUND);
    return { id };
  }

  // Lịch lặp không có trạng thái "xong": app tự tính lần kế tiếp
  async markDone(userId, id) {
    const existing = await this.#getOrThrow(id, userId);
    if (existing.repeat !== 'none') throw new AppError(reminder.REPEATING_CANNOT_DONE);
    const updated = await reminderModel.update(id, userId, { done: true });
    if (!updated) throw new AppError(reminder.NOT_FOUND);
    return this.#withNextAt(updated, await this.#timezone(userId));
  }

  async #getOrThrow(id, userId) {
    const found = await reminderModel.findById(id, userId);
    if (!found) throw new AppError(reminder.NOT_FOUND);
    return found;
  }

  async #timezone(userId) {
    return (await userSettingsModel.findTimezone(userId)) ?? DEFAULT_TIMEZONE;
  }

  // Lịch không lặp mà giờ đã qua thì vô nghĩa khi tạo / sửa (lịch lặp thì luôn có lần kế tiếp)
  #assertNotPast({ repeat, remind_at: remindAt }) {
    if (repeat === 'none' && new Date(remindAt) <= now()) throw new AppError(reminder.IN_PAST);
  }

  // Dời sang giờ tương lai thì lịch sống lại (done=false)
  #patchFields(patch) {
    if (!patch.remind_at) return patch;
    const remindAt = new Date(patch.remind_at);
    const revive = remindAt > now() ? { done: false } : {};
    return { ...patch, remind_at: remindAt.toISOString(), ...revive };
  }

  #hasOccurrence(row, { from, to }, timezone) {
    const input = { remindAt: row.remind_at, repeat: row.repeat, from, to, timezone };
    return occurrencesBetween(input).length > 0;
  }

  #withNextAt(row, timezone) {
    const next = nextOccurrence({ remindAt: row.remind_at, repeat: row.repeat, after: now(), timezone });
    return { ...row, next_at: next ? next.toISOString() : null };
  }

  // null xếp cuối
  #byNextAt(a, b) {
    if (a.next_at === b.next_at) return 0;
    if (a.next_at === null) return 1;
    if (b.next_at === null) return -1;
    return a.next_at < b.next_at ? -1 : 1;
  }
}

export default new ReminderService();

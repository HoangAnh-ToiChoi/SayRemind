import { AppError, reminder } from '~/constants/errors.js';
import { DEFAULT_TIMEZONE } from '~/constants/reminder.js';
import reminderModel from '~/models/reminder.model.js';
import userSettingsModel from '~/models/userSettings.model.js';
import { now } from '~/utils/clock.js';
import { isValidTimezone } from '~/utils/timezone.js';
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
    const created = await reminderModel.create(userId, this.#newFields(body));
    return this.#withNextAt(created, await this.#timezone(userId));
  }

  // Kiểm hết rồi mới ghi: một lịch sai thì không lưu lịch nào
  async createMany(userId, { items }) {
    items.forEach((item) => this.#assertNotPast(item));
    const rows = items.map((item) => this.#newFields(item));
    const created = await reminderModel.createMany(userId, rows);
    const timezone = await this.#timezone(userId);
    return created.map((row) => this.#withNextAt(row, timezone));
  }

  async update(userId, id, patch) {
    const existing = await this.#getOrThrow(id, userId);
    // Chỉ kiểm quá khứ khi người dùng đổi giờ/kiểu lặp; sửa title/note của lịch đã lỡ thì cho qua
    const merged = { ...existing, ...patch };
    if (patch.remind_at || patch.repeat) this.#assertNotPast(merged);
    const updated = await reminderModel.update(id, userId, this.#patchFields(patch, merged));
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
    const stored = await userSettingsModel.findTimezone(userId);
    // Giá trị hỏng trong DB không được làm sập API (Intl ném RangeError)
    return isValidTimezone(stored) ? stored : DEFAULT_TIMEZONE;
  }

  // Lịch không lặp mà giờ đã qua thì vô nghĩa khi tạo / sửa (lịch lặp thì luôn có lần kế tiếp)
  #assertNotPast({ repeat, remind_at: remindAt }) {
    if (repeat === 'none' && new Date(remindAt) <= now()) throw new AppError(reminder.IN_PAST);
  }

  #newFields(body) {
    return { ...body, note: body.note ?? null, remind_at: new Date(body.remind_at).toISOString() };
  }

  #patchFields(patch, merged) {
    const fields = { ...patch };
    if (patch.remind_at) fields.remind_at = new Date(patch.remind_at).toISOString();
    if (this.#shouldRevive(patch, merged)) fields.done = false;
    return fields;
  }

  // Lịch lặp không có trạng thái "xong"; lịch dời sang giờ tương lai thì sống lại
  #shouldRevive(patch, { repeat }) {
    if (repeat !== 'none') return true;
    return Boolean(patch.remind_at) && new Date(patch.remind_at) > now();
  }

  #hasOccurrence(row, { from, to }, timezone) {
    const input = { remindAt: row.remind_at, repeat: row.repeat, from, to, timezone };
    return occurrencesBetween({ ...input, limit: 1 }).length > 0;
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

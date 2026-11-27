import { HHMM_LENGTH } from '~/constants/settings.js';
import userSettingsModel from '~/models/userSettings.model.js';

class SettingsService {
  async get(userId) {
    const found = await userSettingsModel.findSettings(userId);
    const row = found ?? await this.#createDefault(userId);
    return this.#toResponse(row);
  }

  async update(userId, patch) {
    const saved = await userSettingsModel.upsert(userId, patch);
    return this.#toResponse(saved);
  }

  // Đọc lại sau khi tạo: insert bị bỏ qua do trùng thì không trả dòng nào
  async #createDefault(userId) {
    await userSettingsModel.createDefault(userId);
    return userSettingsModel.findSettings(userId);
  }

  #toResponse(row) {
    return { ...row, summary_time: row.summary_time.slice(0, HHMM_LENGTH) };
  }
}

export default new SettingsService();

import { SETTINGS_MESSAGES } from '~/constants/settings.js';
import settingsService from '~/services/settings.service.js';

class SettingsController {
  async get(req, res) {
    const data = await settingsService.get(req.user.id);
    return res.success(data);
  }

  async update(req, res) {
    const data = await settingsService.update(req.user.id, req.body);
    return res.success(data, SETTINGS_MESSAGES.UPDATED);
  }
}

export default new SettingsController();

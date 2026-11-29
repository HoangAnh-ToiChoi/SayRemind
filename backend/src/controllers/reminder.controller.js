import { REMINDER_MESSAGES } from '~/constants/reminder.js';
import reminderService from '~/services/reminder.service.js';

class ReminderController {
  async list(req, res) {
    const data = await reminderService.list(req.user.id, req.query);
    return res.success(data);
  }

  async create(req, res) {
    const data = await reminderService.create(req.user.id, req.body);
    return res.created(data, REMINDER_MESSAGES.CREATED);
  }

  async createMany(req, res) {
    const data = await reminderService.createMany(req.user.id, req.body);
    return res.created(data, REMINDER_MESSAGES.CREATED_MANY);
  }

  async update(req, res) {
    const data = await reminderService.update(req.user.id, req.params.id, req.body);
    return res.success(data, REMINDER_MESSAGES.UPDATED);
  }

  async remove(req, res) {
    const data = await reminderService.remove(req.user.id, req.params.id);
    return res.success(data, REMINDER_MESSAGES.DELETED);
  }

  async markDone(req, res) {
    const data = await reminderService.markDone(req.user.id, req.params.id);
    return res.success(data, REMINDER_MESSAGES.DONE);
  }
}

export default new ReminderController();

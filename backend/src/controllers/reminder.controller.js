import reminderService from '~/services/reminder.service.js';

class ReminderController {
  async list(req, res) {
    const data = await reminderService.list(req.user.id, req.query);
    return res.success(data);
  }

  async create(req, res) {
    const data = await reminderService.create(req.user.id, req.body);
    return res.created(data, 'Đã tạo lịch nhắc');
  }

  async update(req, res) {
    const data = await reminderService.update(req.user.id, req.params.id, req.body);
    return res.success(data, 'Đã cập nhật lịch nhắc');
  }

  async remove(req, res) {
    const data = await reminderService.remove(req.user.id, req.params.id);
    return res.success(data, 'Đã xóa lịch nhắc');
  }

  async markDone(req, res) {
    const data = await reminderService.markDone(req.user.id, req.params.id);
    return res.success(data, 'Đã đánh dấu xong');
  }
}

export default new ReminderController();

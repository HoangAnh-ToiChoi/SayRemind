import getSupabase from '~/configs/supabase.js';
import { MAX_PENDING_REMINDERS } from '~/constants/reminder.js';

const REMINDER_COLUMNS = 'id, user_id, title, note, remind_at, repeat, done, created_at, updated_at';

class ReminderModel {
  // Mọi lịch chưa xong của user (cả lịch lặp); lọc theo khoảng làm ở service vì phải tính lần lặp
  async listPending(userId) {
    const { data, error } = await getSupabase()
      .from('reminders')
      .select(REMINDER_COLUMNS)
      .eq('user_id', userId)
      .eq('done', false)
      .order('remind_at')
      .limit(MAX_PENDING_REMINDERS);
    if (error) throw error;
    return data;
  }

  async findById(id, userId) {
    const { data, error } = await getSupabase()
      .from('reminders')
      .select(REMINDER_COLUMNS)
      .eq('id', id)
      .eq('user_id', userId)
      .maybeSingle();
    if (error) throw error;
    return data;
  }

  async create(userId, fields) {
    const { data, error } = await getSupabase()
      .from('reminders')
      .insert({ ...fields, user_id: userId })
      .select(REMINDER_COLUMNS)
      .single();
    if (error) throw error;
    return data;
  }

  // Một lệnh insert nhiều dòng: được hết hoặc không được gì
  async createMany(userId, rows) {
    const owned = rows.map((fields) => ({ ...fields, user_id: userId }));
    const { data, error } = await getSupabase()
      .from('reminders')
      .insert(owned)
      .select(REMINDER_COLUMNS);
    if (error) throw error;
    return data;
  }

  // Trả dòng sau khi sửa, hoặc null nếu không có dòng nào khớp (id sai / của user khác)
  async update(id, userId, fields) {
    const { data, error } = await getSupabase()
      .from('reminders')
      .update(fields)
      .eq('id', id)
      .eq('user_id', userId)
      .select(REMINDER_COLUMNS);
    if (error) throw error;
    return data[0] ?? null;
  }

  // Trả true nếu có dòng bị xóa
  async remove(id, userId) {
    const { data, error } = await getSupabase()
      .from('reminders')
      .delete()
      .eq('id', id)
      .eq('user_id', userId)
      .select('id');
    if (error) throw error;
    return data.length > 0;
  }
}

export default new ReminderModel();

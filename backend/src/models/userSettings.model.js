import getSupabase from '~/configs/supabase.js';

const SETTINGS_COLUMNS = 'summary_time, summary_enabled, timezone';

class UserSettingsModel {
  // Chưa có dòng settings thì trả null (nơi gọi tự dùng múi giờ mặc định)
  async findTimezone(userId) {
    const { data, error } = await getSupabase()
      .from('user_settings')
      .select('timezone')
      .eq('user_id', userId)
      .maybeSingle();
    if (error) throw error;
    return data?.timezone ?? null;
  }

  async findSettings(userId) {
    const { data, error } = await getSupabase()
      .from('user_settings')
      .select(SETTINGS_COLUMNS)
      .eq('user_id', userId)
      .maybeSingle();
    if (error) throw error;
    return data;
  }

  // Giá trị mặc định do DB điền. ignoreDuplicates: request song song đã tạo / sửa dòng thì giữ nguyên
  async createDefault(userId) {
    const { error } = await getSupabase()
      .from('user_settings')
      .upsert({ user_id: userId }, { onConflict: 'user_id', ignoreDuplicates: true });
    if (error) throw error;
  }

  // Chỉ cột có trong fields bị ghi đè; chưa có dòng thì cột còn lại lấy mặc định của DB
  async upsert(userId, fields) {
    const { data, error } = await getSupabase()
      .from('user_settings')
      .upsert({ ...fields, user_id: userId }, { onConflict: 'user_id' })
      .select(SETTINGS_COLUMNS)
      .single();
    if (error) throw error;
    return data;
  }
}

export default new UserSettingsModel();

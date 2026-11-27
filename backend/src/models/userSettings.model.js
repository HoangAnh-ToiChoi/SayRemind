import getSupabase from '~/configs/supabase.js';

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
}

export default new UserSettingsModel();

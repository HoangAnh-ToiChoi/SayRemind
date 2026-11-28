import getSupabase from '~/configs/supabase.js';

// Chỉ các cột app được phép thấy
const USER_COLUMNS = 'id, email, full_name, avatar_url';

class UserModel {
  // Đăng nhập lần nào cũng làm mới email/tên/ảnh theo Google
  async upsertByGoogleSub({ googleSub, email, fullName, avatarUrl }) {
    const { data, error } = await getSupabase()
      .from('users')
      .upsert({ google_sub: googleSub, email, full_name: fullName, avatar_url: avatarUrl }, { onConflict: 'google_sub' })
      .select(USER_COLUMNS)
      .single();
    if (error) throw error;
    return data;
  }

  async findById(id) {
    const { data, error } = await getSupabase()
      .from('users')
      .select(USER_COLUMNS)
      .eq('id', id)
      .maybeSingle();
    if (error) throw error;
    return data;
  }

  // FK on delete cascade xóa luôn phiên, lịch, cài đặt, lượt AI
  async deleteById(id) {
    const { error } = await getSupabase().from('users').delete().eq('id', id);
    if (error) throw error;
  }
}

export default new UserModel();

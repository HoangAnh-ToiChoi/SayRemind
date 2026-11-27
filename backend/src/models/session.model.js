import getSupabase from '~/configs/supabase.js';

const SESSION_COLUMNS = 'id, user_id, expires_at';

class SessionModel {
  async create({ userId, refreshTokenHash, expiresAt }) {
    const { data, error } = await getSupabase()
      .from('user_sessions')
      .insert({ user_id: userId, refresh_token_hash: refreshTokenHash, expires_at: expiresAt.toISOString() })
      .select(SESSION_COLUMNS)
      .single();
    if (error) throw error;
    return data;
  }

  async findByHash(refreshTokenHash) {
    const { data, error } = await getSupabase()
      .from('user_sessions')
      .select(SESSION_COLUMNS)
      .eq('refresh_token_hash', refreshTokenHash)
      .maybeSingle();
    if (error) throw error;
    return data;
  }

  // Trả số dòng đã xóa: hai request refresh cùng lúc thì chỉ một bên xóa được (trả 1)
  async deleteById(id, userId) {
    const { data, error } = await getSupabase()
      .from('user_sessions')
      .delete()
      .eq('id', id)
      .eq('user_id', userId)
      .select('id');
    if (error) throw error;
    return data.length;
  }

  async deleteByIdAndUser(id, userId) {
    const { data, error } = await getSupabase()
      .from('user_sessions')
      .delete()
      .eq('id', id)
      .eq('user_id', userId)
      .select('id');
    if (error) throw error;
    return data.length;
  }
}

export default new SessionModel();

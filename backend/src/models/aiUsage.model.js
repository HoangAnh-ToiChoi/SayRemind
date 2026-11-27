import getSupabase from '~/configs/supabase.js';

class AiUsageModel {
  // Tăng lượt nguyên tử trong DB; trả số lượt mới, hoặc -1 khi đã chạm giới hạn
  async increment(userId, day, limit) {
    const params = { p_user: userId, p_day: day, p_limit: limit };
    const { data, error } = await getSupabase().rpc('increment_ai_usage', params);
    if (error) throw error;
    return data;
  }
}

export default new AiUsageModel();

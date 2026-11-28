import { createClient } from '@supabase/supabase-js';

let client;

// Supabase đổi tên khóa service_role thành "secret key" (sb_secret_…): nhận cả hai tên
const getSupabaseKey = () => process.env.SUPABASE_SERVICE_ROLE_KEY || process.env.SUPABASE_SECRET_KEY;

// Khởi tạo lười: import file không cần biến môi trường, chỉ lúc gọi truy vấn đầu tiên mới cần
function getSupabase() {
  if (client) return client;
  const url = process.env.SUPABASE_URL;
  const key = getSupabaseKey();
  if (!url || !key) throw new Error('Thiếu SUPABASE_URL, hoặc thiếu SUPABASE_SERVICE_ROLE_KEY / SUPABASE_SECRET_KEY');
  client = createClient(url, key, { auth: { persistSession: false } });
  return client;
}

export { getSupabaseKey };
export default getSupabase;

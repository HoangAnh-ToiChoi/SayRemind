-- 002_grants: cấp quyền bảng cho backend. Chạy lại nhiều lần không lỗi.
-- Supabase không còn tự cấp quyền cho bảng mới, thiếu file này backend nhận lỗi 42501.
-- Chỉ cấp cho service_role (khóa bí mật của backend); anon và authenticated không được gì.

grant usage on schema public to service_role;

grant select, insert, update, delete
  on table users, user_sessions, reminders, user_settings, ai_usage
  to service_role;

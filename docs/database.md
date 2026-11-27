# Cơ sở dữ liệu (Supabase Postgres)

Nguồn: `backend/scripts/migrations/001_init.sql` (chạy lại nhiều lần không lỗi). Cần extension `pgcrypto` (cho `gen_random_uuid()`).

**RLS:** mọi bảng `enable row level security` và KHÔNG có policy nào. Nghĩa là khóa anon/authenticated không đọc được gì; chỉ backend dùng service role (bỏ qua RLS) truy cập. Mọi truy vấn trong model phải tự lọc theo `user_id`.

## users
| Cột | Kiểu | Ràng buộc |
|---|---|---|
| id | uuid | pk, default `gen_random_uuid()` |
| google_sub | text | not null, unique |
| email | text | not null |
| full_name | text | null |
| avatar_url | text | null |
| created_at | timestamptz | not null, default `now()` |

## user_sessions
| Cột | Kiểu | Ràng buộc |
|---|---|---|
| id | uuid | pk, default `gen_random_uuid()` |
| user_id | uuid | not null, fk users(id) on delete cascade |
| refresh_token_hash | text | not null, unique |
| expires_at | timestamptz | not null |
| created_at | timestamptz | not null, default `now()` |

Index: `idx_user_sessions_user_id (user_id)`, `idx_user_sessions_expires_at (expires_at)`.

## reminders
| Cột | Kiểu | Ràng buộc |
|---|---|---|
| id | uuid | pk, default `gen_random_uuid()` |
| user_id | uuid | not null, fk users(id) on delete cascade |
| title | text | not null, check độ dài sau `btrim` từ 1 đến 120 |
| note | text | null, check ≤ 500 ký tự |
| remind_at | timestamptz | not null (lần kêu đầu tiên) |
| repeat | text | not null, default `'none'`, check in `none/daily/weekly/monthly` |
| done | boolean | not null, default false (chỉ dùng khi `repeat = none`) |
| created_at | timestamptz | not null, default `now()` |
| updated_at | timestamptz | not null, default `now()`, trigger tự cập nhật |

Index: `idx_reminders_user_remind_at (user_id, remind_at)`.
Trigger: `trg_reminders_updated_at` (before update) gọi `set_updated_at()`.

## user_settings
| Cột | Kiểu | Ràng buộc |
|---|---|---|
| user_id | uuid | pk, fk users(id) on delete cascade |
| summary_time | time | not null, default `'07:00'` |
| summary_enabled | boolean | not null, default true |
| timezone | text | not null, default `'Asia/Ho_Chi_Minh'` |
| updated_at | timestamptz | not null, default `now()`, trigger tự cập nhật |

Trigger: `trg_user_settings_updated_at` (before update).

## ai_usage
| Cột | Kiểu | Ràng buộc |
|---|---|---|
| user_id | uuid | not null, fk users(id) on delete cascade |
| day | date | not null |
| count | int | not null, default 0 |

Khóa chính: `(user_id, day)`.

## Hàm
- `set_updated_at()` — trigger function, gán `new.updated_at = now()`.
- `increment_ai_usage(p_user uuid, p_day date, p_limit int) returns int` — tăng lượt AI nguyên tử bằng một câu `insert … on conflict (user_id, day) do update set count = count + 1 where count < p_limit returning count`. Dòng mới có count = 1. Trả về count mới; trả `-1` khi đã chạm giới hạn (hoặc `p_limit < 1`). `security definer`, `set search_path = public`; đã `revoke execute` khỏi `public, anon, authenticated`, chỉ service role gọi được.

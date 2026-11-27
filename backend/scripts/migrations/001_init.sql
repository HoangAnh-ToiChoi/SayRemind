-- 001_init: bảng ban đầu của SayRemind. Chạy lại nhiều lần không lỗi.
-- Mọi bảng bật RLS, KHÔNG policy (backend dùng service role).

create extension if not exists pgcrypto;

create table if not exists users (
  id uuid primary key default gen_random_uuid(),
  google_sub text not null unique,
  email text not null,
  full_name text,
  avatar_url text,
  created_at timestamptz not null default now()
);

create table if not exists user_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references users (id) on delete cascade,
  refresh_token_hash text not null unique,
  expires_at timestamptz not null,
  created_at timestamptz not null default now()
);

create table if not exists reminders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references users (id) on delete cascade,
  title text not null check (char_length(btrim(title)) between 1 and 120),
  note text check (note is null or char_length(note) <= 500),
  remind_at timestamptz not null,
  repeat text not null default 'none' check (repeat in ('none', 'daily', 'weekly', 'monthly')),
  done boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists user_settings (
  user_id uuid primary key references users (id) on delete cascade,
  summary_time time not null default '07:00',
  summary_enabled boolean not null default true,
  timezone text not null default 'Asia/Ho_Chi_Minh',
  updated_at timestamptz not null default now()
);

create table if not exists ai_usage (
  user_id uuid not null references users (id) on delete cascade,
  day date not null,
  count int not null default 0,
  primary key (user_id, day)
);

create index if not exists idx_reminders_user_remind_at on reminders (user_id, remind_at);
create index if not exists idx_user_sessions_user_id on user_sessions (user_id);
create index if not exists idx_user_sessions_expires_at on user_sessions (expires_at);

create or replace function set_updated_at()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists trg_reminders_updated_at on reminders;
create trigger trg_reminders_updated_at
  before update on reminders
  for each row execute function set_updated_at();

drop trigger if exists trg_user_settings_updated_at on user_settings;
create trigger trg_user_settings_updated_at
  before update on user_settings
  for each row execute function set_updated_at();

alter table users enable row level security;
alter table user_sessions enable row level security;
alter table reminders enable row level security;
alter table user_settings enable row level security;
alter table ai_usage enable row level security;

-- Tăng lượt AI nguyên tử. Trả count mới (bắt đầu 1), hoặc -1 nếu đã chạm p_limit.
create or replace function increment_ai_usage(p_user uuid, p_day date, p_limit int)
returns int
language plpgsql
security definer
set search_path = public
as $$
declare
  v_count int;
begin
  if p_limit < 1 then
    return -1;
  end if;

  insert into ai_usage as u (user_id, day, count)
  values (p_user, p_day, 1)
  on conflict (user_id, day) do update
    set count = u.count + 1
    where u.count < p_limit
  returning u.count into v_count;

  if v_count is null then
    return -1;
  end if;
  return v_count;
end;
$$;

revoke execute on function increment_ai_usage(uuid, date, int) from public, anon, authenticated;
grant execute on function increment_ai_usage(uuid, date, int) to service_role;

-- SinoTime: cấu trúc dữ liệu trên Supabase (phiên bản 1)
-- Cách dùng: Supabase → SQL Editor → dán toàn bộ file này → Run. Chạy lại nhiều lần vẫn an toàn.
--
-- Phân quyền:
--   * Tài khoản ĐẦU TIÊN đăng ký trong app là CHỦ (owner): toàn quyền.
--   * Chủ (hoặc người được giao quyền "users") tạo thêm tài khoản trong app → Quản trị → Tài khoản
--     và tick các phần được phép thao tác.
--   * Tab nào không được giao quyền thì app ẩn đi.
--   * Đăng nhập bằng SĐT / tên: app đổi thành email nội bộ <sđt>@sino-times.vercel.app hoặc u.<tên>@sino-times.vercel.app.
--     Cần TẮT "Confirm email" (Authentication → Sign In / Providers → Email).
--   * Email đăng ký mà không có trong danh sách sẽ không xem được gì.
--
-- Mã quyền: pay = Xem lương & báo cáo, att = Chấm công, adv = Tạm ứng, emps = Nhân viên, shifts = Ca làm & đơn giá,
--           settings = Cài đặt & dữ liệu, users = Tài khoản & phân quyền

create table if not exists public.app_users (
  email text primary key check (email = lower(email)),
  user_id uuid unique references auth.users(id) on delete set null,
  name text,
  role text not null default 'member' check (role in ('owner','member')),
  perms text[] not null default '{}',
  created_at timestamptz not null default now()
);

create table if not exists public.settings (
  id int primary key default 1 check (id = 1),
  shop text not null default 'SINO Coffee',
  ot_mul numeric not null default 1,
  updated_at timestamptz not null default now()
);

create table if not exists public.shifts (
  id text primary key,
  name text not null,
  start_time text not null,          -- 'HH:MM'
  end_time text not null,            -- 'HH:MM'
  rate integer not null,             -- đồng/giờ
  updated_at timestamptz not null default now()
);

create table if not exists public.employees (
  id text primary key,
  name text not null,
  phone text,
  color text,
  shifts text[] not null default '{}',   -- ca cố định
  off int[] not null default '{}',       -- ngày nghỉ trong tuần (0 = CN)
  active boolean not null default true,
  salary bigint not null default 0,      -- lương cố định/tháng; 0 = tính theo ca
  updated_at timestamptz not null default now()
);

-- Nâng cấp từ bản cũ (migration 002)
alter table public.employees add column if not exists salary bigint not null default 0;

create table if not exists public.attendance (
  id text primary key,
  date date not null,
  emp_id text not null references public.employees(id) on delete cascade,
  shift_id text not null,
  status text not null check (status in ('work','absent')),
  mins integer not null default 0,       -- số phút của ca lúc chấm
  rate integer not null default 0,       -- đơn giá lúc chấm (giữ nguyên khi đổi giá ca)
  early_min integer not null default 0,  -- về sớm / đi trễ
  ot_min integer not null default 0,     -- tăng ca
  note text,
  updated_at timestamptz not null default now()
);
create index if not exists attendance_date_idx on public.attendance(date);

create table if not exists public.advances (
  id text primary key,
  emp_id text not null references public.employees(id) on delete cascade,
  date date not null,
  amount bigint not null,
  note text,
  updated_at timestamptz not null default now()
);
create index if not exists advances_date_idx on public.advances(date);

-- ---------- Hàm kiểm tra quyền ----------
create or replace function public.me_email() returns text
language sql stable as $$ select lower(coalesce(auth.jwt() ->> 'email','')) $$;

create or replace function public.is_member() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.app_users where email = public.me_email());
$$;

create or replace function public.is_owner() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.app_users where email = public.me_email() and role = 'owner');
$$;

create or replace function public.my_perms() returns text[]
language sql stable security definer set search_path = public as $$
  select case when role = 'owner' then array['pay','att','adv','emps','shifts','settings','users'] else perms end
  from public.app_users where email = public.me_email();
$$;

create or replace function public.can(p text) returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce(p = any(public.my_perms()), false);
$$;

-- ---------- Liên kết tài khoản đăng nhập ----------
-- Người đăng ký đầu tiên thành CHỦ; người sau được nối vào dòng đã được tạo sẵn theo email.
create or replace function public.sinotime_on_signup() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if not exists (select 1 from public.app_users) then
    insert into public.app_users(email, user_id, name, role) values (lower(new.email), new.id, 'Chủ quán', 'owner');
  else
    update public.app_users set user_id = new.id where email = lower(new.email);
  end if;
  return new;
end $$;
drop trigger if exists on_auth_user_created_sinotime on auth.users;
create trigger on_auth_user_created_sinotime after insert on auth.users
  for each row execute function public.sinotime_on_signup();

-- ---------- Bảo mật từng bảng (RLS) ----------
do $$
declare r record;
begin
  for r in select * from (values ('settings','settings'),('shifts','shifts'),('employees','emps'),
                                 ('attendance','att'),('advances','adv')) as v(t,p) loop
    execute format('alter table public.%I enable row level security', r.t);
    execute format('drop policy if exists "member read" on public.%I', r.t);
    execute format('drop policy if exists "perm write" on public.%I', r.t);
    execute format('create policy "member read" on public.%I for select to authenticated using (public.is_member())', r.t);
    execute format('create policy "perm write" on public.%I for all to authenticated using (public.can(%L)) with check (public.can(%L))', r.t, r.p, r.p);
  end loop;
end $$;

alter table public.app_users enable row level security;
drop policy if exists "member read" on public.app_users;
drop policy if exists "manage members" on public.app_users;
create policy "member read" on public.app_users for select to authenticated using (public.is_member());
-- Chỉ người có quyền "users" được thêm/sửa/xóa tài khoản thường, không đụng tới CHỦ,
-- và chỉ giao được những quyền mình đang có.
create policy "manage members" on public.app_users for all to authenticated
  using (public.can('users') and role = 'member')
  with check (public.can('users') and role = 'member' and perms <@ public.my_perms());

grant select, insert, update, delete on public.app_users, public.settings, public.shifts,
  public.employees, public.attendance, public.advances to authenticated;

insert into public.settings(id) values (1) on conflict (id) do nothing;

-- Nếu đã có tài khoản đăng ký trước khi chạy file này: lấy tài khoản cũ nhất làm CHỦ
insert into public.app_users(email, user_id, name, role)
select lower(email), id, 'Chủ quán', 'owner' from auth.users
where not exists (select 1 from public.app_users) order by created_at limit 1;

-- Tài khoản SĐT / tên đăng nhập không nhận được email xác nhận: đánh dấu đã xác nhận
update auth.users set email_confirmed_at = now()
where email like '%@sino-times.vercel.app' and email_confirmed_at is null;

-- SinoTime 1.2.0: đăng nhập bằng số điện thoại / tên, quyền "Xem lương & báo cáo" (pay).
-- Chạy lại nhiều lần vẫn an toàn.
-- Trước khi tạo tài khoản SĐT/tên: Supabase → Authentication → Sign In / Providers → Email → tắt "Confirm email".

-- Chủ quán có thêm quyền pay để giao được cho người khác
create or replace function public.my_perms() returns text[]
language sql stable security definer set search_path = public as $$
  select case when role = 'owner' then array['pay','att','adv','emps','shifts','settings','users'] else perms end
  from public.app_users where email = public.me_email();
$$;

-- Tài khoản SĐT / tên dùng email nội bộ, không nhận được thư xác nhận: đánh dấu đã xác nhận
update auth.users set email_confirmed_at = now()
where email like '%@sino-times.vercel.app' and email_confirmed_at is null;

-- SinoTime 1.1.0: lương cố định theo tháng cho nhân viên.
-- salary = 0: tính lương theo ca như cũ. salary > 0: thực lãnh = salary − tạm ứng.
-- Chạy lại nhiều lần vẫn an toàn.
alter table public.employees add column if not exists salary bigint not null default 0;

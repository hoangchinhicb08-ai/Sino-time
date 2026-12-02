# SinoTime – App chấm công SINO Coffee

App web cài được như ứng dụng (PWA): chấm công theo ca, ± phút về sớm/tăng ca, tạm ứng, bảng lương, phiếu lương dạng ảnh, xuất Excel, tài khoản và phân quyền.

Phiên bản hiện tại: **1.1.0** (lương cố định theo tháng).
Không cần bước build: đưa thư mục này lên bất kỳ hosting tĩnh nào có HTTPS (Vercel, Netlify, GitHub Pages) là chạy.

## Các tệp

| Tệp | Vai trò |
|---|---|
| `index.html` | Toàn bộ app (giao diện + logic). Hằng `APP_VERSION` ở đầu script là số phiên bản. |
| `supabase/schema.sql` | Tạo bảng dữ liệu và phân quyền trên Supabase. Chạy lại nhiều lần vẫn an toàn. |
| `manifest.webmanifest`, `sw.js`, `icon-*.png`, `logo.png` | Phần cài đặt PWA. |

## Cài đặt cho quán mới

1. Trên GitHub: **Use this template** → tạo repo riêng.
2. Vercel → **Add New Project** → chọn repo vừa tạo → Framework: **Other** → Deploy.
3. Supabase → tạo project → **SQL Editor** → dán toàn bộ `supabase/schema.sql` → **Run**.
   (Hoặc nhờ Claude có kết nối Supabase: "chạy file supabase/schema.sql vào dự án SinoTime".)
4. Mở app → **Quản trị → Kết nối Supabase** → dán **Project URL** và **Publishable key**
   (Supabase → Project Settings → API Keys). Không dùng secret key.
5. Bấm **Tạo tài khoản** → tài khoản đầu tiên là **Chủ quán** (toàn quyền).
6. **Quản trị → Kết nối Supabase → Sao chép link kết nối** để gửi cho các máy khác. Mở link là app tự kết nối, chỉ cần đăng nhập.

Khi chưa kết nối Supabase, app vẫn chạy với dữ liệu lưu trên chính thiết bị đó (có dữ liệu mẫu để xem thử).

## Lương cố định theo tháng

Quản trị → Nhân viên → Sửa → nhập **Lương cố định/tháng**. Người có ô này: thực lãnh = lương tháng − tạm ứng (ngày nghỉ chỉ ghi nhận, không trừ lương). Để trống thì tính theo ca như cũ.
Quán đã cài từ bản 1.0.x cần chạy `supabase/migrations/002_luong_co_dinh.sql` trong SQL Editor **trước khi** cập nhật app.

## Tài khoản và phân quyền

- Chủ quán vào **Quản trị → Tài khoản → Thêm tài khoản**: nhập tên, email, mật khẩu ban đầu và tick các phần được phép thao tác.
- Các quyền: Chấm công, Tạm ứng, Nhân viên, Ca làm & đơn giá, Cài đặt & dữ liệu, Tài khoản & phân quyền.
- Mọi tài khoản đều **xem** được toàn bộ số liệu. Phần không được tick thì chỉ xem, các nút sửa bị khóa.
- Người được giao quyền "Tài khoản & phân quyền" tạo được tài khoản khác nhưng chỉ giao được những quyền mình đang có, và không sửa được tài khoản Chủ quán.
- Quyền được kiểm tra ở cả app lẫn máy chủ Supabase (Row Level Security), nên không thể vượt quyền bằng cách sửa mã trên trình duyệt.
- Nếu Supabase đang bật "Confirm email" (mặc định), người mới phải bấm link xác nhận trong email trước khi đăng nhập.
  Muốn đăng nhập ngay: Supabase → Authentication → Sign In / Providers → Email → tắt **Confirm email**.
- Nếu giữ Confirm email: Supabase → Authentication → **URL Configuration** → đặt **Site URL** = link Vercel của quán và thêm `https://<link>/**` vào **Redirect URLs**.
  Không thì link xác nhận trong email sẽ mở `localhost` và báo không kết nối được máy chủ.

## Bảo trì và nâng cấp sau bàn giao

**Cách khuyến nghị:** khách giữ toàn quyền repo GitHub, Vercel và Supabase của mình, và mời người bảo trì làm cộng tác viên.

1. Khách mời người bảo trì vào repo GitHub: Settings → Collaborators → Add people.
2. Người bảo trì sửa `index.html`, tăng `APP_VERSION`, đổi tên bộ nhớ đệm trong `sw.js` (`sinotime-vN` → `sinotime-vN+1`) để máy đã cài app nhận bản mới, rồi đẩy lên nhánh `main`.
3. Vercel tự triển khai mỗi lần nhánh `main` thay đổi. Muốn xem trước: đẩy lên nhánh khác, Vercel tạo link xem thử riêng; thấy ổn mới gộp vào `main`.
4. Khi cần đổi cấu trúc dữ liệu: thêm tệp mới trong `supabase/migrations/` theo số thứ tự (ví dụ `002_them_cot_ghi_chu.sql`), viết sao cho chạy lại vẫn an toàn (`if not exists`), rồi khách (hoặc Claude có kết nối Supabase của khách) chạy tệp đó trong SQL Editor. Không sửa trực tiếp dữ liệu cũ.
5. Trước mỗi lần nâng cấp lớn: **Quản trị → Dữ liệu → Xuất bản sao lưu (.json)**.

Nếu khách dùng nhiều quán từ cùng mẫu này, người bảo trì sửa ở repo gốc rồi áp dụng sang từng repo của khách theo các bước trên.

Powered By Hải Đăng

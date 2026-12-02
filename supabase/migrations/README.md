# Thay đổi cấu trúc dữ liệu

`../schema.sql` là bản đầy đủ cho quán mới (phiên bản 1).
Mỗi lần nâng cấp cần đổi bảng, thêm một tệp ở đây theo số thứ tự: `002_...sql`, `003_...sql`.
Viết sao cho chạy lại vẫn an toàn (`add column if not exists`, `create ... if not exists`), và cập nhật luôn `../schema.sql` để quán mới cài một lần là đủ.

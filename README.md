# Web quản lí công việc

App quản lí sản phẩm KOC, đơn custom phím và đơn order: https://anhvu2608.github.io/quan-li-cong-viec/

- `index.html`: toàn bộ giao diện và xử lí.
- `config.js`: địa chỉ Supabase và khoá công khai. Không đưa khoá bí mật (`service_role`, `sb_secret`) vào đây.
- `sw.js`: giúp app cài được. Tăng số ở dòng `VER` mỗi lần cập nhật.
- `supabase/`: các file SQL tạo bảng, chạy theo thứ tự khi cần dựng lại từ đầu.

Dữ liệu nằm ở Supabase, không nằm trong kho này. GitHub Pages tự đăng bản mới từ nhánh `main`.

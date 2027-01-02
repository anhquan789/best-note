# Q296: việc sinh từ khối khi khối hay ghi chú không còn

| Trường hợp | Trước | Sau |
|---|---|---|
| Xóa khối trong ghi chú | việc còn, vẫn nhắc; tên bị khóa "lấy từ ghi chú" | việc còn; bảng sửa nói dòng đó không còn, đổi được tên, vẫn mở được ghi chú |
| Ghi chú vào thùng rác | việc vẫn hiện và vẫn nhắc | ẩn và không nhắc (dữ liệu giữ nguyên); khôi phục thì hiện lại |
| Ghi chú xóa hẳn | việc còn; "Mở ghi chú" dẫn tới trang lỗi | việc còn; không có nút mở, đổi được tên, nói ghi chú không còn trên máy này |

Không xóa việc nào của người dùng.

Ghi chú "không có trên máy" không chắc đã bị xóa hẳn (ghi chú khóa không đồng bộ), nên việc vẫn hiện và liên kết được giữ. Nếu ghi chú đó về sau xuất hiện, tên việc lấy lại theo khối.

Chuỗi mới chờ chủ dự án duyệt (vi/en/ja): `dayTaskNoteGone`, `dayTaskBlockGone`. Lời nhắc chưa thử trên máy thật.

| Sáng | Tối |
|---|---|
| ![](screenshots/ghi-chu-khong-con-sang.png) | ![](screenshots/ghi-chu-khong-con-toi.png) |

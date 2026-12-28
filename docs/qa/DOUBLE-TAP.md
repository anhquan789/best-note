# Bấm hai lần khi kho chậm (Q392)

Bài kiểm: `app/test/release/double_tap_test.dart` (vi/en/ja, khoảng 14 giây mỗi ngôn ngữ). Bản phát hành, DB SQLite thật trên đĩa nhưng **mọi lệnh ghi chờ thêm 120 ms** (`QueryInterceptor`), nên lần bấm thứ nhất chưa xong khi lần hai tới (cách nhau một khung hình, bấm đúng chỗ đó dù nút đã biến mất). Kiểm bằng **dữ liệu cuối cùng** (số thư mục, thẻ, ghi chú, sự kiện, lần chia sẻ), không bằng trạng thái nút.

| Việc | Bấm hai lần | Kết quả |
|---|---|---|
| Tạo thư mục | Lưu | một thư mục, đạt |
| Tạo thẻ | Tạo thẻ | một thẻ, đạt |
| Tạo ghi chú | Tạo ghi chú; Ghi chú trống | mỗi bước mở một màn (lùi một lần về đúng màn trước), đạt |
| Quay lại ở trình soạn | Quay lại | không văng ra ngoài vùng Ghi chú, một ghi chú, đạt |
| Khôi phục từ thùng rác | Khôi phục | một bản ghi, thùng rác trống, đạt |
| Xóa vĩnh viễn | xác nhận | xóa một lần, không ngoại lệ, đạt |
| Tạo tệp xuất | Tạo tệp xuất | không ngoại lệ, đạt |
| Chia sẻ tệp xuất | Chia sẻ | **lỗi**: chia sẻ hai lần; sửa ở #818 (`fix/export-share-once`, test đỏ trước) |
| Tạo sự kiện (bảng nhanh) | Lưu | một sự kiện, đạt |

Nhánh này đã gộp bản sửa #818 nên bài xanh; **thứ tự gộp: #818 rồi PR này**. Đã thử: không có bản sửa thì bước Chia sẻ đỏ (hai lần chia sẻ).

Một chi tiết: bấm hai lần nút mở hộp xác nhận (ví dụ "Xóa vĩnh viễn" ở thùng rác) thì lần hai rơi vào nền mờ và đóng hộp; đó là hành vi mong muốn nên bài chỉ bấm nút mở một lần, rồi bấm đôi nút xác nhận.

## Chưa kiểm (ghi rõ, không khẳng định)
- Việc ở không gian chung cần máy chủ: **mời, tham gia, đổi vai, rời, xóa thành viên**. Cần bộ chạy `FakeCloud` (Q382/Q386) trộn với kho chậm; chưa làm trong PR này.
- **Nhập** dữ liệu (cần tệp từ bộ chọn của hệ điều hành), **gửi** (đồng bộ lên máy chủ), tạo việc, tạo ghi chú nhanh, lưu ghi chú ở trình soạn (đã có bài tự lưu riêng).
- Nút "Quay lại" ở các màn con khác ngoài trình soạn.

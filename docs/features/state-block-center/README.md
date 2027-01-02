# Khối trạng thái nằm giữa màn (Q246)

**Lỗi:** ở Tìm kiếm khi không có kết quả, khối biểu tượng và chữ lệch về bên trái nếu chữ ngắn hơn bề ngang màn
(khối chỉ rộng bằng chữ, còn cột cha căn trái).

**Sửa:** `StateBlock` chiếm hết bề ngang được cho và cao đúng bằng nội dung, nên luôn nằm giữa. Sửa một chỗ cho mọi màn.

**Đã rà:** không nơi nào đặt `StateBlock` trong `Row`, `Stack` hay vùng cuộn ngang. Chỉ hai ảnh golden đổi (Tìm kiếm không có kết quả, sáng và tối).

**Kiểm:** `app/test/search/search_page_test.dart` (Q246): tâm biểu tượng và chữ trùng tâm màn 402 px, tab Ghi chú và Sự kiện, cỡ chữ 100% và 200%.

| Sáng | Tối |
| --- | --- |
| ![Sáng](screenshots/khong-co-ket-qua-sang.png) | ![Tối](screenshots/khong-co-ket-qua-toi.png) |

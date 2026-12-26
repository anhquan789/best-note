# "Chế độ một tay" không có tác dụng (Q256)

**Kiểm trước:** thanh công cụ soạn thảo vốn đã ở đáy màn; lựa chọn "một tay" chỉ màn Vùng với tới đọc, không đổi gì ở trình soạn.

**Sửa:**
- Bỏ gợi ý "đưa thanh công cụ xuống dưới" và nút "Áp dụng tất cả gợi ý"; tiêu đề mục 3 còn "Kết quả".
- "Thanh công cụ" trong kết quả đo nay tính ở đáy màn (trước vẽ ở đỉnh nên báo "khó với" sai).
- Dòng "Chế độ một tay" ẩn khỏi "Phạm vi cài đặt"; giá trị đã lưu vẫn đọc được trong nhật ký và bị xóa khi "Dùng mặc định".

**Chủ dự án quyết nếu muốn khác:** prototype hiểu "một tay" là dời thanh tiêu đề của mọi màn xuống đáy (`base.css`, `data-onehand`). Việc đó là tính năng mới, chưa làm.

**Kiểm:** `app/test/settings_reach/reach_one_hand_test.dart`.

| Sáng | Tối |
| --- | --- |
| ![](screenshots/ket-qua-sang.png) | ![](screenshots/ket-qua-toi.png) |

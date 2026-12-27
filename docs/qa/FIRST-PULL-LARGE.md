# Kéo lần đầu một không gian lớn (Q362)

Máy mới, DB trống, kéo 40 thư mục, 60 thẻ, 10.000 ghi chú, 20.000 sự kiện từ kho giả đã sắp sẵn (30.100 tài liệu). Đo trên máy Linux 4 nhân, DB trong bộ nhớ, không có mạng.

| | Trước | Sau |
|---|---|---|
| Tổng thời gian | 19,7 giây | 2,0 giây |
| Lượt gọi DB | 200.666 | 1.366 |
| Khoảng dài nhất cho một trang 200 tài liệu | 451 ms | 109 ms |
| Lượt đọc tài liệu | 30.100 | 30.100 |

Số lượt đọc bằng số tài liệu: gói Spark cho 50.000 mỗi ngày cho cả project, nên một máy mới kéo không gian cỡ này dùng khoảng 60%. Thời gian thật sẽ lâu hơn nhiều vì mạng (151 lượt hỏi trang nối tiếp nhau).

## Cách làm
- Tài liệu hoàn toàn mới của một trang (ghi chú, sự kiện, việc, tờ họp) được ghi theo lô; đã có, đang chờ gửi, đã xóa, hỏng hay trùng mã với không gian khác thì đi đường từng mục như cũ. Mỗi trang vẫn một giao dịch cùng con trỏ.
- Đứt giữa chừng thì lần sau đi tiếp từ con trỏ (đã có từ trước, nay có test).
- Trong lúc kéo, danh sách đọc lại ở các mốc tăng gấp đôi, nên dùng được phần đã về. Dòng "đang tải lần đầu" ở màn đồng bộ đã có từ trước.

## Chưa làm, chưa đo
- Chưa chạy với emulator hay Firestore thật, chưa đo trên điện thoại.
- Chưa đo chi phí đọc lại danh sách ở mỗi mốc trên màn thật.
- Đường nhanh chỉ áp dụng cho không gian cá nhân ở phần báo danh sách đọc lại; không gian chung vẫn đọc lại sau khi kéo xong.

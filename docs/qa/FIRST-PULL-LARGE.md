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

## Không gian chung (Q365)
- Cũng hiện dần trong lúc kéo; đang mở một không gian chung thì nó được kéo trước không gian cá nhân và các nơi khác.
- Tự rời giữa lúc kéo: lượt kéo kiểm trong giao dịch ghi mỗi trang xem dữ liệu máy của nơi đó đã bị xóa chưa, đã xóa thì bỏ, nên không ghi ngược lại.
- Bị gỡ giữa lúc kéo: Rules từ chối trang sau, app đọc lại danh sách không gian và xác nhận không còn là thành viên rồi xóa ngay trong lượt đó. Bị từ chối mà danh sách vẫn còn không gian (Rules hỏng, phiên hết hạn) thì giữ nguyên dữ liệu.

## Chưa làm, chưa đo
- Chưa chạy với emulator hay Firestore thật, chưa đo trên điện thoại.
- Chưa đo chi phí đọc lại danh sách ở mỗi mốc trên màn thật.

# Đồng bộ sau một lượt nhập lớn (Q357)

Test: `app/test/data/sync/sync_after_large_import_test.dart`. Dùng cổng đẩy thật trên kho giả trong bộ nhớ, không gọi Firestore.

## Bài chính
10.000 ghi chú, 10.000 sự kiện, 10.000 tờ họp, 700 việc (30.704 thao tác): đứt mạng ở một phần ba, chạy tiếp, cứ 997 lượt gửi lại mất một phản hồi sau khi máy chủ đã ghi. Gửi hết, mỗi thao tác tới máy chủ, không trùng, máy khác kéo về giống hệt. Phần cục bộ mất khoảng 21 giây, bộ nhớ tiến trình tăng khoảng 36 MB (đo trên máy Linux 4 nhân, kho giả nằm cùng tiến trình nên có cả dữ liệu "máy chủ").

## Lỗi tìm ra và đã sửa
- Lần sửa mới của người dùng chờ sau hơn 2.000 thao tác: chỉ thao tác tạo ghi chú của lô nhường chỗ, sự kiện, việc, tờ họp thì không.
- Ba màn đọc hàng đợi (Trạng thái đồng bộ, Đang chờ, Lịch ngoại tuyến) đọc cả hàng sau mỗi đợt đẩy: khoảng 0,45 giây mỗi lần ở 30.000 thao tác. Nay đọc 200 thao tác đầu (kèm 200 thao tác sự kiện đầu), khoảng 15 ms, và ghi "còn N thay đổi nữa". Màn Lịch ngoại tuyến vì vậy chỉ liệt kê tối đa 200 sự kiện chờ (cộng những sự kiện nằm trong 200 thao tác đầu) và chưa ghi số sự kiện còn lại.

Bộ máy đẩy mỗi đợt chỉ đọc 50 thao tác (khoảng 45 ms tìm trên 30.000).

## Số lượt ghi và hạn mức Firestore (ước tính từ mã, chưa đo trên Firestore thật)
Mỗi thao tác là một tài liệu được ghi. Ghi chú, sự kiện, việc đọc tài liệu đó một lần trong giao dịch; Rules còn đọc tài liệu thành viên để kiểm quyền, lượt đọc này cũng bị tính.

| Việc | Lượt ghi | Lượt đọc (ước) | Hạn mức Spark mỗi ngày, cho CẢ project |
|---|---|---|---|
| Gửi 10.000 ghi chú + 10.000 sự kiện + 10.000 tờ họp | khoảng 30.000 | 20.000 đến 60.000 | 20.000 ghi, 50.000 đọc |
| Máy thứ hai kéo về lần đầu | 0 | khoảng 30.000 | 50.000 đọc |

**Một lượt nhập cỡ này không gửi hết trong một ngày trên gói miễn phí**, và ăn hết hạn mức ghi của mọi người dùng chung project trong ngày đó. Hết hạn mức thì Firestore trả `resource-exhausted`, app coi là lỗi tạm và thử lại (không thao tác nào bị đánh "bị từ chối"), nên hàng đợi tự gửi tiếp vào ngày sau. Số hạn mức lấy theo `docs/SYNC-DESIGN.md`; chủ dự án cần xác minh trên Console.

## Chưa làm
- Chưa chạy với emulator (Rules thật) hay Firestore thật.
- Chưa giới hạn tốc độ gửi để chừa hạn mức cho người khác, và chưa báo trước khi nhập rằng đồng bộ sẽ mất nhiều ngày. Cần chủ dự án quyết.

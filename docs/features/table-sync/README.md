# Đồng bộ ghi chú có bảng (Q273)

## Lỗi
Ô của bảng được gửi lên dạng mảng lồng mảng (`cells: [["a","b"]]`). Firestore không nhận mảng nằm trực tiếp trong mảng
(`400 INVALID_ARGUMENT: Cannot convert an array value in an array value`, đã xác nhận bằng emulator).
Lỗi này không được nhận diện nên bộ đồng bộ thử lại mãi và dừng cả lượt, kéo theo mọi thao tác khác.

## Sửa
- Ở ranh giới gateway (`FirestoreRemoteGateway`), `cells` được đổi thành chuỗi JSON. Thao tác đã xếp trong outbox trước bản sửa cũng đẩy được.
- `tableCellsFromJson` đọc được cả mảng lẫn chuỗi JSON (pull, xung đột, gộp); dữ liệu hỏng về bảng 1 × 1 trống.
- `invalid-argument` từ máy chủ thành `DocInvalid` → thao tác vào mục bị từ chối (`invalid_data`), không chặn thao tác khác.
- Kho giả (`InMemoryDocStore`) từ chối mảng lồng như Firestore, để test bắt được loại lỗi này.

## Quét payload khác
Sự kiện, việc (mảng phẳng), thẻ, thư mục, thứ tự thư mục, bình luận, liên kết sự kiện – ghi chú và mẫu (khối là bản đồ) không có mảng lồng.
Kho giả giờ từ chối mảng lồng nên toàn bộ test gateway/đồng bộ kiểm luôn điều này.

## Giao diện
Màn "Thay đổi bị từ chối" có thêm một câu cho mã `invalid_data` (chuỗi mới `syncRejReasonInvalidData`, chờ chủ dự án duyệt).
Bố cục không đổi nên không có ảnh chụp.

## Triển khai
Không cần deploy Rules hay Functions.

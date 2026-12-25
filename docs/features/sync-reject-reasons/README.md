# Lý do từ chối đồng bộ bằng câu dễ hiểu

> Nhánh: `fix/sync-reject-reasons` · Ngày: 2026-12-25 · Q205

Màn "Thay đổi bị từ chối" trước đây hiện mã thô (`permission_denied`, `note_locked`…). Nay mỗi mã của cổng đẩy có một câu kèm việc nên làm (vi/en/ja); mã lạ dùng câu chung. Mã gốc chỉ còn ở dòng "Chi tiết kỹ thuật" (chép được).

![Ghi chú khóa (sáng)](screenshots/rejected-locked-light.png)
![Ghi chú khóa (tối)](screenshots/rejected-locked-dark.png)

Thêm mã mới ở `firestore_remote_gateway.dart` mà chưa viết câu thì `app/test/sync/reject_reason_test.dart` đỏ (test quét mã nguồn).

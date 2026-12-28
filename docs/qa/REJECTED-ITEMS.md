# Mục bị từ chối: loại × lý do × nút (Q396)

Màn "Thay đổi bị từ chối". Bài kiểm: `app/test/sync/rejected_matrix_test.dart` (mỗi ô mở trên màn thật, kho và bộ xử lý thật, rồi bấm từng nút).

## Nút theo loại (giống nhau ở mọi lý do, trừ "Thử lại" bên dưới)

| Loại | Giữ bản của tôi / Lưu vào không gian cá nhân | Sao chép | Bỏ |
| --- | --- | --- | --- |
| Ghi chú | có (ghi chú mới đủ tiêu đề, các khối) | tiêu đề, các khối | có |
| Sự kiện | không | tiêu đề, ngày giờ, địa điểm | có |
| Việc | không | tiêu đề, ngày hạn | có |
| Thẻ, thư mục | không | tên | có |
| Mẫu | không | tên, mô tả, chữ trong khối | có |
| Liên kết sự kiện–ghi chú | không | **ẩn** (không có chữ) | có |
| Bình luận | không | lời đã viết | có |

Lệnh xóa bị từ chối không mang chữ nào nên cũng ẩn "Sao chép". Không mục nào hết nút: "Bỏ" luôn có.

"Bỏ" chỉ bỏ thay đổi của người dùng: bản trên máy chủ được đọc lại ở lượt đồng bộ kế tiếp.

Nội dung sự kiện, việc, mẫu trong cột "Sao chép" và việc đọc lại bản máy chủ sau "Bỏ" được kiểm ở `rejected_copy_content_test.dart` và `discard_rejected_test.dart` (hai PR `fix/` riêng của Q396).

## Lý do cổng đẩy trả về

| Lý do | Loại gặp được | Ghi chú: bản giữ lại có gửi được không |
| --- | --- | --- |
| Đã xóa hẳn (`*_purged`) | ghi chú, sự kiện, việc | được (mã mới) |
| Không tìm thấy (`*_not_found`) | ghi chú, sự kiện, việc | được (mã mới) |
| Quá lớn (`*_too_large`) | mọi loại có nội dung | ghi chú mới vẫn quá lớn: phải tách; sửa ngắn lại thì lần sửa đó gộp vào mục và gửi lại (Q326) |
| Bị từ chối quyền (`permission_denied`) | mọi loại | ở không gian chung mất quyền sửa: lưu vào không gian cá nhân (được) |
| Dữ liệu hỏng (`bad_payload`, `invalid_data`) | mọi loại | ghi chú mới dựng lại từ nội dung trên máy |

## Thử lại (Q401)

| Lý do | Nút "Thử lại" |
| --- | --- |
| `permission_denied`, `invalid_data`, `bad_payload`, `unsupported_entity`, `unexpected_error`, lý do lạ | **có** (nguyên nhân có thể đã hết: được cấp lại quyền, đã cập nhật app) |
| `*_purged`, `*_not_found`, `*_too_large`, `note_locked` | **không** (gửi lại chắc chắn hỏng) |

Bấm thì mục quay về hàng đợi và được gửi cùng các lần sửa sau, đúng thứ tự; bấm hai lần không gửi đôi. Vẫn bị từ chối thì mục hiện lại ở trung tâm đồng bộ với lý do mới. Kiểm ở `rejected_retry_test.dart` và cột "Thử lại" của ma trận.

"Quá lớn" không có nút: sửa ngắn lại thì lần sửa đó gộp vào mục và tự gửi lại (Q326).

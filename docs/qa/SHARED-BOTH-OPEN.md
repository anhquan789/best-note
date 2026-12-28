# Hai app cùng mở ở không gian chung (Q386)

Bài kiểm: `app/test/release/shared_both_open_test.dart` (vi/en/ja, khoảng 15 giây mỗi ngôn ngữ). Máy của Bình là app thật (`ProviderContainer` + màn hình thật), mở sẵn ở không gian "Team" trên màn sửa ghi chú. Máy của Lan là lệnh thẳng lên máy chủ giả (`FakeCloud.as(...)`, cùng luật quyền như máy chủ thật: chỉ chủ/quản trị/người sửa ghi được, bên mất mạng bị `DocUnavailable`).

## Các tình huống
| # | Lan làm (máy kia) | Bình phải thấy (app đang mở) |
|---|---|---|
| S1 | Hạ Bình xuống chỉ xem lúc Bình đang gõ | Vai đổi, màn sửa khóa và báo chỉ xem; chữ đang gõ còn trên máy, máy chủ không nhận, thay đổi bị từ chối được giữ và hiện thẻ "bị từ chối"; không ngoại lệ |
| S2 | Nâng Bình lại làm người sửa, rồi chuyển quyền chủ cho Bình; Bình chuyển lại | Vai theo từng bước (sửa → chủ sở hữu → quản trị viên); máy chủ ghi đúng `ownerUid` |
| S3 | Gỡ Bình lúc Bình đang gõ dở ở màn sửa | Có thông báo, về không gian cá nhân, màn sửa không kẹt; "Giữ thành ghi chú mới" giữ được chữ thành ghi chú ở không gian cá nhân |
| S4 | Đặt lịch xóa không gian rồi máy chủ dọn xong (khi Bình đang mở) | Chờ xóa: vẫn ở đó, không ngoại lệ; xóa hẳn: có thông báo, về cá nhân, không kẹt |

## Lỗi tìm ra (mỗi lỗi một PR, test đỏ trước)
- **Vai không theo máy chủ khi app đang mở** (S1, S2): người bị hạ vai vẫn thấy ô sửa; người được chuyển quyền chủ không thấy mục của chủ. Sửa ở PR `fix/live-role` (anhquan789/best-note#798). Đã thử phá: bỏ dòng gọi làm mới vai thì S1 đỏ.
- **"Giữ thành ghi chú mới" sau khi bị gỡ luôn báo "Chưa làm được"** (S3): rời màn là mất chữ. Sửa ở PR `fix/keep-text-after-removal` (anhquan789/best-note#799).
Nhánh này gồm cả hai bản sửa (đã gộp) nên bài xanh; thứ tự gộp: #798, #799, rồi PR này.

## Hạn chế / chưa làm
- Vai chỉ đổi ở lượt đồng bộ kế tiếp, không tức thời (cần `watch` dòng thành viên; kết nối thường trực, chờ chủ dự án quyết).
- Máy kia (Lan) chỉ là lệnh lên máy chủ giả, không có app thứ hai chạy đầy đủ.
- `meeting_mode_page` có `_keepAsNew` riêng, chưa kiểm cùng lỗi.
- Dòng chữ thông báo "Bạn không còn ở …" có hai bản (kèm hoặc không kèm số thay đổi chưa gửi): chữ đang gõ có thể bị tính là "chưa gửi" dù vẫn giữ được bằng nút "Giữ thành ghi chú mới"; câu "không được lưu" lúc đó dễ gây hiểu lầm (chờ chủ dự án xem).

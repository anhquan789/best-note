# Không còn quyền sửa: giữ bản của mình ở không gian cá nhân

> Nhánh: `feat/keep-rejected-personal` · Ngày: 2026-12-25 · Q207 (nối tiếp Q205)

## Mục tiêu
Người bị hạ xuống vai xem (hoặc bình luận) giữ được chữ đã gõ mà không phải chép tay.

## Cách hoạt động
- Ở "Thay đổi bị từ chối" của không gian chung, khi không có quyền sửa, nút là **"Lưu vào không gian cá nhân"** (người sửa vẫn thấy "Giữ bản của tôi" như cũ).
- Ghi chú mới ở không gian cá nhân, đồng bộ lên tài khoản của mình; tệp đính kèm đi theo (tệp trên máy giữ nguyên); thẻ và thư mục của nhóm không mang sang.
- Ghi bản cá nhân trước, gỡ bản chung sau: đứt giữa chừng thì cùng lắm thành hai bản.
- Ghi chú đã có trên máy chủ được xếp kéo lại, nên người xem vẫn đọc được bản của nhóm.
- "Mở ghi chú mới" chuyển sang không gian cá nhân rồi mở.

## Ảnh chụp
![Người xem (sáng)](screenshots/rejected-viewer-light.png)
![Người xem (tối)](screenshots/rejected-viewer-dark.png)

## Kiểm thử
`app/test/sync/keep_rejected_personal_test.dart`.

## Ghi chú
Luồng cũ "Giữ bản của tôi" (người còn quyền sửa) **gỡ tệp đính kèm** của ghi chú cũ, không chuyển sang bản mới. Q207 không đổi luồng đó.

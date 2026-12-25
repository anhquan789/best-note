# Viên đồng bộ nói đúng trạng thái

> Nhánh: `fix/notes-sync-pill-truth` · Ngày: 2026-12-25 · Issue #626

## Mục tiêu
Không ghi "Đã đồng bộ" khi ghi chú thật ra chỉ nằm trên máy.

## Cách hoạt động
Viên ở màn Ghi chú, theo thứ tự:

| Tình trạng | Chữ |
| --- | --- |
| Đồng bộ chưa chạy được (tắt, chưa đăng nhập thật, chưa đồng ý, không có máy chủ) | Chỉ trên máy này |
| Có xung đột hoặc bị từ chối (kể cả không gian chung) | Có thay đổi cần xem |
| Ngoại tuyến | Ngoại tuyến, kèm số đang chờ nếu có |
| Đang chạy / lỗi / còn chờ gửi | Đang đồng bộ / Lỗi đồng bộ / {n} thay đổi chờ gửi |
| Chưa thành công lần nào | Chưa đồng bộ lần nào |
| Còn lại | Đã đồng bộ |

- Chạm viên mở Trung tâm đồng bộ.
- Lịch ngoại tuyến và "Thay đổi chưa đồng bộ" cũng không còn khẳng định đã đồng bộ khi chưa bật.
- Không thêm câu chữ mới.

## Ảnh chụp
![Ghi chú (sáng)](screenshots/notes_local_only_light.png)
![Ghi chú (tối)](screenshots/notes_local_only_dark.png)
![300 px (sáng)](screenshots/notes_300_light.png)
![300 px (tối)](screenshots/notes_300_dark.png)
![Lịch ngoại tuyến](screenshots/calendar_offline.png)
![Hàng đợi](screenshots/pending.png)

## Kiểm thử
`app/test/notes/sync_truth_test.dart`: từng trạng thái × vi/en/ja, chạm mở trung tâm, 300 px và 200%.

## Ghi chú / việc còn lại
Hình minh họa ở màn giới thiệu và chào mừng vẫn có chữ "Đã đồng bộ" (tranh mẫu, không phải trạng thái thật), chờ chủ dự án quyết.

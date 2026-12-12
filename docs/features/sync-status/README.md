# Trạng thái đồng bộ (lối vào từ Cài đặt)

> Nhánh: `feat/sync-status` · Ngày: 2026-12-04 · PR: sẽ ghi sau khi mở

## Mục tiêu
Từ Cài đặt, người dùng mở được "Trung tâm đồng bộ" (hàng đợi chưa gửi, xung đột, thay đổi bị từ chối) thay vì gặp thông báo "Màn này sẽ có ở bước sau".

## Cách hoạt động
- Cài đặt › Dữ liệu và ngoại tuyến › **Trạng thái đồng bộ** (cũng tìm được bằng "trang thai dong bo") mở `/notes/sync`, màn `SyncStatusPage` đã có sẵn (cùng đích với liên kết trong màn "Đồng bộ và tiết kiệm dữ liệu").
- Không thêm màn hay dữ liệu mới: chỉ gán `route` cho mục catalog `sync-status`.

## Ảnh chụp
Màn đích khi không có thay đổi chờ.

![Trung tâm đồng bộ (sáng)](screenshots/light.png)
![Trung tâm đồng bộ (tối)](screenshots/dark.png)

## Kiểm thử
- `app/test/settings/sync_status_entry_test.dart`: mục `sync-status` có route `/notes/sync`; tìm "trang thai dong bo" rồi chạm kết quả thì mở đích, không còn thông báo "sẽ có ở bước sau".

## Ghi chú / việc còn lại
- Dòng "Mọi thay đổi đã lên máy chủ" của màn đích hiện luôn đúng giả định có máy chủ; khi chưa nối Firebase thật cần xem lại lời (ngoài phạm vi PR này, màn có từ trước).
- Còn mục "Dung lượng trên máy" và "Tải sẵn để dùng ngoại tuyến" chưa có màn.

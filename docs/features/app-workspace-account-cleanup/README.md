# Xóa tài khoản khi có không gian chung, và đồng bộ bị từ chối (lát A3, phần 2)

> Nhánh: `feat/app-workspace-account-cleanup` · Ngày: 2026-12-24 · PR: Q187 (phần 2/2) · Phụ thuộc: Q186 (`leaveAllWorkspaces`), phần 1 (#543)

## Mục tiêu
Xóa tài khoản không để lại hồ sơ trong không gian chung; thay đổi bị máy chủ từ chối ở không gian chung không bị giấu.

## Cách hoạt động
- **Xóa tài khoản:** gọi `leaveAllWorkspaces` trước mọi bước khác. Bị từ chối (còn làm chủ, đăng nhập đã cũ, mất mạng) thì chưa xóa gì.
- Chỉ gọi khi `memberships` có không gian chung, nên người không dùng không gian chung vẫn xóa được tài khoản khi Functions chưa deploy.
- Chạy tiếp lần xóa dở không gọi lại hàm (bước này đã xong trước khi đặt dấu).
- **Báo trước** trên màn xác nhận: không gian còn làm chủ (phải chuyển quyền hoặc xóa), không gian đang chờ xóa (sau đó không ai hoàn tác được).
- **Trung tâm đồng bộ:** số "bị từ chối" gồm cả không gian chung; khi còn thì tiêu đề là "Cần xem", không phải "Đã đồng bộ".

## Ảnh chụp
Ảnh golden do test sinh ra.

![Xác nhận xóa (sáng)](screenshots/delete-shared-light-golden.png)
![Xác nhận xóa (tối)](screenshots/delete-shared-dark-golden.png)
![Đồng bộ (sáng)](screenshots/sync-rejected-light-golden.png)
![Đồng bộ (tối)](screenshots/sync-rejected-dark-golden.png)

## Kiểm thử
- `test/data/sync/account_leave_shared_test.dart`, `test/auth/delete_account_shared_test.dart`
- `test/data/db/outbox_elsewhere_test.dart`, `test/sync/sync_shared_rejected_test.dart`

## Ghi chú / việc còn lại
- Chưa mở được chi tiết thao tác bị từ chối của không gian chung (chỉ đếm); màn chi tiết chỉ đọc không gian đang mở.
- Chưa thử với Functions đã deploy.

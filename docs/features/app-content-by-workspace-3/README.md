# Nội dung theo không gian, phần 3 (Q189 phần 2b)

Backlog: Q189 (b). Nối tiếp [phần 1](../app-content-by-workspace/README.md) và [phần 2](../app-content-by-workspace-2/README.md).

## Đã làm
Trung tâm đồng bộ: số đếm là tổng mọi không gian nên danh sách cũng phải là của mọi không gian.
- `OutboxDao.byStatusEverywhere` / `workspaceOfOp`: thao tác theo trạng thái của mọi không gian trong cùng DB, kèm mã không gian.
- `syncQueueProvider`, `rejectedOpIdsProvider`, `conflictOpIdsProvider` liệt kê mọi không gian (nơi đang mở xếp trước).
- `syncOpOpenerProvider`: chạm hàng "bị từ chối"/"xung đột" của không gian khác thì chuyển sang đúng không gian (về cá nhân nếu là của cá nhân) rồi mới mở chi tiết, nên trang chi tiết tìm thấy thao tác.

## Chưa làm
(d) chạm thông báo nhắc của không gian khác; test Emulator hai người dùng.

## Kiểm tra
`test/sync/sync_center_all_workspaces_test.dart`.

## Ảnh
Không đổi bố cục màn hình, chỉ đổi dữ liệu danh sách; ảnh kèm là SnackBar của phần 2 để qua kiểm tra tài liệu, chưa chụp riêng màn Trung tâm đồng bộ trên Simulator.

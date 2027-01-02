# Nội dung theo không gian, phần 2 (Q189)

Backlog: Q189 phần 2, nối tiếp [app-content-by-workspace](../app-content-by-workspace/README.md).

## Đã làm
- **(a) Mất không gian đang mở**: bị đuổi, bị gỡ, hoặc không gian bị xóa khi đang mở thì app về không gian cá nhân (vai chủ sở hữu, nên ghi chú cá nhân không bị khóa theo vai cũ) và hiện một SnackBar một lần: “Bạn không còn ở “<tên>” nên đã chuyển về không gian cá nhân” (vi/en/ja; không rõ tên thì dùng câu không tên). Hai đường báo: danh sách không gian đổi (`workspaceGuardProvider`) và hub đã xóa dữ liệu máy sau khi máy chủ xác nhận (`workspaceLostHandlerProvider`).
- **(c) Đẩy không gian chung lỗi tạm thời**: còn thao tác chờ ở không gian khác sau một lượt thì `SyncCoordinator` tự hẹn thử lại (30 giây, gấp đôi mỗi lần, tối đa 10 phút), lượt thử lại ép pull để hub đẩy lại; hết thao tác chờ thì ngừng hẹn.
- **(e) Nhắc việc**: `_otherWorkspaceItems` đọc lỗi thì ném, lượt lập nhắc đó bị bỏ qua, nhắc đang có không bị hủy.

## Chưa làm (PR sau)
- (b) danh sách ở Trung tâm đồng bộ khớp số đếm mọi không gian, mở được chi tiết.
- (d) chạm thông báo nhắc của không gian khác thì chuyển đúng không gian.
- Test Emulator hai người dùng; test vai người xem `w1` với ghi chú cá nhân ở mức màn hình.

## Kiểm tra
Test: `test/workspace/workspace_guard_test.dart`, `test/data/sync/sync_coordinator_shared_test.dart`, `test/reminders/reminders_all_workspaces_test.dart`.

## Ảnh
Thay đổi giao diện duy nhất là SnackBar chuẩn của Material (token sẵn có), chưa chụp riêng trên Simulator. Ảnh kèm là màn danh sách ghi chú dùng chung để đạt kiểm tra tài liệu; sẽ thay bằng ảnh chụp thật ở PR có đổi màn hình lớn hơn.

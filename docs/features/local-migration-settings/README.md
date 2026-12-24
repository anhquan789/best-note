# Cài đặt "Dữ liệu trên máy này": đưa vào sau, hoàn tác 7 ngày, tạm dừng khi hạn mức

> Nhánh: `feat/local-migration-settings` · Lát M3 của `docs/MIGRATION-DESIGN.md` (Q183) · Ngày: 2026-12-25

## Làm được gì
- **Màn mới** Cài đặt → Dữ liệu → "Dữ liệu trên máy này" (`/settings/local-data`): số ghi chú, việc, sự kiện còn trên máy; trạng thái (chưa đưa / đã đưa / đang dở); nút **Đưa vào tài khoản** (hoặc **Tiếp tục đưa** khi lượt trước dừng dở) mở lại đúng hộp của lát M2. Chưa đăng nhập thật hoặc không có dữ liệu thì chỉ giải thích.
- **Hoàn tác trong 7 ngày** (có hỏi xác nhận): chỉ gỡ bản ghi do lần đưa tạo ra và bạn **chưa sửa** (revision còn 1; thư mục/thẻ/mẫu còn nguyên tên và không còn ghi chú nào dùng). Bản đã gửi lên máy chủ thì xếp lệnh xóa, bản chưa gửi thì hủy thao tác tạo. Bản đã sửa hoặc còn được dùng được giữ và báo số lượng. DB `local` không bị đụng, hoàn tác xong có thể đưa lại.
- **Dừng/tiếp khi hạn mức**: trước mỗi lô, nếu hàng đợi gửi có từ 400 thao tác chờ trở lên (`outboxBacklogFull`), lượt đưa tạm dừng (`paused`), hộp hiện "Tạm dừng", dữ liệu đã đưa được giữ; mở lại và bấm Tiếp tục thì chạy tiếp không nhân đôi, hoàn tác phủ cả hai lượt. Số 400 là giá trị an toàn so với hạn mức ngày của gói Spark, chưa đo trên người dùng thật.

## Kỹ thuật
- `LocalDataMigrator`: sổ `entity:id` các bản ghi do lượt đưa tạo (lưu bền cùng dấu xử lý, ghi sau mỗi lô), `canUndo()`, `undo()`, `status()`, tham số `pauseWhen`; thêm trạng thái dấu `paused` (vẫn hỏi lại cho đúng tài khoản).
- Hộp M2 tách thành `showLocalMigrationSheet` dùng chung, thêm pha "Tạm dừng". Màn mới `LocalDataPage`; chỉ dùng token, vi/en/ja, chữ 200% đã kiểm.

## Ảnh chụp
Sáng: ![](screenshots/local-data-light.png)
Tối: ![](screenshots/local-data-dark.png)

## Kiểm thử
`test/data/migration/local_migration_m3_test.dart` (logic: hoàn tác đủ nhánh, dừng/tiếp, sổ bền), `test/settings/local_data_page_test.dart` (màn, hộp xác nhận, tạm dừng, chữ 200% ba ngôn ngữ, golden sáng/tối).

## Chưa làm / hạn chế
- Chưa kiểm trên Simulator/máy thật với tài khoản thật; hạn mức thật của máy chủ chưa đo (ngưỡng hàng đợi là xấp xỉ, xem trên).
- Ghi chú có màu hoặc biểu tượng có thể bị tính là "đã sửa" sau khi đồng bộ (lúc đưa có thêm một thao tác cập nhật); đưa lần thứ hai làm mất quyền hoàn tác của lần đầu.
- Đồng bộ tắt hoặc chưa đủ điều kiện thì không dừng vì hàng đợi (bản ghi cứ vào outbox và chờ). Ghi chú có tệp đính kèm thêm sau khi đưa được giữ khi hoàn tác.
- Lệnh xóa của hoàn tác đi qua cùng hàng đợi gửi nên cũng tốn lượt ghi.

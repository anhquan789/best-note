# Hoàn thành công việc ở Lịch và Ghi chú

> Nhánh: `feat/day-done-sync` · Ngày: 2026-12-07 · PR: xem PR của nhánh này

Mã màn hình: `SCR-DAY-DONE` (đánh dấu hoàn thành ở cả Lịch và Ghi chú: mặc định và loading). Hàng đợi Q53, lát 3 của WP-09.

## Mục tiêu
Một công việc, hai nơi: tick ở Việc đến hạn của Lịch hoặc ở khối việc trong Ghi chú đều được, nơi kia cập nhật ngay; có trạng thái đang lưu; lỗi thì hoàn tác và báo; người chỉ xem/bình luận không tick được.

## Cách hoạt động
- **Một nguồn dữ liệu** (đã có từ trước, nay có test hai chiều): `TasksNotifier` là nguồn duy nhất của việc có hạn. Tick ở Lịch → `applyLinkedTasks` đẩy trạng thái xong sang khối việc của ghi chú đang mở; tick ở Ghi chú → `syncFromNote` kéo về việc đã giao từ khối đó. Đã khớp thì không đổi nên không dội lại.
- **Trạng thái đang lưu**: `taskSavingProvider` (tập mã việc đang lưu) do `TasksNotifier` bật/tắt quanh mỗi lần lưu (kể cả khi lỗi). Dòng việc ở Lịch (`TaskLine`) hiện vòng xoay thay dấu tích, bỏ qua chạm lặp và có nhãn "Đang lưu" cho trình đọc màn hình.
- **Lỗi lưu**: cập nhật lạc quan được **hoàn tác** về trạng thái cũ (chỉ khi chưa có thay đổi khác lên việc đó), có thông báo; xung đột thì danh sách về bản mới.
- **Quyền**: chủ sở hữu/quản trị/người chỉnh sửa tick được, **kể cả khi không phải người được giao**; người xem/bình luận bị khóa (ô tích không có hành động chạm, có giải thích) ở cả Lịch và Ghi chú.
- **Màn "Hoàn thành công việc"** (`/calendar/day-done`, mở từ Cài đặt → Hỗ trợ "Thử hoàn thành công việc"): mô phỏng cùng một việc ở Lịch và ở Ghi chú bằng đúng logic thật (`applyTaskToDocument` / `syncTaskFromDocument`), độ trễ lưu để thấy trạng thái loading, "Lần lưu tới sẽ lỗi" (hoàn tác ở cả hai nơi và báo), "Hà tick ở máy khác", "Hoàn tác", lịch sử 4 dòng gần nhất, "Đặt lại công việc"; ngoại tuyến vẫn tick (áp dụng trên máy, đồng bộ sau).

## Ảnh chụp
![Mặc định (sáng)](screenshots/default-light.png)
![Mặc định (tối)](screenshots/default-dark.png)
![Đang lưu (sáng)](screenshots/loading-light.png)
![Đang lưu (tối)](screenshots/loading-dark.png)

## Kiểm thử
- `app/test/day_done/task_saving_test.dart` (viết trước): trạng thái đang lưu theo từng việc, hoàn tác khi lỗi, người xem/bình luận bị chặn và không vào trạng thái lưu, người chỉnh sửa tick được; **hai chiều** Lịch ↔ Ghi chú, bỏ tick, không dội lại.
- `task_line_test.dart`: vòng xoay khi đang lưu, ô tích bị khóa với người xem, nhãn Semantics "Đang lưu", 200% tối không tràn.
- `task_done_page_test.dart`: mặc định, loading ở cả hai phía, lỗi hoàn tác, Hoàn tác/Đặt lại, người xem, "Hà tick ở máy khác", ngoại tuyến.

## Ghi chú / việc còn lại
- Màn "Hoàn thành công việc" là phòng thử mô phỏng; việc tick thật ở Lịch (`TaskLine`) và Ghi chú (trình soạn thảo) dùng cùng nguồn dữ liệu nhưng chưa có hoạt ảnh nháy ở nơi kia. Chưa có lịch sử hoàn thành thật (cần nhật ký phía máy chủ) và chưa xử lý "hai người cùng bấm" bằng gộp ba bên (xem Q55).
- Khi tick ở Ghi chú, khối chỉ hiện trạng thái đang lưu qua nhãn tự lưu chung của trình soạn thảo, chưa có vòng xoay riêng cho từng khối.

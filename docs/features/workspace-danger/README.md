# Không gian làm việc: chuyển quyền, xóa, rời (WP-13 lát 2)

> Nhánh: `feat/workspace-danger` · Ngày: 2026-12-05 · PR: xem PR của nhánh này

## Mục tiêu
Chủ sở hữu chuyển quyền hoặc xóa không gian một cách an toàn (không thể lỡ tay, hoàn tác được); thành viên rời không gian; không bao giờ để không gian không có hoặc có hai chủ sở hữu.

## Cách hoạt động
- **Chọn người nhận** (`/settings/workspace/transfer`): chỉ Chủ sở hữu; liệt kê thành viên khác mình (vai trò mạnh trước). Không có ai khác thì gợi ý mời thành viên.
- **SCR-WS-TRANSFER-CONFIRM** (`/settings/workspace/transfer/confirm?to=<id>`): nêu điều sẽ đổi (người nhận thành Chủ sở hữu, mình thành Quản trị viên, không tự lấy lại được). Xác nhận bằng GIỮ nút 1,5 giây (hoặc giữ Enter/Space); thả sớm thì hủy. Người nhận không còn là thành viên thì báo và cho chọn người khác.
- **SCR-WS-DELETE** (`/settings/workspace/delete`): nêu hậu quả và số thành viên, lối "Chỉ muốn rời? Chuyển quyền". Nút xóa chỉ bật khi gõ ĐÚNG tên (phân biệt hoa thường, bỏ khoảng trắng thừa). Xóa xong hiện "Đã xóa" kèm hạn hoàn tác (7 ngày); "Hoàn tác" đưa không gian trở lại; "Chọn không gian khác" chuyển sang nơi còn lại. Mở lại màn khi đang chờ xóa thì vào thẳng trạng thái "Đã xóa".
- **SCR-WS-LEAVE** (`/settings/workspace/leave`): thành viên thường: nêu hậu quả, chọn xóa dữ liệu đã tải trên máy (mặc định bật), phải tích "Tôi hiểu" mới rời được. Chủ sở hữu chưa rời ngay được: chuyển quyền hoặc xóa; nếu là người duy nhất thì chỉ có xóa.
- Mọi thao tác cần mạng: ngoại tuyến thì nút không hoạt động, ghi rõ chưa có gì thay đổi. Máy chủ lỗi thì giữ nguyên mọi thứ ở máy. Không phải Chủ sở hữu thì báo không có quyền. Lối vào: Cài đặt không gian (ba hàng Chuyển quyền, Xóa, Rời) và danh mục Cài đặt (Rời, Xóa).
- Logic thuần: `data/workspace/danger_policy.dart` (hoàn tác, giữ nút, người nhận, chặn rời); quy tắc sẵn có `data/rules/workspace_rules.dart` được dùng lại. Cổng: `WorkspaceAdminRepository` thêm `transferOwnership`, `leave`, `scheduleDelete`, `undoDelete` (bản giả ở debug; release chưa có cổng nên báo chưa khả dụng).

## Ảnh chụp
![Chọn người nhận (sáng)](screenshots/transfer-light.png)
![Chọn người nhận (tối)](screenshots/transfer-dark.png)
![Xác nhận giữ (sáng)](screenshots/confirm-light.png)
![Xác nhận giữ (tối)](screenshots/confirm-dark.png)
![Xóa (sáng)](screenshots/delete-light.png)
![Xóa (tối)](screenshots/delete-dark.png)
![Rời, chủ sở hữu bị chặn (sáng)](screenshots/leave-light.png)
![Rời, chủ sở hữu bị chặn (tối)](screenshots/leave-dark.png)

## Kiểm thử
- Quy tắc: `app/test/workspace/danger_policy_test.dart` (hoàn tác đúng biên hạn, giữ nút, chặn rời, người nhận).
- Cổng và trạng thái: `workspace_danger_providers_test.dart` (đúng một chủ sở hữu, không rời được khi là chủ cuối, gõ sai tên, hoàn tác sau hạn, ngoại tuyến, máy chủ lỗi, release).
- Màn hình: `workspace_danger_pages_test.dart` (giữ sớm không chuyển, giữ đủ thì chuyển, giữ Enter, mọi trạng thái, 200% chữ và giao diện tối không tràn).

## Ghi chú / việc còn lại
- TODO(M1): Cloud Function thật cho chuyển quyền/xóa/rời, tự xóa thật khi hết hạn hoàn tác, thông báo cho các thành viên khác; xóa dữ liệu đã tải trên máy khi rời (hiện chỉ truyền cờ `wipeLocal` cho cổng).
- Prototype có thống kê "ghi chú / sự kiện" ở màn xóa và hoạt cảnh xóa dữ liệu trên máy khi rời: chưa làm (chỉ hiện số thành viên).
- Ảnh trạng thái "Đã xóa" và ô gõ tên đã điền chưa chụp (cấp test widget).
- Đã sửa một test cũ: `ws_admin_pages_test.dart` (hàng Chuyển quyền không còn báo "sẽ có ở bước sau" mà mở màn mới).

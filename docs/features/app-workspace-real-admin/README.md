# Quản trị không gian chung thật (lát A3 của R3-DESIGN, phần 1)

> Nhánh: `feat/app-workspace-real-admin` · Ngày: 2026-12-24 · PR: Q187 (phần 1/2) · Phụ thuộc: F2, F4 (Functions), A2 (#535)

## Mục tiêu
Người đã đăng nhập thật tạo được không gian chung, thấy các không gian mình thuộc và quản trị thành viên qua Cloud Functions.

## Cách hoạt động
- Khi có dữ liệu thật **và** tài khoản đăng nhập thật **và** Firebase: bảng chuyển không gian gồm không gian trên máy rồi các không gian chung theo `users/{uid}/memberships`. Ngược lại (chưa đăng nhập, dữ liệu giả) giữ nguyên như cũ.
- Tạo, đổi vai, đuổi, rời, chuyển quyền, hẹn xóa, hoàn tác đều gọi callable vùng `asia-east1`. Vai của người dùng đi theo không gian đang mở.
- Trạng thái lỗi: mọi lý do do Function trả được đổi thành câu vi/en/ja; mất mạng thì báo cần mạng và **không đổi gì** ở máy. Ngoại tuyến vẫn mở được không gian trên máy.
- Thành viên đọc từ `workspaces/{wid}/members` (tên, vai; không có email). Người chưa có tên hiện "Chưa đặt tên".
- Không qua outbox: thao tác quản trị cần mạng.

## Ảnh chụp
Ảnh golden do `test/workspace/cloud_workspace_ui_test.dart` sinh ra.

![Bảng chuyển (sáng)](screenshots/switcher_light-golden.png)
![Bảng chuyển (tối)](screenshots/switcher_dark-golden.png)
![Tạo không gian chung](screenshots/create_light-golden.png)
![Thành viên](screenshots/members_light-golden.png)

## Kiểm thử
- `test/data/workspace/cloud_workspace_test.dart`: ánh xạ mã lỗi, hai kho đám mây, nối provider.
- `test/workspace/cloud_workspace_ui_test.dart`: bảng chuyển, tạo, mất mạng ba ngôn ngữ, tên trống, golden.
- `test/data/firebase/workspace_admin_emulator_test.dart`: hành trình với Cloud Functions và Security Rules thật trên Emulator.

## Ghi chú / việc còn lại
- **Phần 2 (Q187):** gọi `leaveAllWorkspaces` khi xóa tài khoản; Trung tâm đồng bộ đếm thao tác bị từ chối của không gian chung.
- Chưa có Function đổi tên/màu không gian chung: lưu tên ở màn Cài đặt không gian chung báo "chưa khả dụng".
- Lời mời thật là lát A4: danh sách lời mời đang chờ để trống.
- Ghi chú/lịch/việc trên màn hình vẫn là của không gian cá nhân (chưa có giao diện xem nội dung theo không gian).
- **Chưa thử với Functions đã deploy**; chủ dự án deploy.

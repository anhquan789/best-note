# Đổi tên, màu không gian chung và đồng bộ tên hiển thị

> Nhánh: `feat/workspace-info-real` · Ngày: 2026-12-24 · PR: Q190

## Mục tiêu
Chủ sở hữu và quản trị viên đổi được tên, màu không gian chung; đổi tên hồ sơ thì thành viên khác thấy tên mới.

## Cách hoạt động
- **Cài đặt không gian:** Lưu gọi `updateWorkspaceInfo` (tên 1–80, màu trong 8 màu của token; từ chối khi đang chờ xóa; ghi nhật ký không chứa tên). Lỗi có chữ vi/en/ja.
- **Hồ sơ:** đổi tên lưu trên máy, ghi lên tài khoản đăng nhập, làm mới token, rồi (nếu có không gian chung) gọi `syncMemberProfile`.
- Đẩy tên lỗi (ví dụ ngoại tuyến) thì báo đã lưu trên máy; app nhớ theo tài khoản và tự đẩy lại khi có mạng hoặc mở app (Q192). Đăng xuất thì bỏ.
- Màu lấy từ `workspaces/{wid}.colorIndex`; không gian chưa đặt màu thì suy từ mã như trước.

## Ảnh chụp
Ảnh golden do `test/workspace/workspace_info_ui_test.dart` sinh ra.

![Cài đặt không gian (sáng)](screenshots/ws-info-light-golden.png)
![Cài đặt không gian (tối)](screenshots/ws-info-dark-golden.png)

## Kiểm thử
- `functions/src/workspace_info.test.ts` (ma trận vai, tên, màu, chờ xóa, nhật ký).
- `app/test/data/workspace/publish_profile_test.dart`, `cloud_workspace_test.dart`, `test/workspace/workspace_info_ui_test.dart`.
- `app/test/data/firebase/workspace_admin_emulator_test.dart` (Functions + Rules thật).

## Ghi chú / việc còn lại
- Máy khác thấy tên mới khi danh sách không gian được tải lại.
- Chủ dự án cần deploy Functions; `updateDisplayName` chưa thử với Firebase Auth thật.

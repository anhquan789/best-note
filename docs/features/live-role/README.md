# Vai của mình theo máy chủ khi app đang mở (Q386)

> Nhánh `fix/live-role` · 2026-12-28 · Tìm ra khi viết bài kiểm Q386 (hai app cùng mở). Chữ mới: không có. Không có ảnh chụp màn: không đổi giao diện, chỉ đổi lúc vai được làm mới.

## Lỗi
Ở không gian chung, khi người khác **hạ vai** của mình (xuống chỉ xem), **nâng vai** hoặc **chuyển quyền chủ** cho mình lúc app đang mở, vai ở máy không đổi cho tới khi chuyển không gian hay mở lại app. Người bị hạ vai vẫn thấy ô sửa và nút tạo, gõ tiếp, rồi thay đổi bị máy chủ từ chối; người được chuyển quyền chủ không thấy mục dành cho chủ. (Bị gỡ thì đã có luồng riêng, đúng.)

## Sửa
`openRoleRefreshProvider` (`lib/data/providers/live_role.dart`): sau mỗi lượt đồng bộ, nếu đang mở không gian chung, đọc **một** dòng `workspaces/{wid}/members/{uid}` của mình; vai khác thì đặt lại vai, nhớ cho lần mở sau và làm mới danh sách không gian. Không đọc được (mất mạng) thì giữ vai cũ; không còn dòng (bị gỡ) thì không làm gì ở đây. Không gian cá nhân không đọc gì. Chi phí: một lần đọc mỗi lượt đồng bộ ở không gian chung.

## Chưa làm
Vai chỉ đổi ở lượt đồng bộ kế tiếp, không tức thời (cần nghe `watch` dòng thành viên nếu muốn tức thời; việc đó thêm một kết nối thường trực, chờ chủ dự án quyết).

## Bài kiểm
`app/test/data/providers/live_role_test.dart` (đỏ trước): hạ vai, chuyển quyền chủ, không đổi, mất mạng/bị gỡ giữ vai cũ, không gian cá nhân không đọc. Bài hai app cùng mở (`test/release/shared_both_open_test.dart`, PR riêng) kiểm trên màn.

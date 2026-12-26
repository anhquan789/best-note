# Q84: nút giữ để xóa không gian

> Nhánh: `feat/wire-hold-to-delete` · Ngày: 2026-12-11 · Gói: WP-13 · Màn: `SCR-WS-DELETE` (prototype `02-workspace-members/ws-delete.html` dùng nút bấm "Xóa vĩnh viễn"; đổi sang giữ theo backlog Q84, cùng kiểu nút giữ đã dùng ở chuyển quyền)

## Thay đổi
- Nút "Xóa vĩnh viễn" (bấm một lần) thành **"Giữ để xóa không gian"** (`HoldToConfirmButton`): giữ đủ 1,5 giây mới xóa; thả sớm thì về 0 và không xóa; giữ quá giờ vẫn chỉ gọi xóa đúng một lần.
- `HoldToConfirmButton` dùng `holdProgress` (độ rộng thanh tiến độ, khóa `hold-progress`) và `holdCompleted` (khi nào hoàn tất); `ws_delete_page` kiểm quyền bằng `canDeleteWorkspace` (gỡ 3 dòng allowlist).
- Không phải chủ sở hữu: nút **tắt kèm lý do** ("Chỉ Chủ sở hữu mới dùng được mục này"); giữ không xóa, không có ô gõ tên.
- **Thao tác thay thế cho người không giữ được** (trình đọc màn hình, công tắc): Semantics `onTap` mở hộp xác nhận "Xóa “tên”? Không gian sẽ bị xóa. Bạn còn 7 ngày để hoàn tác." với Hủy / Xóa không gian; chỉ có khi đã gõ đúng tên và đủ quyền, không có khi gõ sai.
- Gõ đúng tên, cần mạng, hoàn tác 7 ngày: giữ nguyên. ARB mới (vi/en/ja): `wsDangerDeleteHold`, `wsDangerConfirmDeleteTitle`, `wsDangerConfirmDeleteText`.
- Các test xóa cũ chuyển từ "chạm" sang "giữ 1,7 giây" (cùng kiểm tra, hành vi mới); không nới lỏng điều kiện nào.

## Kiểm thử (`test/workspace/workspace_danger_pages_test.dart`, nhóm SCR-WS-DELETE, viết trước)
Thả sớm 1 giây: tiến độ về 0, không xóa; đang giữ 750 ms: tiến độ ≈ 0,5; giữ 4 giây: `scheduleDelete` đúng 1 lần; admin: nút tắt (Semantics `enabled=false`) kèm lý do, giữ không xóa; thao tác thay thế mở hộp xác nhận (Hủy không xóa, Xóa thì xóa); sai tên thì không có thao tác thay thế; các kịch bản cũ (gõ tên, hoàn tác, ngoại tuyến, lỗi máy chủ, 200% tối) với nút giữ.

## Ảnh chụp
iPhone 17 Pro, màn Xóa không gian:
| Trường hợp | Ảnh |
|---|---|
| Chủ sở hữu, đã gõ đúng tên, vi sáng | ![](screenshots/delete-owner-vi-light.png) |
| Chủ sở hữu, đã gõ đúng tên, ja sáng | ![](screenshots/delete-owner-ja-light.png) |
| Quản trị viên: nút tắt + lý do, vi tối | ![](screenshots/delete-locked-vi-dark.png) |
| Quản trị viên: nút tắt + lý do, ja tối | ![](screenshots/delete-locked-ja-dark.png) |

## Giới hạn
Ảnh tĩnh không bắt được thanh tiến độ giữa lúc đang giữ (kiểm bằng test). Hộp xác nhận thay thế dùng `AlertDialog` mặc định; prototype chưa có. Nút giữ ở chuyển quyền chưa có thao tác thay thế tương tự (cùng widget, bật bằng tham số `altTitle`).

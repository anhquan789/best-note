# Q78: nút "Xóa thành viên" kiểm quyền bằng `checkRemoveMember`

> Nhánh: `feat/wire-member-remove-check` · Ngày: 2026-12-11 · Gói: WP-13 · Màn: `SCR-WS-MEMBER-DETAIL` (prototype `02-workspace-members/ws-member-detail.html`)

## Thay đổi
- Vùng "Cần cẩn thận" ở chi tiết thành viên kiểm bằng `checkRemoveMember` (gỡ dòng allowlist của hàm này):
  - **Được xóa** (chủ sở hữu xóa mọi vai trò còn lại; quản trị viên xóa editor/commenter/viewer): nút "Xóa thành viên" bật như cũ (`remove-member`), vẫn hỏi xác nhận.
  - **Không được** (quản trị viên với quản trị viên khác; editor/commenter/viewer): nút **tắt** (`remove-member-locked`, Semantics `enabled=false`) kèm dòng lý do bên dưới (`remove-member-reason`, lấy từ mã lỗi của quy tắc, đủ vi/en/ja) để trình đọc màn hình đọc được vì sao.
  - **Chính mình** và **chủ sở hữu khác**: không có nút (giữ ghi chú riêng "không đổi vai trò của chính mình" / "dùng Chuyển quyền chủ sở hữu").
- Vai trò của mình lấy từ `currentRoleProvider` (nguồn chung của app) ghép vào danh sách thành viên trước khi gọi quy tắc.
- Không thêm chuỗi ARB mới (dùng lại thông điệp lỗi của quy tắc). Tầng dữ liệu (`MembersNotifier.remove`) vẫn kiểm `canRemoveMember` như cũ, nên chặn kép.

## Kiểm thử (`test/workspace/member_remove_check_test.dart`, viết trước)
Chủ sở hữu → 4 đối tượng đều bật; quản trị viên bật với editor/commenter/viewer, tắt với quản trị viên; editor/commenter/viewer nút tắt có lý do và chạm không mở xác nhận; Semantics `enabled=false` và lý do nằm trong cây ngữ nghĩa; chính mình không có nút; lý do en/ja; 200% + nền tối không tràn. Bộ test cũ `ws_admin_pages_test` vẫn xanh.

## Ảnh chụp
iPhone 17 Pro, thành viên "田中 優子" (editor):
| Trường hợp | Ảnh |
|---|---|
| Người xem, vi, sáng (nút tắt + lý do) | ![](screenshots/member-viewer-vi-light.png) |
| Người xem, vi, tối | ![](screenshots/member-viewer-vi-dark.png) |
| Người xem, ja, sáng | ![](screenshots/member-viewer-ja-light.png) |
| Chủ sở hữu, ja, tối (nút bật) | ![](screenshots/member-owner-ja-dark.png) |

## Giới hạn
Người xem/bình luận vào được màn này và thấy nút tắt thay vì không thấy gì (theo yêu cầu "tắt kèm lý do"). Ảnh ja sáng/tối của trường hợp tắt và vi của trường hợp bật được phủ bằng test, không chụp thêm.

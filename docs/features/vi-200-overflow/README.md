# Q63: duyệt mọi route cả ở tiếng Việt 200% và sửa chỗ tràn

> Nhánh: `fix/vi-200-overflow` (PR chức năng: có `docs/features/vi-200-overflow`) · Ngày: 2026-12-10 · Gói: WP-19/WP-18

## Vấn đề
Q57 chỉ duyệt route ở ja và en. Tiếng Việt có chữ dài ở chữ 200% nhưng chưa có test bảo vệ.

## Thay đổi
- `test/l10n/all_routes_ja_en_test.dart` thêm `vi` (122 route, sáng/tối, chữ 200%); ở vi chỉ kiểm tràn/lỗi dựng, bỏ kiểm "chữ Việt lọt" (chữ Việt là đúng).
- Danh sách màn tràn mà test tìm ra ở vi: **chỉ `/notes/edit/n2/comments`** (Bình luận): hàng bộ lọc "Đang mở / Đã xử lý / Tất cả" là `Row` tràn 33 px bên phải. Sửa: `Wrap(spacing, runSpacing)` (tiếng Việt xuống dòng, không giảm cỡ chữ). Các lỗi "deactivated widget" đi kèm là hệ quả của lỗi tràn đầu tiên, hết cùng lúc.
- `SyncRow` ở `notes_header.dart` (10 px, ghi trong backlog) không còn tràn ở bản hiện tại: route Ghi chú sạch ở vi sáng/tối 200%.
- Một route (`/notes/editor`) chuyển hướng về `/notes` (như ở ja/en).

## Ảnh chụp
Tiếng Việt, 200%, iPhone 17 Pro, màn Bình luận sau khi sửa:
![Bình luận vi 200% (sáng)](screenshots/comments-filter-vi-200-light.png)
![Bình luận vi 200% (tối)](screenshots/comments-filter-vi-200-dark.png)

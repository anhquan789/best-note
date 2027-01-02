# Tìm kiếm: chip lọc "Tất cả" và "Chỉ lịch"

> Nhánh: `feat/search-filter-chips` · Ngày: 2026-12-13 · PR: Q127 · Gói: WP-19 · Màn: `SCR-SRCH-HOME` (prototype `screens/03-notes/srch-home.html`), mục #24 của `docs/features/parity-audit-1/README.md`

## Mục tiêu
Prototype có hàng chip lọc bắt đầu bằng "Tất cả" và "Chỉ lịch"; app chỉ có chip thư mục/thẻ và chỉ ở tab Ghi chú.

## Cách hoạt động
- Hàng chip: **Tất cả** (mặc định, khóa `filter-all`), **Chỉ lịch** (`filter-calendar`, icon lịch), rồi chip thư mục (`filter-folder-<id>`) và thẻ (`filter-tag-<id>`).
- "Chỉ lịch" chuyển sang tab Sự kiện. "Tất cả" quay về tab Ghi chú và bỏ lọc thư mục/thẻ. Bấm chip thư mục hoặc thẻ cũng đưa về tab Ghi chú vì chúng chỉ áp cho ghi chú; khi đang ở tab Sự kiện không chip thư mục/thẻ nào được tô chọn.
- Hàng chip nay hiện ở cả hai tab (trước chỉ ở Ghi chú) để từ "Chỉ lịch" quay lại được; tab Ghi chú/Sự kiện bên trên vẫn đồng bộ với chip.
- Semantics: mỗi chip là nút có trạng thái chọn; vùng chạm ≥ 44dp; token sẵn có; ARB `searchFilterAll`, `searchFilterCalendar` ở vi/en/ja.

## Ảnh chụp
Dựng bằng widget test ở 402×874 (chưa dùng simulator iPhone 17 Pro).

| Ảnh | Sáng | Tối |
|---|---|---|
| Tất cả (mặc định) | ![](screenshots/search-all-light.png) | ![](screenshots/search-all-dark.png) |
| Chỉ lịch, tìm "retro" | ![](screenshots/search-calendar-only-light.png) | ![](screenshots/search-calendar-only-dark.png) |

## Kiểm thử
`app/test/search/search_filter_chips_test.dart` (10 ca): mặc định "Tất cả" được chọn; "Chỉ lịch" sang tab Sự kiện; thư mục rồi "Tất cả" bỏ lọc; quay về từ Chỉ lịch và từ chip thư mục; thư mục không còn chọn ở Chỉ lịch; tìm thật ở Chỉ lịch; nhãn vi/en/ja; vùng chạm, tối và chữ 200% không tràn. Các test tìm kiếm cũ xanh.

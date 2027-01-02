# Đầu màn soạn ghi chú gọn: 3 nút nhanh và menu "Thêm"

> Nhánh: `feat/editor-header-compact` · Ngày: 2026-12-13 · PR: Q122 · Gói: WP-19 · Màn: soạn ghi chú `SCR-EDIT-NOTE` (prototype `screens/04-editor-collab/edit-note.html`), mục Should #7 của `docs/features/parity-audit-1/README.md`

## Mục tiêu
Khối ~12 nút tắt ở đầu màn soạn ghi chú chiếm khoảng 40% chiều cao màn trước khi tới nội dung. Prototype đưa nội dung lên ngay và gom thao tác vào menu. Nay hàng nút chỉ còn 4 nút và nội dung lên gần đầu trang.

## Cách hoạt động
- **Giữ nhanh** (như trước, cùng khóa kiểm thử): **Tệp đính kèm** (`chip-attachments`), **Ảnh** (`chip-images`), **Bình luận** (`chip-comments`), kèm nút **Thêm** (`chip-more`, biểu tượng ⋮).
- **Menu "Thêm"** (bảng dưới "Thao tác khác"): **Lịch sử** (`chip-versions`), **Việc có hạn** (`chip-checkdue`, chỉ khi ghi chú có khối việc), **Liên kết** (`chip-links`), **Xuất** (`chip-export`), **Khóa** (`chip-lock`, nhãn đổi thành "Đã khóa" khi đang khóa), **Tìm trong ghi chú** (`chip-find`), **Chữ thành sự kiện** (`chip-toevent`), **Gập/mở mục** (`chip-collapse`). Mỗi dòng đóng menu rồi mở đúng trang như nút trước đây; **không bỏ chức năng nào** và **giữ nguyên khóa kiểm thử** của từng mục (nay nằm trong menu).
- Mọi vai trò đều thấy nút Thêm (người chỉ xem vẫn tìm, gập, xuất được); ghi chú mới chưa lưu vẫn không có hàng nút như trước.
- Chuỗi ARB mới (vi/en/ja): `edMoreChip` ("Thêm"), `edMoreTitle` ("Thao tác khác").
- Chiều cao: hàng nút (khóa `attach-chips`) ở màn 390×844 còn hai hàng nút, **≤ 15% chiều cao màn** (126dp), trước đây khoảng sáu hàng.

## Ảnh chụp
Dựng bằng widget test (chưa dùng simulator iPhone 17 Pro).

| | Sáng | Tối |
|---|---|---|
| Trước (12 nút) | ![](screenshots/truoc-light.png) | ![](screenshots/truoc-dark.png) |
| Sau (3 nút nhanh + Thêm) | ![](screenshots/sau-light.png) | ![](screenshots/sau-dark.png) |
| Menu "Thêm" | ![](screenshots/menu-light.png) | ![](screenshots/menu-dark.png) |

## Kiểm thử
- `app/test/editor/editor_header_compact_test.dart` (21 ca): hàng nút chỉ có 3 nút nhanh và nút Thêm; chiều cao ≤ 15% màn ở 390×844; mỗi mục trong menu (8) mở đúng trang; 3 nút nhanh mở đúng trang; ghi chú không có việc thì menu không có "Việc có hạn"; người chỉ xem vẫn có menu; nhãn Semantics và nút Đóng; chuỗi en/ja; sáng/tối và chữ 200% không tràn (cả khi mở menu).
- Test cũ đổi theo (nêu rõ lý do: các khóa `chip-find`, `chip-collapse`, `chip-toevent` nay nằm trong menu nên mở menu trước): `editor_find_collapse_entry_test.dart` và `meeting_entry_test.dart`.

## Ghi chú / việc còn lại
Prototype dùng menu ⋮ ở thanh tiêu đề; ở đây menu nằm ở hàng nút đầu trang để không đụng bố cục thanh tiêu đề đang có (nút chia sẻ). Có thể chuyển lên thanh tiêu đề ở một việc riêng.

# Thao tác ghi chú: ghim, thư mục, thẻ, nhân đôi, xóa · Ghim và Gần đây · Ghi chú nhanh

> Nhánh: `feat/note-actions` · Ngày: 2026-12-04 · PR: xem PR trên GitHub · Gói: WP-01
> Mã màn hình: `SCR-NOTE-ACTIONS`, `SCR-NOTE-PINNED`, `SCR-NOTE-QUICK`

## Mục tiêu
Người dùng thao tác nhanh trên một ghi chú từ danh sách (ghim, chuyển thư mục, gắn thẻ, nhân đôi, xóa vào thùng rác), xem các ghi chú đã ghim/gần đây ở một nơi, và ghi nhanh một ý bằng một chạm.

## Cách hoạt động
- **SCR-NOTE-ACTIONS**: giữ lâu một dòng ghi chú hoặc chạm `⋯` mở bảng thao tác.
  - Ghim: riêng của người dùng, tối đa 5 (đủ 5 thì báo "Đã ghim đủ 5 ghi chú…"). Không đổi revision, không vào outbox.
  - Chuyển thư mục / Gắn thẻ / Nhân đôi (id mới, "(bản sao)", không ghim) / Xóa (vào thùng rác, có Hoàn tác): tăng revision và xếp một thao tác `update`/`create` vào outbox.
  - Quyền: ghim ở mọi vai trò; các thao tác còn lại cần quyền sửa (owner/admin/editor). Người xem và người bình luận thấy mục bị khóa kèm lời giải thích.
- **SCR-NOTE-PINNED** (`/notes/pinned`, mở từ danh sách): dải Đã ghim (đếm n/5), dải Mở gần đây, danh sách Tất cả ghi chú; ghim/bỏ ghim có Hoàn tác. Trạng thái rỗng, lỗi, đang tải.
- **SCR-NOTE-QUICK** (`/notes/quick`, mở từ màn Ghi chú mới): ô nhập có đếm ký tự/từ, nháp tự lưu sau 600 ms và giữ khi đóng, nút chèn nhanh (công việc, giờ, ngày, gạch đầu dòng), Lưu tạo ghi chú (tiêu đề = dòng đầu, dòng `☐` thành khối việc), Hoàn tác sau khi lưu, Ghi thêm. Chỉ xem: màn giải thích. Ngoại tuyến: biểu ngữ và lời nhắn "Sẽ đồng bộ khi có mạng".
- Dữ liệu: `NoteActionsRepository` (Drift + bản giả dùng chung kho với danh sách ở debug).

## Ảnh chụp
Sáng/tối, iPhone 17 Pro (simulator, build dev, dữ liệu giả).

| Bảng thao tác | Ghim và Gần đây | Ghi chú nhanh | Đã lưu |
|---|---|---|---|
| ![](screenshots/actions-light.png) | ![](screenshots/pinned-light.png) | ![](screenshots/quick-light.png) | ![](screenshots/quick-saved-light.png) |
| ![](screenshots/actions-dark.png) | ![](screenshots/pinned-dark.png) | ![](screenshots/quick-dark.png) | ![](screenshots/quick-saved-dark.png) |

Các trạng thái khóa theo vai trò, rỗng, ngoại tuyến và 200% chữ được phủ bằng widget test (chưa chụp riêng).

## Kiểm thử
- `app/test/data/contract/drift_note_actions_test.dart`, `app/test/notes/note_action_permissions_test.dart`, `note_actions_sheet_test.dart`, `pinned_page_test.dart`, `quick_note_logic_test.dart`, `quick_note_page_test.dart`.
- Ca biên: giới hạn 5 ghim (ghim lại không tính, thùng rác không tính), nhân đôi hai lần ra hai id, xóa ghi chú đã ở thùng rác, lưu lỗi giữ nội dung, 200% chữ không tràn.

## Ghi chú / việc còn lại
- Ghim dùng cột `pinned` sẵn có của ghi chú nên chưa thật sự theo từng người; bỏ khỏi outbox để không đẩy lên máy chủ. Cần mô hình ghim theo người dùng khi nối Firebase.
- "Mở gần đây" lấy 5 ghi chú đầu danh sách cho tới khi có lịch sử mở ghi chú.
- Màn Ghi chú nhanh chưa có chọn không gian khác (app chưa có danh sách không gian); khi bị khóa chỉ có nút Về danh sách.
- Hoàn tác xóa ở bản giả debug không khôi phục được (bản Drift thì có).

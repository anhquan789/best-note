# Tệp đính kèm và ảnh trong ghi chú (lát 1: lưu cục bộ)

> Nhánh: `feat/note-attach-image` · Ngày: 2026-12-04 · PR: xem PR trên GitHub · Gói: WP-02 (lát 1)
> Mã màn hình: `SCR-NOTE-ATTACH`, `SCR-NOTE-IMAGE`

## Mục tiêu
Người dùng đính kèm tệp (PDF, Word, Excel, PowerPoint, ảnh, văn bản) và ảnh vào ghi chú, thấy trạng thái chờ tải lên, thử lại khi lỗi, xem ảnh toàn màn hình. Lát này chỉ lưu cục bộ (Drift + outbox); chưa tải lên Storage.

## Cách hoạt động
- **Luật tệp** (`app/lib/core/utils/attachment_rules.dart`, thuần): tối đa 25 MB (đúng 25 MB được), loại cho phép theo đuôi (ảnh, pdf, doc/docx, xls/xlsx/csv, ppt/pptx, txt/md; từ chối chương trình, nén, video, SVG, đuôi kép như `a.pdf.exe`), tên hợp lệ (làm sạch đường dẫn, bỏ ký tự điều khiển, ≤120 ký tự, cấm `: * ? " < > |` và tên ẩn), tên không trùng (`a (2).pdf`). Thứ tự báo lỗi: tên → loại → rỗng → quá cỡ.
- **Dữ liệu**: bảng `note_attachments` (lược đồ **v8**, khóa ngoài theo ghi chú, xóa ghi chú thì tệp đi theo); `AttachmentsRepository` (Drift + bản giả); thêm/gỡ đi qua outbox (`entity: attachment`), gỡ tệp chưa gửi thì hủy luôn thao tác tạo trong hàng đợi.
- **Notifier** `attachmentsProvider(noteId)`: cập nhật lạc quan, hoàn lại khi lỗi, kiểm quyền (editor+ thêm/gỡ/thử lại; mọi vai trò xem) ở tầng dữ liệu nên gọi trực tiếp cũng bị chặn.
- **SCR-NOTE-ATTACH** (`/notes/edit/:id/attachments`): số tệp + tổng dung lượng, từng tệp (loại, cỡ, người thêm, trạng thái: đã tải lên / chờ mạng để tải lên / tải lên thất bại + Thử lại), gỡ, thông báo lỗi riêng cho từng vấn đề (loại, quá cỡ, rỗng, tên), rỗng/lỗi/ngoại tuyến/chỉ xem.
- **SCR-NOTE-IMAGE** (`/notes/edit/:id/images`): lưới ảnh, Thư viện / Chụp ảnh, hộp thoại giải thích khi bị từ chối quyền, trình xem toàn màn hình (trước/sau, phóng 100/150/200/300%, chụm hai ngón, xóa khỏi ghi chú cho editor+).
- **Lối vào**: hai chip "Tệp đính kèm · N" và "Ảnh · M" trong trình soạn thảo (ghi chú đã lưu).
- **Bộ chọn tệp/ảnh** là giao diện trừu tượng `FilePickerService`: debug/test dùng bản giả (tệp mẫu, ảnh mẫu, giả lập từ chối quyền); **release chưa có bản thật nên báo "chưa khả dụng"**, không dùng bản giả âm thầm.

## Ảnh chụp
Sáng/tối, iPhone 17 Pro (simulator, build dev, bộ chọn giả). Ảnh chụp là ô màu thay cho ảnh thật vì bản giả không có tệp.

| Tệp đính kèm | Ảnh | Trình xem |
|---|---|---|
| ![](screenshots/attach-light.png) | ![](screenshots/images-light.png) | ![](screenshots/viewer-light.png) |
| ![](screenshots/attach-dark.png) | ![](screenshots/images-dark.png) | ![](screenshots/viewer-dark.png) |

Trạng thái lỗi loại tệp (tối) và ảnh rỗng (tối):

![](screenshots/attach-error-dark.png) ![](screenshots/images-empty-dark.png)

Các trạng thái quá cỡ, tệp rỗng, tên sai, thất bại + thử lại, từ chối quyền, ngoại tuyến, chỉ xem, lỗi đọc và 200% chữ được phủ bằng test (chưa chụp riêng).

## Kiểm thử
- `app/test/core/attachment_rules_test.dart` (cỡ, loại, tên, tên không trùng; Việt/Nhật).
- `app/test/data/contract/attachments_contract.dart` + `drift_attachments_test.dart` (hợp đồng giả/Drift, outbox, khóa ngoài), `app/test/data/db/migration_v8_test.dart`.
- `app/test/data/providers/attachments_notifier_test.dart`, `app/test/attachments/attachments_page_test.dart`, `note_images_page_test.dart`, `app/test/editor/editor_attachments_entry_test.dart`.

## Ghi chú / việc còn lại
- Chưa tải lên Storage, chưa có nút tải xuống, chưa chọn tệp/ảnh thật (cần `file_picker`/`image_picker` và xin quyền) — `TODO(M2)` trong code.
- Trạng thái `failed` hiện chỉ được đặt qua repository (chưa có bộ tải lên); giao diện và thử lại đã sẵn sàng.
- Gỡ tệp chưa có Hoàn tác.
- Xóa vĩnh viễn ghi chú (từ thùng rác, bỏ bản nháp, bỏ thay đổi bị từ chối) giờ gỡ đính kèm trong cùng giao dịch: tệp chưa gửi thì hủy thao tác tạo, đã gửi thì xếp thao tác xóa `attachment` vào outbox, rồi xóa tệp cục bộ sau khi commit (không xóa tệp còn đính kèm khác dùng chung; lỗi xóa tệp không làm hỏng việc xóa ghi chú). Khôi phục từ thùng rác giữ nguyên đính kèm (`fix/purge-note-delete-attachments`).
- Xóa tự động ghi chú quá hạn 30 ngày (`purgeTrashedBefore`) chưa có nơi gọi; khi nối phải đi qua cùng đường dọn đính kèm.
- `SCR-NOTE-SHARE-IN` (nhận tệp từ app khác) thuộc lát sau của WP-02.

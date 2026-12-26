# Ghi chú chỉ đọc theo vai trò và mục lục

> Nhánh: `feat/note-readonly-outline` · Ngày: 2026-12-04 · PR: xem PR trên GitHub · Gói: WP-03 (lát 1)
> Mã màn hình: `SCR-EDIT-READONLY`, `SCR-NOTE-OUTLINE`

## Mục tiêu
Người xem và người bình luận đọc ghi chú với trạng thái chỉ đọc rõ ràng; mọi người đọc ghi chú dài dễ hơn nhờ số từ, thời gian đọc và mục lục nhảy tới từng mục.

## Cách hoạt động
- **SCR-EDIT-READONLY** (trong trình soạn thảo):
  - Chip "Chỉ xem" / "Chỉ bình luận" ở đầu trang; biểu ngữ riêng cho từng vai trò (người xem: không gõ được; người bình luận: đọc và bình luận được, chưa sửa).
  - Ô chữ chỉ đọc, không thanh định dạng; chạm ô checklist không đổi và báo "Bạn chỉ có quyền xem nên không đổi được ô này".
  - Quyền sửa vẫn do `EditorNotifier` chặn ở tầng dữ liệu (gọi trực tiếp notifier cũng bị từ chối, không lưu gì).
  - **Bị hạ quyền lúc ngoại tuyến**: nếu có thay đổi của ghi chú này bị máy chủ từ chối, hiện thẻ "Thay đổi của bạn bị từ chối" kèm bản nháp còn trên máy, nút Sao chép bản nháp và Chi tiết bị từ chối (mở màn từ chối của đúng thao tác). Dùng `noteRejectedProvider(noteId)`.
  - Không có quyền xem: màn thông báo có sẵn.
- **SCR-NOTE-OUTLINE**:
  - Hai huy hiệu "N từ" và "~M phút đọc" (tiêu đề + mọi khối; 200 từ/phút cho chữ Latin, 500 ký tự/phút cho chữ Hán/kana; ghi chú trống: 0 từ, không hiện thời gian đọc).
  - Nút Mục lục ở thanh đầu chỉ xuất hiện từ 3 tiêu đề (không rỗng); mở bảng liệt kê tiêu đề theo thứ tự, chạm một mục thì đóng bảng và cuộn tới tiêu đề đó. Dùng được ở mọi vai trò.
  - Logic thuần ở `app/lib/core/utils/note_outline.dart` (`outlineOf`, `readStats`).

## Ảnh chụp
Sáng/tối, iPhone 17 Pro (simulator, build dev; để chụp, tạm đặt vai trò Người xem và thêm hai tiêu đề vào ghi chú mẫu, đã hoàn nguyên, không nằm trong PR).

| Chỉ xem | Mục lục |
|---|---|
| ![](screenshots/readonly-light.png) | ![](screenshots/outline-light.png) |
| ![](screenshots/readonly-dark.png) | ![](screenshots/outline-dark.png) |

Các trạng thái người bình luận, thẻ bị từ chối, ghi chú ngắn/trống/tiếng Nhật, không có quyền xem và 200% chữ được phủ bằng test (chưa chụp riêng).

## Kiểm thử
- `app/test/core/note_outline_test.dart` (mục lục, thời gian đọc: tiếng Việt, tiếng Nhật, trống, dấu tổ hợp).
- `app/test/editor/editor_readonly_test.dart`, `editor_outline_test.dart`, `app/test/data/providers/note_rejected_provider_test.dart`.
- Viewer/commenter không sửa được kể cả gọi trực tiếp notifier: `app/test/editor/editor_notifier_test.dart` (nhóm "quyền", sẵn có).

## Ghi chú / việc còn lại
- Mô hình khối chỉ có một cấp tiêu đề nên mục lục một cấp (prototype có h2/h3).
- Mục lục dạng bảng ở mọi kích thước (chưa có cột mục lục bên cạnh trên màn rộng) và chưa có thanh tiến độ đọc.
- Chưa có bình luận theo đoạn chọn (thuộc gói bình luận); thanh đầu ghi chú dài tên có thể bị cắt khi có đủ chip, nút mục lục và chia sẻ.

# Tìm trong ghi chú và gập/mở mục

> Nhánh: `feat/note-find-collapse` · Ngày: 2026-12-04 · PR: xem PR trên GitHub · Gói: WP-03 (lát 2)
> Mã màn hình: `SCR-NOTE-FIND`, `SCR-NOTE-COLLAPSE`

## Mục tiêu
Người dùng tìm một cụm chữ trong một ghi chú (tô sáng mọi chỗ, nhảy giữa các kết quả) và gập/mở từng mục theo tiêu đề để đọc ghi chú dài; trạng thái gập được nhớ riêng trên máy.

## Cách hoạt động
- **Lối vào**: trong trình soạn thảo của ghi chú đã lưu có thêm hai chip "Tìm trong ghi chú" và "Gập/mở mục" (cạnh chip tệp/ảnh), mở `/notes/edit/:id/find` và `/notes/edit/:id/collapse`. Mọi vai trò dùng được (chỉ đọc), dùng được khi ngoại tuyến.
- **Tìm** (`core/utils/note_find.dart`, dùng `foldText` + `findRanges` của `search_ranges.dart`):
  - Mặc định bỏ dấu tiếng Việt (kể cả đ và dấu rời NFD), không phân biệt hoa/thường, toàn chiều → bán chiều; tiếng Nhật khớp theo chuỗi ký tự.
  - "Phân biệt hoa/thường" = so khớp nguyên văn (cả dấu).
  - Cụm có khoảng trắng tìm như một cụm; kết quả không chồng lấn, tối đa 500; khoảng khớp không cắt giữa cặp thay thế (emoji, chữ Hán hiếm).
  - Đếm "n/tổng", nút trước/sau đi vòng tròn, Enter trên bàn phím = kết quả kế; kết quả hiện tại nổi hơn các kết quả khác và được cuộn vào giữa màn (tắt hiệu ứng khi giảm chuyển động).
  - Không có kết quả: nhãn "Không có" (màu nguy hiểm), nút nhảy tắt. Có nút xóa từ khóa.
- **Gập/mở** (`core/utils/note_collapse.dart`): mỗi tiêu đề là một mục gồm các khối tới tiêu đề kế; khối trước tiêu đề đầu luôn hiện. Gập một mục hiện nhãn "n dòng ẩn"; "Mở tất cả" / "Gập tất cả".
- **Lưu trạng thái**: `collapsedSectionsProvider` ghi danh sách mã tiêu đề đang gập theo ghi chú vào `shared_preferences` (khóa `note.collapsed.<noteId>`), chỉ trên máy này, không đồng bộ, không ảnh hưởng người khác trong ghi chú chung. Tiêu đề đã bị xóa/đổi thành đoạn được dọn khỏi trạng thái đã lưu; mở hết thì xóa khóa. Lỗi ghi không chặn thao tác.
- Dữ liệu: đọc nội dung qua `noteViewDocProvider` (repository ghi chú, chỉ đọc), không mở phiên soạn thảo, không ghi Drift/outbox.
- Trạng thái: default, không có kết quả, đã gập, chưa có mục nào để gập, đang tải, lỗi (Thử lại), ghi chú không có chữ.

## Ảnh chụp
iPhone 17 Pro (simulator, build dev, ghi chú mẫu "Họp kế hoạch quý 4"). Ảnh tối chụp khi bật "Chữ lớn" của app nên chữ to hơn ảnh sáng.

| | Sáng | Tối |
|---|---|---|
| Lối vào ở trình soạn thảo | ![](screenshots/editor-chips-light.png) | ![](screenshots/editor-chips-dark.png) |
| Tìm: nhiều kết quả (2/8) | ![](screenshots/find-results-light.png) | ![](screenshots/find-results-dark.png) |
| Tìm: không có kết quả | ![](screenshots/find-none-light.png) | ![](screenshots/find-none-dark.png) |
| Gập/mở: đang mở | ![](screenshots/collapse-open-light.png) | ![](screenshots/collapse-open-dark.png) |
| Gập/mở: đã gập | ![](screenshots/collapse-closed-light.png) | ![](screenshots/collapse-closed-dark.png) |

## Kiểm thử
- Logic: `app/test/core/note_find_test.dart`, `app/test/core/note_collapse_test.dart`.
- Màn hình: `app/test/editor/note_find_page_test.dart`, `app/test/editor/note_collapse_page_test.dart`, lối vào `app/test/editor/editor_find_collapse_entry_test.dart`.
- Ca biên đã phủ: không dấu/có dấu/NFD, hoa-thường, tiếng Nhật và toàn chiều, emoji, cụm có khoảng trắng, không chồng lấn, giới hạn, chỉ dấu rời; đi vòng tròn; lưu và khôi phục trạng thái gập, dọn tiêu đề cũ, xóa khóa khi mở hết; nhãn trợ năng; 200% chữ không tràn.

## Ghi chú / việc còn lại
- **Thay thế** (Thay / Thay tất cả, editor+) có trong prototype nhưng chưa làm: cần trình soạn thảo nhận lệnh sửa từ ngoài (TODO(WP-03) trong `note_find_page.dart`).
- Mô hình tiêu đề hiện chỉ một cấp nên các mục ngang hàng, chưa lồng H2/H3 như prototype.
- Chuỗi giao diện đặt trong `NoteViewStrings` (TODO i18n cùng bước ARB).
- Trình soạn thảo chính chưa áp dụng trạng thái gập (chỉ màn Gập/mở dùng).

# Cài đặt Ghi chú, Cử chỉ, Phím tắt iPad, Xuất dữ liệu

> Nhánh: `feat/settings-prefs` · Ngày: 2026-12-07 · PR: xem PR của nhánh này

Mã màn hình: `SCR-SET-NOTES` (Ghi chú), `SCR-SET-GESTURES` (Cử chỉ và phản hồi), `SCR-SET-SHORTCUTS` (Phím tắt iPad), `SCR-SET-EXPORT` (Xuất dữ liệu không gian). Hàng đợi Q41, lát 4 của WP-15.

## Mục tiêu
Cho người dùng chỉnh cách soạn ghi chú, cử chỉ và phản hồi trên máy, xem và thử phím tắt iPad, và (Chủ sở hữu) tải về toàn bộ dữ liệu không gian ở dạng đọc được.

## Cách hoạt động
- Lối vào: Cài đặt → Giao diện và ngôn ngữ → "Ghi chú" (`/settings/notes`), "Cử chỉ và phản hồi" (`/settings/gestures`), "Phím tắt iPad" (`/settings/shortcuts`); Cài đặt → Không gian làm việc → "Xuất dữ liệu" (`/settings/export`, chỉ Chủ sở hữu).
- Ghi chú (theo tài khoản): cỡ chữ soạn thảo 85/100/115/130%, giãn dòng gọn/vừa/thoáng, gõ `[]` tự thành checklist, chính tả, mở lại ghi chú đang sửa dở, thư mục mặc định (thư mục đã xóa tự về "Không có"), "Đặt lại nhóm này". Có ô thử hiện ngay kết quả của checklist, cỡ chữ và giãn dòng.
- Cử chỉ (chỉ trên máy này): vuốt trái/phải, nhấn giữ, nút +, rung, âm thanh. Hai bên vuốt không bao giờ trùng nhau (chọn trùng thì bên kia nhận lựa chọn cũ). Người xem/bình luận bị khóa Xóa và Chuyển thư mục, Ghim vẫn dùng; cài đặt đã lưu không bị đổi. Nhắc "Xóa luôn có Hoàn tác — không tắt được".
- Phím tắt: 17 phím tắt chia nhóm Ghi chú/Lịch/Khi soạn/Chung, không trùng tổ hợp. Ô thử nhận bàn phím thật (⌘ hoặc Ctrl) hoặc phím ảo; báo thiếu ⌘, chưa có phím, hoặc "không có gì chạy" khi chỉ có quyền xem/bình luận. Dùng được ngoại tuyến.
- Xuất dữ liệu: chọn Ghi chú/Sự kiện và định dạng (Dễ đọc = Markdown + .ics, JSON, hoặc cả hai); tạo tệp zip (không nén) có `DOC-TOI-DAY.txt`, ghi chú trong thùng rác nằm riêng. Ghi chú khóa và ẩn xem trước bị che hoàn toàn (tiêu đề, nội dung, thẻ, tên tệp) ở mọi tệp, README nêu số ghi chú bị che. Không gồm thông tin thành viên. Theo prototype cần có mạng: ngoại tuyến nút tạo bị tắt kèm biểu ngữ. Lưu/chia sẻ qua `NoteFileSink`; bản release chưa có nơi chia sẻ thật nên báo "chưa khả dụng", không dùng bản giả.

## Ảnh chụp
![Ghi chú (sáng)](screenshots/notes-light.png)
![Ghi chú (tối)](screenshots/notes-dark.png)
![Cử chỉ (sáng)](screenshots/gestures-light.png)
![Cử chỉ (tối)](screenshots/gestures-dark.png)
![Phím tắt (sáng)](screenshots/shortcuts-light.png)
![Phím tắt (tối)](screenshots/shortcuts-dark.png)
![Xuất dữ liệu (sáng)](screenshots/export-light.png)
![Xuất dữ liệu (tối)](screenshots/export-dark.png)

## Kiểm thử
- Logic: `app/test/settings_prefs/notes_prefs_test.dart`, `gesture_prefs_test.dart`, `shortcuts_test.dart`, `workspace_archive_test.dart` (gói xuất, che ghi chú khóa, zip đọc lại đúng, CRC chuẩn).
- Giao diện: `notes_prefs_page_test.dart`, `gestures_page_test.dart`, `shortcuts_page_test.dart`, `export_page_test.dart` (lưu/đọc lại, vai trò, ngoại tuyến, lỗi, release, chữ 200% và giao diện tối không tràn).
- `SmCard` nay cắt nội dung theo góc bo để hàng được chọn không tràn ra ngoài thẻ.

## Ghi chú / việc còn lại
- Cài đặt Ghi chú và Cử chỉ đã lưu nhưng trình soạn thảo, danh sách ghi chú và nút + chưa đọc chúng (nối ở lát sau). Phím tắt mới chỉ thử được trong màn này, chưa gắn vào các màn khác.
- Bình luận và tệp đính kèm chưa có trong gói xuất. Chưa có ước tính dung lượng trước khi tạo, tiến trình theo bước và nút Hủy.
- Cử chỉ là đề xuất CS-05 đang chờ chủ dự án duyệt ở G1 (GQ-33); chưa có màn "Thử trên ghi chú mẫu" và chọn thư mục khi vuốt.

# Chế độ họp và Chữ thành sự kiện

> Nhánh: `feat/event-meeting-mode` · Ngày: 2026-12-05 · PR: xem PR của nhánh này

Mã màn hình: `SCR-EVN-MEETING` (Chế độ họp, có trạng thái tóm tắt), `SCR-NOTE-TOEVENT` (Chữ thành sự kiện).

## Mục tiêu
Trong cuộc họp: bấm giờ theo chương trình, ghi nhanh quyết định và việc vào đúng khối của ghi chú họp, rồi xem tóm tắt. Ngoài họp: nhận ra ngày giờ tiếng Việt/Nhật trong ghi chú và tạo sự kiện chỉ với vài chạm.

## Cách hoạt động
- Lối vào: nút "Chế độ họp" ở thẻ sự kiện đầu ghi chú họp (`/notes/edit/:id/meeting`); chip "Chữ thành sự kiện" ở mọi ghi chú đã lưu (`/notes/edit/:id/toevent`).
- Chế độ họp: chương trình lấy từ các dòng dưới đề mục "Chương trình", thời lượng ở cuối dòng ("(15 phút)", "— 20 phút", "5p", "8'"; mặc định 10 phút; không có chương trình thì một mục cả buổi 60 phút). Tạm dừng/tiếp tục không tính thời gian dừng; mục cuối bấm tiếp là kết thúc; quá giờ hiện màu cảnh báo. "Ghi quyết định" thêm đoạn dưới đề mục "Quyết định" (tạo trước "Việc cần làm" nếu chưa có); "Thêm việc" thay ô việc trống cuối khung hoặc nối thêm, có giao cho và hạn ghi vào chữ. Kết thúc → tóm tắt (thời gian từng mục, số quyết định/việc), "Chia sẻ" sao chép tóm tắt, "Lưu vào ghi chú" ghi một mục "Tóm tắt buổi họp" (lưu lại thì thay bản cũ). Thoát khi đang họp hỏi xác nhận; quyết định và việc đã ghi vẫn nằm trong ghi chú.
- Quyền: người xem/bình luận xem được đồng hồ nhưng không ghi được (có thông báo). Ngoại tuyến vẫn ghi (lưu trên máy). Xung đột phiên bản: nạp bản của nơi khác rồi áp lại thay đổi một lần, lần hai vẫn xung đột thì báo lỗi, không ghi đè.
- Chữ thành sự kiện: gạch chấm các cụm ngày giờ ("mai 9h", "thứ sáu 14h", "15/12", "来週月曜 10時", "午後3時"…); chạm một cụm mở sheet xác nhận (tên gợi ý bỏ cụm ngày giờ, thời lượng 30 phút/1 giờ/2 giờ, màu). Giờ mơ hồ ("5h") phải chọn sáng hay chiều mới tạo được; chỉ có ngày thì đặt 09:00 và nói rõ. Tên riêng như "Hoa Mai" không bị nhận nhầm. Phân tích chỉ chạy trên máy, không gửi đi đâu.
- Dữ liệu: không thêm bảng; ghi chú lưu qua kho tài liệu hiện có, sự kiện tạo qua `CalendarNotifier.createTimed` (đi qua outbox như mọi sự kiện).

## Ảnh chụp
![Chế độ họp (sáng)](screenshots/meeting-light.png)
![Chế độ họp (tối)](screenshots/meeting-dark.png)
![Tóm tắt (sáng)](screenshots/summary-light.png)
![Tóm tắt (tối)](screenshots/summary-dark.png)
![Chữ thành sự kiện (sáng)](screenshots/toevent-light.png)
![Chữ thành sự kiện (tối)](screenshots/toevent-dark.png)
![Tạo sự kiện (sáng)](screenshots/toevent-sheet-light.png)
![Tạo sự kiện (tối)](screenshots/toevent-sheet-dark.png)

## Kiểm thử
- Logic: `app/test/meeting_mode/meeting_timer_test.dart`, `meeting_capture_test.dart`, `meeting_agenda_test.dart`, `text_to_event_test.dart`.
- Provider: `meeting_mode_providers_test.dart` (sửa ghi chú có xung đột, quyền, tạo sự kiện đúng giờ UTC).
- Giao diện: `meeting_mode_page_test.dart`, `note_to_event_page_test.dart`, `meeting_entry_test.dart`.
- Ca biên đã phủ: đồng hồ máy chỉnh lùi, tạm dừng khi đã tạm dừng, danh sách chương trình rỗng, thời lượng ngoài 1–240 phút, "mai 9h" và "来週月曜" ra đúng ngày theo múi giờ, "5h" hỏi lại, ngày không có thật ("31/2"), năm sau cho ngày đã qua, chữ 200% và giao diện tối không tràn.

## Ghi chú / việc còn lại
- "Chia sẻ" hiện sao chép tóm tắt; chia sẻ hệ thống chờ cổng chia sẻ chung.
- Chương trình họp lấy từ chữ trong ghi chú; chưa có màn sửa chương trình riêng.
- Phân tích ngày giờ chưa hiểu khoảng giờ ("9h–10h"), "cuối tuần", ngày lặp.
- Thẻ sự kiện ở đầu ghi chú: sửa nhỏ để dòng nhãn không tràn ở chữ 200%.

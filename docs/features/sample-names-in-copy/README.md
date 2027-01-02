# Bỏ tên mẫu khỏi câu người dùng thấy

> Nhánh: `fix/sample-names-in-copy` · Ngày: 2026-12-26 · Q242

## Mục tiêu
Người dùng không còn thấy tên của bản thiết kế (Studio Hoa Mai, Quân, Linh, 田中, Phòng Sen) như thể là dữ liệu của mình.

## Cách hoạt động
- Màn "Ghi chú mới" khi chỉ có quyền xem gọi tên không gian đang mở (chưa tải được thì "Không gian của tôi").
- Mẫu "Họp" và "Biên bản" để chỗ trống trong ngoặc vuông cho người dự và phòng, đủ ba ngôn ngữ; prototype đổi theo.
- `app/test/l10n_sample_names_test.dart` quét ba tệp ARB; danh sách ngoại lệ (gợi ý ô nhập, xem trước, màn thử, thẻ minh họa) ghi lý do từng khóa.

## Ảnh chụp
Ảnh dựng bằng test widget với phông của ứng dụng (không phải ảnh simulator).

![Chỉ xem, sáng](screenshots/chi-xem-sang.png)
![Chỉ xem, tối](screenshots/chi-xem-toi.png)
![Mẫu họp, sáng](screenshots/mau-hop-sang.png)
![Mẫu họp, tối](screenshots/mau-hop-toi.png)

## Kiểm thử
- `app/test/l10n_sample_names_test.dart`, `app/test/note_new/note_new_pages_test.dart`.

## Ghi chú / việc còn lại
- Màn thử "Hoàn thành việc đến hạn" (`/calendar/day-done`) vẫn mở được từ Cài đặt ở bản phát hành và hiện tên minh họa; Q242 coi là màn thử nên chưa đổi.
- Thẻ minh họa ở màn chào còn chữ viết thẳng trong mã (`welcome_page.dart`), nằm ngoài phạm vi quét ARB.

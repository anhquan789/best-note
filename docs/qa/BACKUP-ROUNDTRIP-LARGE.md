# Vòng sao lưu cỡ lớn (Q351)

Test: `app/test/data/import/large_backup_roundtrip_test.dart`. Xuất bằng `workspaceArchiveRunnerProvider` (định dạng "Cả hai"), đọc bằng `readNoteImport`, nhập bằng `noteImporterProvider` vào DB trống.

## Dữ liệu
9.900 ghi chú (một ghi chú đúng mức 900 KB), 200 ghi chú trong thùng rác, 40 thư mục, 60 thẻ, 19.900 sự kiện (có giờ, cả ngày, lặp, gắn ghi chú), 19.900 việc (có hạn ngày và giờ, gắn khối), 490 mẫu.

## Số đo
Một lượt trên máy Linux 4 nhân, DB trong bộ nhớ (máy thật ghi đĩa và chậm hơn).

| Việc | Thời gian |
|---|---|
| Xuất | 4,4 giây |
| Đọc tệp | 2,3 giây |
| Nhập | 93 giây |
| Nhập hỏng gần cuối rồi hoàn lại | 98 giây |

Tệp: 20,3 MB (mức bộ nhập nhận: 50 MB).

## Trần nào chặn trước
Với bộ này (ghi chú ngắn) tệp 20,3 MB, dưới trần 50 MB. Còn khoảng 32 MB, tức mỗi ghi chú chỉ được thêm chừng 3,2 KB trong tệp. Định dạng "Cả hai" chứa chữ hai lần (Markdown và JSON) nên đó là khoảng 1,6 KB chữ mỗi ghi chú (khoảng 500 ký tự tiếng Nhật). Vậy **người có nhiều ghi chú dài sẽ vượt 50 MB trước khi tới 10.000 ghi chú**. Đây là số suy ra từ cỡ tệp đo được, chưa chạy thử một bộ trên 50 MB. Màn xuất đã cảnh báo khi vượt 50 MB. Trần 100 MB sau giải nén không chặn trước, vì bộ nhập chỉ giải nén `du-lieu.json`.

Chưa đổi trần: nâng 50 MB là đổi giới hạn bộ nhớ trên điện thoại, cần Tech Lead quyết.

## Kết quả
- Khớp cả số lượng và nội dung: ghi chú (khối, thẻ, thư mục, màu), thư mục, thẻ, sự kiện, việc, khối của mẫu, liên kết sự kiện với ghi chú, việc với khối.
- Hỏng ở mẫu thứ 401: không còn bản ghi nào, không còn thao tác chờ gửi.

## Bộ nhập không mang theo
Từ Q353 bộ nhập giữ thêm: ghim (tối đa 5 ghi chú như khi ghim tay), ngày sửa (không muộn hơn giờ nhập), mô tả, biểu tượng và màu của mẫu, thư mục và thẻ không có ghi chú nào (test so cả các mục này). Ghim và ngày sửa chỉ giữ trên máy nhập: ghim là của riêng máy, còn Rules bắt `updatedAt` bằng giờ máy chủ.

Vẫn không mang theo:
- Người được mời, người được giao không phải thành viên không gian đích.
- Ghi chú trong thùng rác (màn nhập có nói).
- Bình luận, tệp đính kèm (màn xuất có nói).

## Cần xem tiếp
Nhập 93 giây cho gần 50.000 mục là lâu; trên điện thoại sẽ lâu hơn. Chưa đo phần nào chiếm thời gian.

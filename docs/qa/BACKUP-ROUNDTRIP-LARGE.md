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

## Kết quả
- Khớp cả số lượng và nội dung: ghi chú (khối, thẻ, thư mục, màu), thư mục, thẻ, sự kiện, việc, khối của mẫu, liên kết sự kiện với ghi chú, việc với khối.
- Hỏng ở mẫu thứ 401: không còn bản ghi nào, không còn thao tác chờ gửi.

## Bộ nhập không mang theo (đọc từ mã, test không so)
- Mô tả, biểu tượng và màu của mẫu: bộ nhập chỉ tạo mẫu với tên và khối.
- Ghim và ngày sửa của ghi chú.
- Thư mục và thẻ không có ghi chú nào.
- Người được mời, người được giao không phải thành viên không gian đích.
- Ghi chú trong thùng rác (màn nhập có nói).

## Cần xem tiếp
Nhập 93 giây cho gần 50.000 mục là lâu; trên điện thoại sẽ lâu hơn. Chưa đo phần nào chiếm thời gian.

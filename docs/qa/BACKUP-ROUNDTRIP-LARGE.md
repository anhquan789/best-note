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
Từ Q359 gói xuất được nén: bộ này còn 3,3 MB (trước 20,3 MB), nên trần 50 MB hiếm khi chặn; trần chặn trước với ghi chú dài là 100 MB sau giải nén. Đoạn dưới là số đo trước khi nén.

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

## Thời gian nhập (Q354)
### Tốn ở đâu (trước khi sửa)
Đo ở 1/5 quy mô (2.000 ghi chú, 4.000 sự kiện, 4.000 việc), tổng 30 giây:

| Phần | Thời gian | Mỗi mục |
|---|---|---|
| Ghi chú | khoảng 16 giây | 8 ms |
| Sự kiện | khoảng 7 giây | 1,6 ms |
| Việc | khoảng 6 giây | 1,6 ms |

Trong đó chạy SQL chỉ khoảng 8 giây, phần còn lại là phí của từng lượt gọi DB: mỗi ghi chú bị ghi ba lần (tạo, đặt màu, gắn thẻ), mỗi mục đọc kiểm trùng rồi mới ghi, và xếp hàng đồng bộ đọc lại dòng vừa ghi. Với 1.350 mục là 15.031 lượt gọi.

### Sửa
Kho Drift nhận cả lô 200 mục (ghi chú, sự kiện, việc, tờ họp), mã mới nên không cần đọc kiểm, mỗi mục vẫn xếp một thao tác tạo. Vẫn một giao dịch, vẫn báo tiến độ từng mục (theo đợt), dừng giữa chừng không còn gì.

| Toàn bộ dữ liệu | Trước | Sau |
|---|---|---|
| Nhập | 95 giây | 8,9 giây |
| Nhập hỏng gần cuối rồi hoàn lại | 96 giây | 9,5 giây |

Đo trên máy Linux 4 nhân, DB trong bộ nhớ. Trên điện thoại DB chạy ở isolate riêng nên số thật sẽ khác.

## Đồng bộ sau lượt nhập lớn (Q357)
Test: `app/test/data/sync/sync_after_large_import_test.dart` (khoảng 7.000 thao tác, đứt mạng giữa chừng, mất phản hồi sau khi máy chủ đã ghi).

Đo phần cục bộ của việc đẩy (kho giả trong bộ nhớ, không có mạng): 2.000 thao tác 0,8 giây, 8.000 thao tác 2,6 giây, 30.000 thao tác 19 giây. Tăng nhanh hơn tuyến tính vì mỗi đợt tìm thao tác sẵn sàng trên cả hàng đợi, nhưng nhỏ so với thời gian mạng thật. Chưa đo trên Firestore thật hay emulator.

### Lượt ghi so với hạn mức
Mỗi mục nhập là đúng một lượt ghi; ghi chú, sự kiện và việc thêm một lượt đọc (test đếm). Con số này chưa gồm lượt đọc do Rules kiểm quyền và lượt chạy Functions.

| Lượt nhập | Lượt ghi | So với mức miễn phí 20.000 lượt ghi mỗi ngày của cả project |
|---|---|---|
| 10.000 ghi chú và 10.000 sự kiện | khoảng 20.000 (thêm một lượt cho mỗi tờ họp) | dùng hết |
| Bộ Q351 (khoảng 50.000 mục) | hơn 50.000 | gấp hơn 2,5 lần |

Project ở gói Blaze nên vượt mức không bị dừng mà tính tiền theo mức dùng; chủ dự án nên đặt cảnh báo ngân sách trước khi mở đồng bộ cho người dùng.

Đẩy hàng đợi (Q363): với 30.000 thao tác chờ, ba màn đồng bộ trước đây đọc cả hàng sau mỗi đợt đẩy (khoảng 0,45 giây mỗi lần trên máy Linux 4 nhân); nay đọc 200 thao tác đầu (khoảng 15 ms). Màn Lịch ngoại tuyến đọc thêm 200 thao tác sự kiện đầu và đếm số sự kiện chờ bằng một câu SQL.

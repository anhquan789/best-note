# Gói xuất được nén (Q359)

## Mục tiêu
Thư viện lớn vẫn xuất ra tệp đủ nhỏ để nhập lại: trần 50 MB tính trên tệp, nay tệp được nén.

## Cách hoạt động
- "Xuất dữ liệu" nén từng tệp trong gói zip (deflate). Gói cũ không nén vẫn nhập được.
- "Dung lượng ước tính" là cỡ tệp sau nén.
- Hai trần của bộ nhập giữ nguyên: tệp 50 MB, phần giải nén 100 MB. Vượt 100 MB thì màn xuất báo trước và vẫn cho tạo tệp.
- Bản cứu dữ liệu (khi DB hỏng) giữ như cũ, không nén.

## Số đo
| | Trước | Sau |
|---|---|---|
| Tệp của bộ Q351 (khoảng 50.000 mục) | 20,3 MB | 3,3 MB |
| 10.000 ghi chú: ước tính (tổng / khựng) | 669 / 186 ms | 1.174 / 177 ms |
| 10.000 ghi chú: tạo tệp (tổng / khựng) | 744 / 243 ms | 1.153 / 180 ms |

Nén tốn thêm thời gian, chạy ở isolate khác nên giao diện không khựng thêm.

## Ảnh chụp
![Sáng](screenshots/compressed-backup-light.png)
![Tối](screenshots/compressed-backup-dark.png)

## Kiểm thử
- `app/test/export/compressed_backup_test.dart`

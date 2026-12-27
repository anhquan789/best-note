# Xuất dữ liệu: báo trước phần không nhập lại được (Q345)

> Nhánh: `feat/export-import-limits`

## Mục tiêu
Trước khi tạo tệp xuất, người dùng biết phần nào của tệp sẽ không nhập lại được vào Best Note. Vẫn tạo được tệp.

## Cách hoạt động
- Màn "Xuất dữ liệu" kiểm lại mỗi khi đổi mục xuất hoặc định dạng, dùng chung hằng số với bộ nhập.
- Không vượt gì thì không hiện gì. Vượt thì một khối cảnh báo, mỗi phần một dòng.

| Phần | Mức mỗi lần nhập | Khi vượt |
|---|---|---|
| Ghi chú | 10.000 | cả tệp không nhập được |
| Sự kiện, việc | 20.000 | cả tệp không nhập được (chỉ tính khi tệp có JSON) |
| Mẫu | 500 | cả tệp không nhập được (chỉ tính khi tệp có JSON) |
| Số tệp trong gói zip | 25.000 | cả tệp không nhập được |
| Một ghi chú | 900 KB | riêng ghi chú đó bị bỏ qua |

Giới hạn dung lượng tệp 50 MB đã có cảnh báo riêng từ trước.

## Ảnh chụp
![Sáng](screenshots/export-limits-light.png)
![Tối](screenshots/export-limits-dark.png)

## Kiểm thử
- `app/test/export/import_limits_test.dart`: mỗi ngưỡng ở đúng mức và mức + 1, đối chiếu bằng chính bộ nhập.
- `app/test/settings/export_limits_page_test.dart`: vi/en/ja, vẫn bấm xuất được, đổi lựa chọn thì kiểm lại.

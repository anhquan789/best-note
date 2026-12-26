# Màn Thư mục đếm ghi chú thật

> Nhánh: `fix/folders-real-count` · Ngày: 2026-12-25 · Issue #624

## Mục tiêu
"Không thư mục" và "Tất cả ghi chú" là số thật, không phải số mẫu 4 của prototype.

## Cách hoạt động
- Đếm từ danh sách ghi chú đang hoạt động (không gồm thùng rác).
- Ghi chú chưa tải xong hoặc tải lỗi: không ghi số.
- Số của từng thư mục giữ như cũ (kho dữ liệu tự đếm).

## Ảnh chụp
![Mặc định (sáng)](screenshots/folders_default_light.png)
![Mặc định (tối)](screenshots/folders_default_dark.png)
![Đang tải (sáng)](screenshots/folders_loading_light.png)
![Đang tải (tối)](screenshots/folders_loading_dark.png)

## Kiểm thử
`app/test/folders/folders_real_count_test.dart`: đếm đúng, rỗng, đang tải, lỗi.

## Ghi chú / việc còn lại
Quét số/dữ liệu mẫu khác trong `app/lib`: bước xóa tài khoản còn là màn mẫu (#631). Tranh ở màn chào mừng dùng tên mẫu (tranh minh họa).

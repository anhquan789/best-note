# Ẩn màn thử và bỏ tên mẫu ở lời mời

> Nhánh: `fix/hide-demo-screens` · Ngày: 2026-12-26 · Q282

## Mục tiêu
Bản phát hành không đưa người dùng tới màn dùng dữ liệu bịa, và lời mời không hiện tên, email mẫu.

## Cách hoạt động
- `day-done`, `ime-lab`, `merge-lab` không có trong Cài đặt và tìm kiếm cài đặt ở bản phát hành; mở thẳng đường dẫn thì về `/settings` (hoặc `/calendar` với `day-done`). Bản gỡ lỗi giữ nguyên.
- `Invite` mặc định rỗng; dữ liệu mẫu chuyển vào kho giả. Thiếu tên người mời hoặc email thì màn lời mời dùng câu trung tính (vi/en/ja).

## Ảnh chụp
Ảnh dựng bằng test widget với phông của ứng dụng (không phải ảnh simulator).

![Cài đặt bản phát hành, sáng](screenshots/cai-dat-tro-giup-sang.png)
![Cài đặt bản phát hành, tối](screenshots/cai-dat-tro-giup-toi.png)
![Lời mời hết hạn không có tên, sáng](screenshots/loi-moi-het-han-sang.png)
![Lời mời hết hạn không có tên, tối](screenshots/loi-moi-het-han-toi.png)

## Kiểm thử
- `app/test/core/release_demo_screens_test.dart`, `app/test/workspace/join_neutral_test.dart`.

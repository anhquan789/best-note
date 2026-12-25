# Thư mục và thẻ tự cập nhật

> Nhánh: `fix/folders-tags-refresh` · Ngày: 2026-12-25

## Mục tiêu
Số ghi chú của từng thư mục đổi theo khi ghi chú được thêm, chuyển, xóa; thư mục và thẻ kéo từ máy chủ về tự hiện.

## Cách hoạt động
- `foldersProvider` và `tagsProvider` nghe `localWriteTickProvider` và đọc lại ngầm, không quay về khung xương.
- Kéo không gian cá nhân có thay đổi nay cũng báo cho các danh sách (trước đây chỉ không gian chung báo).
- Tạo trùng lúc đang đọc lại không hiện hai bản; lỗi ghi vẫn hoàn lại.

## Ảnh chụp
Giao diện không đổi.
![Thư mục (sáng)](screenshots/folders_default_light.png)
![Thư mục (tối)](screenshots/folders_default_dark.png)

## Kiểm thử
`app/test/data/providers/folders_tags_refresh_test.dart` (Drift thật, máy chủ giả).

## Ghi chú / việc còn lại
| Provider đọc DB cục bộ | Tự đọc lại? |
| --- | --- |
| Ghi chú | Có (từ trước) |
| Thư mục, thẻ | Có (nhánh này) |
| Lịch, việc, mẫu ghi chú, thùng rác | Chưa (#635) |

Màn Ghi chú vẫn dựng lại khung xương trong một nhịp khi đọc lại, như trước.

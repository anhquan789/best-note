# "Quay lại" ở Cài đặt không gian làm việc về đúng chỗ (Q397)

> Nhánh `fix/ws-settings-back` · 2026-12-28 · Tìm ra bởi bộ duyệt nút chết (Q397). Không đổi chữ, không đổi giao diện: không có ảnh chụp màn.

## Lỗi
Ở `/settings/workspace`, nút **Quay lại** có đường lui (`fallbackRoute`) trỏ chính `/settings/workspace`. Khi trang này là trang duy nhất trong ngăn xếp (mở từ liên kết, khôi phục sau khi app bị tắt) thì nút không có chỗ để pop và "đi" tới chính nó: bấm không thấy gì xảy ra.

## Sửa
Đường lui là `/settings`. Các trang con (chuyển quyền, vai trò, chi tiết thành viên, xóa, rời) vẫn lui về `/settings/workspace` như cũ.

## Bài kiểm
`test/workspace/ws_settings_rows_wired_test.dart`: mở thẳng `/settings/workspace`, bấm Quay lại, phải sang `/settings` (đỏ trước).

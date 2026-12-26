# Cài đặt: chip nhanh đúng thứ tự prototype và làm đúng việc

> Nhánh: `feat/settings-quick-chips` · Ngày: 2026-12-13 · PR: Q129 · Gói: WP-19 · Màn: `SCR-SET-HOME` (prototype `screens/09-settings-plans/set-home.html`), mục #20 của `docs/features/parity-audit-1/README.md`

## Mục tiêu
Prototype có hàng chip nhanh "Chữ lớn, Tối, Gói, Xuất dữ liệu". App có đủ bốn chip nhưng xếp "Tối, Chữ lớn, Gói, Xuất dữ liệu", và hai chip "Gói", "Xuất dữ liệu" chỉ hiện thông báo "sắp có" chứ không đi đâu.

## Thay đổi
- Đổi thứ tự thành **Chữ lớn, Tối, Gói, Xuất dữ liệu** (khóa `quick-large`, `quick-dark`, `quick-plan`, `quick-export`).
- "Gói" mở `/settings/plan`; "Xuất dữ liệu" mở `/settings/export` (màn xuất dữ liệu sẵn có). Bỏ thông báo "sắp có".
- Semantics: chip bật/tắt (Chữ lớn, Tối) khai trạng thái bật cả khi đang tắt (`toggled` true/false); chip điều hướng (Gói, Xuất dữ liệu) không khai trạng thái.
- Giữ điều kiện cũ: "Chữ lớn", "Gói" chỉ khi đã đăng nhập; "Xuất dữ liệu" chỉ cho chủ sở hữu; chưa đăng nhập chỉ còn "Tối". Chuỗi ARB và token sẵn có, không thêm mới.
- Lưu ý: chip "Xuất dữ liệu" hiện ở prototype cho mọi vai trò, app giữ giới hạn chủ sở hữu như trước (không đổi quyền trong lát này).

## Ảnh chụp
Dựng bằng widget test ở 402×874 (chưa dùng simulator iPhone 17 Pro). Ở khung này chip thứ tư xuống dòng thứ hai.

| Ảnh | Sáng (đã bật "Chữ lớn") | Tối |
|---|---|---|
| Đầu Cài đặt | ![](screenshots/settings-quick-light-large-on.png) | ![](screenshots/settings-quick-dark.png) |

## Kiểm thử
`app/test/settings/settings_quick_chips_test.dart` (9 ca): đủ bốn chip đúng thứ tự (so theo hàng, cột); "Chữ lớn" bật/tắt 130% và Semantics; "Tối" đổi sáng/tối và Semantics; "Gói" và "Xuất dữ liệu" điều hướng đúng; điều kiện vai trò/đăng nhập; nhãn vi/en/ja; vùng chạm ≥ 44, tối và chữ 200% không tràn. Các test cài đặt cũ xanh.

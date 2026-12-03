<!-- Nhánh chức năng: feat/<tên-chức-năng> cắt từ staging, PR vào staging. Release: PR staging -> main. Xem docs/GIT-FLOW.md -->

## Loại PR
- [ ] Chức năng `feat/<tên>` → `staging`
- [ ] Sửa lỗi `fix/<tên>` → `staging`
- [ ] Hotfix `hotfix/<tên>` → `main` (sau đó merge ngược vào `staging`)
- [ ] Release `staging` → `main` (kèm tag `vX.Y.Z`)

## Mô tả
<!-- Làm gì, vì sao. -->

## Tài liệu và ảnh (bắt buộc với feat/*)
- [ ] `docs/features/<tên>/README.md` (mẫu: `docs/features/_TEMPLATE.md`)
- [ ] Ảnh chụp trong `docs/features/<tên>/screenshots/` (sáng + tối, mỗi ảnh ≤ 800 KB)

## Kiểm tra
- [ ] Test đỏ → xanh theo thứ tự commit (docs/GIT-FLOW.md mục 6)
- [ ] `flutter analyze`, `flutter test`, hai lệnh grep của skill `theme-consistency` đều sạch
- [ ] Không hardcode màu/bóng/bo góc/khoảng cách/cỡ chữ (dùng token)

## Thay đổi test (nếu có)
<!-- Chỉ khi một test sai thật: nêu lý do. Không được bớt/nới test của bước đỏ. -->

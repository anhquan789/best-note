# Icon ứng dụng BestMemo

> **ĐÃ HOÀN THÀNH — agent không cần đọc lại hay làm lại.** Chỉ mở file này khi phải đổi icon.

> Nhánh: `feat/app-icon` · Ngày: 2026-12-04 · PR: (xem PR của nhánh)

## Mục tiêu
Thay icon Flutter mặc định bằng icon BestMemo (chữ B, phương án R1) cho iOS và Android, cả ba flavor `dev`, `staging`, `prod`. Đổi icon sau này chỉ cần sửa SVG rồi chạy một lệnh.

## Cách hoạt động
- Nguồn duy nhất: `app/assets/icon/svg/` (do team lead cung cấp, không sửa tay). Quy tắc và bảng màu: `app/assets/icon/README.md`.
- Chạy lại toàn bộ: `cd app && ./scripts/icon/generate.sh` (cần `brew install librsvg`; chọn librsvg vì cài một lệnh, không cần Python/Cairo, hỗ trợ `evenodd`).
- Script sinh PNG vào `app/assets/icon/png/` (đã commit, người khác build không cần librsvg) và từ chối nếu icon đầy đủ/ảnh cửa hàng có kênh alpha.
- `flutter_launcher_icons` 0.14.4 (ghim chính xác) đọc `flutter_launcher_icons-{prod,dev,staging}.yaml`:
  - iOS: bộ `AppIcon-<flavor>` gồm sáng, tối, tinted; từng cấu hình build trong `project.pbxproj` trỏ tới bộ của flavor mình.
  - Android: adaptive icon + themed (monochrome) trong `src/<flavor>/res`; icon Flutter mặc định ở `main/res` và `AppIcon.appiconset` đã xóa.
- `dev` và `staging` dùng chung nền xanh mòng két để phân biệt với `prod` (chủ dự án đã chốt: bản dev là bản staging).

## Ảnh chụp
![Màn hình chính iOS (sáng): Best Note và Best Note Dev](screenshots/ios-home-light.jpg)
![Màn hình chính iOS (tối)](screenshots/ios-home-dark.jpg)

## Kiểm thử
- `flutter build ios --simulator` thành công cho `dev` và `prod`; `flutter build apk --flavor dev` thành công.
- Chưa chạy: build `staging`, build apk `prod`, ảnh Android Emulator và themed icons, ảnh iOS tinted.

## Ghi chú / việc còn lại
- Lệnh sinh lại là `scripts/icon/generate.sh` (project không có Makefile). `dev` và `staging` là cùng một bản màu xanh mòng két.
- Logo chữ "Best Note" (đã chốt phương án vòng hổ phách thay chữ o): `app/assets/logo/`, xem README ở đó. Chưa đưa vào app.
- Tên hiển thị "BestMemo" và bundle id không đổi (ngoài phạm vi); splash screen làm task riêng.

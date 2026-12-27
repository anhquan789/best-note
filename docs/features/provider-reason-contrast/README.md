# Dòng lý do trên nút Google/Apple bị khóa dễ đọc

> Nhánh: `fix/provider-reason-contrast` · Ngày: 2026-12-27 · PR: Q211

## Mục tiêu
Khi nút Google/Apple bị khóa (chưa cấu hình, thiết bị không hỗ trợ), dòng lý do bên dưới không còn mờ theo nút (`Opacity .55`, chỉ ~3:1 trên nền trắng) mà đạt tương phản 4,5:1 ở sáng và tối.

## Cách hoạt động
- `ProviderButton`: bỏ `Opacity` bao cả nút; chỉ dấu hãng và nhãn mờ khi khóa. Dòng lý do giữ nguyên màu chữ của nút (`BrandPalette`).
- Trình đọc màn hình: nhãn vẫn là "nhãn. lý do" (đã có), `enabled: false`.

## Ảnh chụp
![Khóa (sáng)](screenshots/login-providers-unavailable-light.png)
![Khóa (tối)](screenshots/login-providers-unavailable-dark.png)

## Kiểm thử
- `app/test/auth/provider_reason_contrast_test.dart`: Google/Apple × sáng/tối, tương phản sau mọi lớp Opacity ≥ 4,5:1; semantics chứa lý do.

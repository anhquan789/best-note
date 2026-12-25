# Đăng nhập trung thực khi chưa có đăng nhập đám mây

> ⚠ **Ảnh lỗi thời** — màn đăng nhập hiện tại có Google/Apple thật trong một khối duy nhất: xem `docs/features/auth-providers/screenshots/login-providers-ready-*.png` và `docs/features/login-cleanup/`. Ảnh dưới đây chỉ giữ để tham khảo lịch sử.

> Nhánh: `fix/login-local-mode-honest` · Ngày: 2026-12-15 · PR: Q147 (ƯU TIÊN CAO) · R0 của `docs/REALITY-CHECK.md`, hậu quả của Q145 (#430)

## Vấn đề
Sau Q145, ở release hai nút "Đăng nhập bằng Google/Apple" thật ra chỉ tạo phiên cục bộ (`LocalAuthRepository`), dễ làm người dùng tưởng đã đăng nhập đám mây.

## Thay đổi
- `localAuthModeProvider` (`auth_providers.dart`): true khi `authRepositoryProvider` là phiên cục bộ (release chưa có Firebase).
- `LoginPage`: ở chế độ cục bộ **ẩn** hai nút Google/Apple và dòng "Không cần tạo mật khẩu…", chỉ hiện một nút **"Dùng trên máy này"** (`login-local`) kèm một dòng giải thích (`login-local-note`): ghi chú và dữ liệu ở lại trong máy, chưa đồng bộ lên đám mây, đăng nhập tài khoản sẽ có khi hỗ trợ đồng bộ. Nút tạo phiên cục bộ rồi sang bước đồng ý như luồng cũ.
- debug/dev/staging (và test) không đổi: vẫn đủ nút Google và Apple.
- ARB vi/en/ja: `authLoginLocalButton`, `authLoginLocalNote`; chỉ dùng token.
- Ghi chú còn lại: dòng dẫn "Đăng nhập để cả team cùng xem lịch và ghi chú." ở đầu màn vẫn là câu chung của luồng đăng nhập; đổi câu này cho chế độ cục bộ là việc nhỏ có thể làm kèm khi có đăng nhập Firebase (Q148).

## Ảnh chụp
Dựng bằng widget test ở 402×874 (chưa dùng simulator iPhone 17 Pro).

| Ảnh | Sáng | Tối |
|---|---|---|
| Release (phiên cục bộ): chỉ "Dùng trên máy này" | ![](screenshots/login-local-light.png) | ![](screenshots/login-local-dark.png) |
| Không phải release: giữ Google/Apple | ![](screenshots/login-cloud-light.png) | |

## Kiểm thử
`app/test/auth/login_local_mode_test.dart` (9 ca): `localAuthModeProvider`; ở release không còn chữ Google/Apple, có nút và dòng giải thích; chạm nút tạo phiên cục bộ và sang `/consent`; không phải release vẫn đủ nút cũ; luồng `/login` → nút → đồng ý → `/notes` không có ngoại lệ; nhãn en/ja; tối, chữ 200% không tràn, nút ≥ 44. Ca mở app ở release của Q145 đổi sang chạm nút mới (commit `test(fix)`).

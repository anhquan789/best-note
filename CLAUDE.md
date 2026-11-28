# best-note

Monorepo: `app/` (Flutter), `design/prototype/` (prototype HTML/CSS), `docs/`.

## Theme (bắt buộc)
- Toàn dự án dùng **một bộ theme/token duy nhất**: `design/prototype/assets/css/tokens.css` (gốc) ↔ `app/lib/core/theme/tokens.dart` + `app_theme.dart`.
- **Không được hardcode** màu (`Color(0x...)`, `Colors.*` trừ `transparent`, `#hex`, `rgb()`), bóng đổ, bo góc, khoảng cách, cỡ chữ trong màn hình/widget. Luôn dùng token (`context.tokens`, `AppTokens.*`, `var(--...)`).
- Cần giá trị chưa có thì thêm token (cả sáng và tối, cả CSS và Flutter), không tạo hằng cục bộ.
- Ngoại lệ duy nhất: màu thương hiệu bên thứ ba (Google/Apple/Zalo/LINE), gom một chỗ trong `brand_colors.dart` hoặc biến `--brand-*`.
- Chi tiết và lệnh kiểm tra: `.claude/skills/theme-consistency/SKILL.md`. Đọc skill này trước khi làm bất kỳ UI nào.

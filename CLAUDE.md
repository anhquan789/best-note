# best-note

Monorepo: `app/` (Flutter), `design/prototype/` (prototype HTML/CSS), `docs/`.

## Theme (bắt buộc)
- Toàn dự án dùng **một bộ theme/token duy nhất**: `design/prototype/assets/css/tokens.css` (gốc) ↔ `app/lib/core/theme/tokens.dart` + `app_theme.dart`.
- **Không được hardcode** màu (`Color(0x...)`, `Colors.*` trừ `transparent`, `#hex`, `rgb()`), bóng đổ, bo góc, khoảng cách, cỡ chữ trong màn hình/widget. Luôn dùng token (`context.tokens`, `AppTokens.*`, `var(--...)`).
- Cần giá trị chưa có thì thêm token (cả sáng và tối, cả CSS và Flutter), không tạo hằng cục bộ.
- Ngoại lệ duy nhất: màu thương hiệu bên thứ ba (Google/Apple/Zalo/LINE), gom một chỗ trong `brand_colors.dart` hoặc biến `--brand-*`.
- Chi tiết và lệnh kiểm tra: `.claude/skills/theme-consistency/SKILL.md`. Đọc skill này trước khi làm bất kỳ UI nào.

## Quy trình test trước, code sau (bắt buộc)
- Mọi task: nhánh từ `main` mới nhất, một PR một task, không xếp chồng PR.
- Thứ tự commit: (1) `test:` chỉ chứa test, chạy và thấy **fail** (dán kết quả vào PR); (2) `feat:` làm cho test qua; (3) `refactor:`.
- Test của bước 1 là bản đặc tả: không xóa, không nới `expect`. Test sai thật thì sửa ở commit riêng `test(fix):` kèm lý do trong PR.
- Cổng cuối: chạy lại nguyên các test của bước 1 ở commit cuối cùng với toàn bộ bộ test, `flutter analyze` và hai lệnh `grep` của skill theme.
- Logic quan trọng (múi giờ, RRULE, đồng bộ, phân quyền): chứng minh test có tác dụng bằng cách tạm làm sai mã và thấy test fail.
- Repository: bộ test hợp đồng dùng chung cho bản giả và bản thật. Đồng hồ, múi giờ, UUID, ngẫu nhiên, mạng đi qua provider thay được.
- Chi tiết, loại test theo từng việc và danh sách task còn lại: `docs/TASKS-TDD.md`.

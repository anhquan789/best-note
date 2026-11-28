---
name: theme-consistency
description: Quy tắc theme dùng chung cho best-note. Dùng khi tạo/sửa bất kỳ màn hình, widget Flutter hoặc màn hình prototype HTML/CSS nào có màu, bóng đổ, bo góc, khoảng cách, cỡ chữ. Cấm hardcode màu; mọi giá trị giao diện phải đến từ bộ token chung.
---

# Theme dùng chung — không hardcode

Toàn app (Flutter) và prototype (HTML/CSS) dùng **một bộ token duy nhất**. Không màn hình nào được tự định nghĩa bộ màu riêng.

## Nguồn sự thật
| Nơi | File |
|---|---|
| Prototype | `design/prototype/assets/css/tokens.css` (gốc) |
| Flutter | `app/lib/core/theme/tokens.dart` (`AppTokens`) và `app/lib/core/theme/app_theme.dart` (`buildTheme`) |

Prototype là gốc. Khi token đổi, sửa cả hai nơi trong cùng một thay đổi.

## Quy tắc bắt buộc
1. **Cấm hardcode màu** trong code màn hình/widget: `Color(0x...)`, `Colors.white/black/...` (Flutter) hoặc `#hex`, `rgb()`, `rgba()` (CSS/HTML). Ngoại lệ duy nhất: `Colors.transparent`.
2. Flutter: lấy màu qua `context.tokens` (`t.primary`, `t.ink`, `t.surface`, `t.line`, `t.eventColors[i]`...) hoặc `Theme.of(context).colorScheme`. Khoảng cách, bo góc, vùng chạm dùng `AppTokens.s*`, `AppTokens.r*`, `AppTokens.touch`.
3. CSS/HTML: chỉ dùng biến trong `tokens.css` (`var(--primary)`, `var(--s4)`, `var(--r-md)`, `var(--t-sm)`...). Không viết `style="color:#..."`.
4. Cần màu/bóng/kích thước chưa có: **thêm token mới** vào `tokens.css` và `AppTokens` (cả light và dark), rồi dùng token đó. Không tạo hằng màu cục bộ trong file màn hình.
5. Mọi token màu phải có cả bản **sáng và tối**. Màn hình phải đúng ở cả hai chế độ.
6. Bóng đổ, chữ trên nền màu (on-color), màu overlay cũng là token (ví dụ `shadow`, `onColor`), không viết `Color(0x1F14181C)` hay `Colors.white` tại chỗ dùng.
7. Không tự tạo `ThemeData` hay `ColorScheme` ở màn hình. Chỉ `buildTheme()` được tạo.
8. Màu theo dữ liệu người dùng (màu workspace, màu sự kiện, avatar) lấy từ `eventColors` hoặc từ dữ liệu, không ghi cứng trong widget.

## Ngoại lệ được phép (phải gom một chỗ)
Màu thương hiệu bên thứ ba bắt buộc theo guideline (Google, Apple, Zalo, LINE) được khai báo **một lần** trong file riêng, có comment nêu lý do (Flutter: `app/lib/core/theme/brand_colors.dart`; CSS: khai báo biến `--brand-*` trong `tokens.css`). Màn hình chỉ tham chiếu tên đó.

## Kiểm tra trước khi hoàn thành
Chạy từ gốc repo, kết quả phải rỗng (ngoài các file nguồn token):
```bash
grep -rnE 'Color\(0x|Colors\.(?!transparent)' app/lib --include=*.dart -P | grep -vE 'core/theme/(tokens|brand_colors)\.dart'
grep -rnE '#[0-9a-fA-F]{3,8}\b|rgba?\(' design/prototype/screens
```
Nếu có kết quả, thay bằng token hoặc thêm token theo mục 4. Không được bỏ qua kiểm tra.

# Bộ quét token phía Flutter: kết quả kiểm và bánh cóc cho ngoài `lib/features`

> Nhánh: `test/flutter-token-scan-ratchet` · Ngày: 2026-12-12 · PR: Q107 · Gói: WP-19 (nối Q101/Q104) · Không đổi `app/lib` và không đổi giao diện.

## Kết quả kiểm `app/test/` (đã có sẵn gì)
| Quy tắc CLAUDE.md | Test sẵn có | Phạm vi | Vi phạm đo được |
|---|---|---|---|
| Màu: `Color(0x`, `Color.fromARGB/fromRGBO/from`, `Colors.*` (trừ `transparent`) | `test/theme_test.dart` | toàn bộ `lib/` trừ `tokens.dart`, `brand_colors.dart` | 0, không có ngoại lệ |
| Cỡ chữ `fontSize: <số>` | `test/core/features_no_magic_font_size_test.dart` | `lib/features` | 0 (đo thêm `lib/core`, `lib/data`: cũng 0) |
| Cỡ chữ `ts(màu, <số>)` | cùng tệp | `lib/features` và `lib/core/widgets` | 0 |
| `SizedBox` width/height, `EdgeInsets*`, `Radius.circular`/`BorderRadius.circular` số cứng | `test/core/features_no_magic_spacing_test.dart` | **chỉ `lib/features`** | 0 trong `lib/features` |
| Thời lượng/đường cong hiệu ứng | `theme_test.dart` | `lib/` trừ `data/` | 0 |

Khoảng trống: bộ quét khoảng cách/bo góc không chạy ngoài `lib/features`. Đo thử bằng chính bộ dò đó: `lib/core/widgets` **204** chỗ, `lib/core/router/app_shell.dart` **4** chỗ, `lib/data` 0. Tổng **208 chỗ ở 13 tệp** (bảng chi tiết nằm trong test), vì thế không bật bộ quét "sạch hoàn toàn" được.

## Thay đổi
Thêm `app/test/core/core_no_magic_spacing_ratchet_test.dart`: quét mọi tệp ngoài `lib/features` (trừ `core/theme/tokens.dart`, nơi định nghĩa token) bằng cùng bộ dò `magicSpacing`, theo kiểu bánh cóc như Q101/Q104:
- mỗi tệp có **trần** riêng (`_existing`, kèm lý do); vượt trần thì đỏ, tệp mới ngoài danh sách phải sạch;
- ít hơn trần cũng đỏ (phải hạ trần, tệp về 0 thì xóa khỏi danh sách), tức là chống ngoại lệ thừa;
- tổng trần cố định 208, không được tăng.
Không sửa hàng loạt 208 chỗ vi phạm; dọn dần ở các PR riêng (mỗi PR hạ trần của tệp mình sửa).

## Ảnh chụp
Chỉ thêm test, không có giao diện nên không có ảnh.

## Kiểm thử
- Test mới xanh; `flutter analyze --no-pub lib test` không còn dòng nào.
- Chèn thử vào `lib/core/widgets/skeleton.dart`: `const _probe = Color(0xFF000000);` làm `theme_test.dart` **đỏ** (chỉ ra `skeleton.dart:49`); thêm `SizedBox(height: 9)` làm test bánh cóc **đỏ** (đo 8, trần 7). Đã hoàn tác, không commit.

## Ghi chú / việc còn lại
- Dọn 208 chỗ (ưu tiên `member_widgets.dart` 40, `share_note_sheet.dart` 51, `logout_sheet.dart` 29): mỗi PR đổi sang `AppTokens.*` rồi hạ trần; khi hết thì bỏ bánh cóc và mở rộng bộ quét gốc ra toàn `lib/`.

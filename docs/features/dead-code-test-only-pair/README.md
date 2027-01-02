# Xử lý hai mục "test_only" của dead_code_scan

> Nhánh: `chore/dead-code-test-only-pair` · Ngày: 2026-12-13 · PR: Q113 · Gói: WP-19 (sau Q109) · Không đổi hành vi, không đổi giao diện.

## Mục tiêu
`python3 tool/dead_code_scan.py --check --require-wp` liệt kê hai mục chỉ có test tham chiếu mà chưa nằm trong `tool/dead_code_allow.txt`. Quyết định từng mục: nối, xóa hoặc cho vào danh sách ngoại lệ.

## Quyết định
| Mục | Cách chọn | Vì sao |
|---|---|---|
| `setupDoneProvider` (`data/providers/scoped_settings_providers.dart`) | **(b) xóa** | Chỉ là vỏ mỏng của `setupDone(...)`, không màn nào dùng. Gợi ý thiết lập lần đầu của Q81 (`core/widgets/setup_offer.dart`) đọc `shouldOfferSetup(ref.read(scopedSettingsProvider))`, tức đã đi đường khác và cần cả cờ "đã gợi ý", nên không có chỗ để nối. Bằng chứng không mất logic: `setupDone` (`data/settings/setup_flow.dart`) vẫn còn và vẫn được `shouldOfferSetup` gọi. `setup_page_test.dart` (4 chỗ) đổi cách đọc sang `setupDone(c.read(scopedSettingsProvider))`, các giả thuyết giữ nguyên, 5/5 test xanh. |
| `resolveWall` (`data/calendar/event_time.dart:23`) | **(c) thêm ngoại lệ** (WP-08, `SCR-CAL-TIME`) | Sau Q109 bảng chọn giờ dùng `snapOutOfGap`/`isInGap` cho giờ nhảy nên không còn nơi gọi. Nhưng hàm này là chỗ duy nhất phân biệt giờ **mơ hồ** (giờ xảy ra hai lần khi đồng hồ lùi; chọn lần đầu) và chưa có đường nào khác; xóa sẽ bỏ mất phân loại đó cùng `WallKind`/`WallResolution` và 8 ca test. Việc thông báo giờ mơ hồ ở bảng chọn giờ là hành vi mới nên không làm ở PR này. Điều kiện mở khóa ghi trong mục: bảng chọn giờ báo giờ mơ hồ vào ngày lùi giờ mùa đông. |

## Ảnh chụp
Không đổi giao diện nên không có ảnh.

## Kiểm thử
- `python3 tool/dead_code_scan.py --check --require-wp` xanh: hai mục không còn ở nhóm "test_only" (một mục xóa, một mục vào nhóm "allowed").
- `python3 tool/tests/dead_code_allow_guard_test.py` xanh; `flutter test` các test bị chạm (`test/settings_more2`) xanh.

## Ghi chú / việc còn lại
Có thể mở một việc nhỏ: bảng chọn giờ báo giờ mơ hồ bằng `resolveWall` (kèm chuỗi ARB vi/en/ja và test) để mở khóa mục ngoại lệ.

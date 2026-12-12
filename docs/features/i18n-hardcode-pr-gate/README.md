# Rà chỗ hở của bộ quét chuỗi cứng và thêm quét còn thiếu

> Nhánh: `test/i18n-hardcode-pr-gate` · Ngày: 2026-12-13 · PR: Q111 · Gói: WP-18 · Chỉ thêm test; không đổi giao diện, không sửa `app/lib`.

## Mục tiêu
Kiểm xem thư mục nào của `app/lib` chưa thuộc bộ quét "không chuỗi có dấu tiếng Việt/chữ Nhật cứng" nào, và bịt chỗ hở nếu có.

## Bảng: thư mục `app/lib` và test quét từng thư mục
| Thư mục / tệp | Test quét | Ngoại lệ |
|---|---|---|
| `lib/features/**` | `test/l10n/features_no_hardcoded_strings_test.dart` | 2 tệp dữ liệu mẫu (kèm lý do); tên ngôn ngữ tự gọi ở 6 tệp, chỉ miễn đúng dòng |
| `lib/core/widgets/**` | cùng tệp trên (và `data_core_…`) | không |
| `lib/core/**` (trừ `widgets`) | `test/l10n/data_core_no_hardcoded_strings_test.dart` (Q61) | 5 tệp có lý do (`app_env`, `calendar_labels`, `quick_parse`, `rrule`, `text_fold`) |
| `lib/data/**` | `data_core_no_hardcoded_strings_test.dart` (Q61) | 23 tệp có lý do; bỏ `data/fake/` (dữ liệu mẫu, 22 tệp) và `*.g.dart` |
| `lib/main.dart`, `main_dev.dart`, `main_staging.dart`, `main_prod.dart`, `bootstrap.dart` | **chưa có** → nay `test/l10n/root_l10n_no_hardcoded_strings_test.dart` | không (đo 0 vi phạm) |
| `lib/l10n/*.dart` viết tay (10 tệp: `admin_l10n`, `collab_l10n`, `error_l10n`, `flows_l10n`, `formats`, `l10n`, `note_text_l10n`, `privacy_l10n`, `role_l10n`) | **chưa có** → nay `root_l10n_no_hardcoded_strings_test.dart` | `error_l10n.dart` trần 3 (kèm lý do) |
| `lib/l10n/app_localizations*.dart` | không quét (tệp sinh mã từ ARB, nơi chữ Việt/Nhật được phép nằm) | tệp sinh mã |

Kết luận: **có chỗ hở** ở hai nhóm cuối (15 tệp). Đo bằng cùng bộ dò `hardcodedStrings`: `main*.dart`/`bootstrap.dart` 0 vi phạm; các trợ giúp `lib/l10n` chỉ có `error_l10n.dart` 3 dòng, là các biểu thức chính quy khớp thông báo lỗi cũ bằng tiếng Việt để dịch lại (không hiện cho người dùng), ghi thành ngoại lệ có lý do.

## Thay đổi
Thêm `app/test/l10n/root_l10n_no_hardcoded_strings_test.dart` quét hai nhóm hở theo kiểu bánh cóc: tệp ngoài danh sách phải sạch; tệp trong danh sách có trần kèm lý do, vượt trần thì đỏ, ít hơn trần cũng đỏ (phải hạ). Không sửa hàng loạt chuỗi có sẵn (không có gì phải sửa).

## Ảnh chụp
Chỉ thêm test, không có giao diện nên không có ảnh.

## Kiểm thử
- Test mới 5 ca xanh. Chèn thử `const _probe = 'Xin chào';` vào `lib/main.dart` và `const _probe2 = 'Quản trị viên';` vào `lib/l10n/role_l10n.dart` làm test **đỏ** (báo `main.dart 1 > 0` và `l10n/role_l10n.dart 1 > 0`); đã hoàn tác, không commit.
- Hai bộ quét cũ không đổi.

## Ghi chú / việc còn lại
`data/fake/` vẫn được bỏ qua có chủ đích (dữ liệu mẫu). Nếu sau này thêm thư mục mới ở `lib/` ngoài ba nhóm đã quét, test `chọn đúng tệp thuộc chỗ hở` không tự phủ nó: cần thêm vào bảng và bộ quét.

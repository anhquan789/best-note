# Q61 lát 1: nhật ký cài đặt theo ngôn ngữ (chữ ở tầng `data/`)

> Nhánh: `feat/i18n-data-layer-1` · Ngày: 2026-12-11 · PR: xem PR của nhánh này

Q61 (WP-18 lát 5) là việc lớn nên làm theo lát. Lát 1: `data/settings/settings_log.dart` (~50 chuỗi).

## Thay đổi
- `settingLabel(id)` và `settingValueLabel(id, v)` (tên và giá trị cài đặt bằng tiếng Việt cứng) **bị xóa khỏi tầng dữ liệu**. Màn Nhật ký cài đặt dùng `context.l10n.settingsMoreLabel(id)` (đã có từ #241) và hàm mới `context.l10n.settingsLogValue(id, v)` ở `features/settings/settings_l10n.dart`: bật/tắt, màu nhấn, mật độ, bo góc, tay thuận, cử chỉ vuốt/nhấn giữ/nút +, số ngày giữ thùng rác, số tháng lịch giữ sẵn, tên ngôn ngữ viết bằng chính ngôn ngữ đó. Gần hết dùng lại khóa ARB đã có của các màn Cài đặt; thêm một khóa `settingsLogDays` (có số nhiều ở en).
- Mã cài đặt lạ hiện chính mã (không rơi về tiếng Việt âm thầm); giá trị lạ hiện nguyên văn như trước.
- Trong dữ liệu **không có chuỗi nào được lưu** ở lát này nên không có chuỗi nào phải "chốt theo ngôn ngữ lúc tạo".

## Kiểm thử
- `features_no_hardcoded_strings_test.dart`: quét thêm `lib/data/settings/**`; ngoại lệ có lý do duy nhất là `setting_scopes.dart` (thông báo `ArgumentError` cho lập trình viên); tên ngôn ngữ tự gọi ở `settings_l10n.dart` được miễn đúng dòng như các tệp ngôn ngữ khác.
- `test/settings_more2/settings_log_test.dart`: hai bài cũ chuyển sang API mới (`settingsMoreLabel`, `settingsLogValue`), **giữ nguyên mọi kỳ vọng tiếng Việt** (Bật, Mặc định, Màu 3, Thoáng, 56dp, Ghi nhanh, nguyên văn khi lạ); thêm bài chứng minh mọi cài đặt đã biết có nhãn vi/en/ja không rơi về mã và giá trị đổi theo ngôn ngữ (`30 ngày` / `30 days` / `30日`, `オン`, …). Commit `test:` đi trước và đỏ trên mã cũ.

## Ảnh chụp
Tiếng Nhật, iPhone 17 Pro, sáng và tối: Nhật ký cài đặt với 7 dòng mẫu (số ngày, mật độ, nút +, phản hồi rung, màu nhấn, số tháng, ngôn ngữ); tên cài đặt, phạm vi và cả giá trị cũ → mới đều theo tiếng Nhật.
![Nhật ký cài đặt (ja, sáng)](screenshots/settings-log-ja-light.png)
![Nhật ký cài đặt (ja, tối)](screenshots/settings-log-ja-dark.png)

## Còn lại của Q61 (các lát sau)
`builtin_templates` (mẫu ghi chú: chữ LƯU vào ghi chú nên chốt theo ngôn ngữ lúc tạo), `calendar_providers` và các `*_providers` (thông báo lỗi), `calendar_labels`, `workspace_role` (nhãn/mô tả/quyền), `workspace_rules`, `tasks_providers`, `json_export`; đổi `errMsg` và `noteTimeText` từ tra bảng theo chữ sang mã/giá trị có kiểu; mở rộng test quét sang `lib/data/**` và `lib/core/**`.

# Đa ngôn ngữ phần còn lại, đợt 7: Đồng bộ (Q56)

> Nhánh: `feat/i18n-rest-sync` · Ngày: 2026-12-09 · PR: xem PR của nhánh này

Hàng đợi Q56, WP-18 lát 4, đợt 7 (sau #224). **Q56 chưa hoàn tất.**

Màn hình: Trung tâm đồng bộ, Thay đổi chưa đồng bộ (hàng đợi), Gộp thay đổi (xung đột), Thay đổi bị từ chối.

## Mục tiêu
Chuyển toàn bộ chữ cứng của `lib/features/sync` (khoảng 150 chuỗi) sang ARB vi/en/ja, không đổi hành vi (tiếng Việt giữ nguyên).

## Cách hoạt động
- Thêm khóa tiền tố `sync*` vào `app/lib/l10n/app_{vi,en,ja}.arb`; số nhiều tiếng Anh dùng ICU `plural`.
- `sync_text.dart` (mô tả thao tác, tiêu đề trạng thái, "đồng bộ lần cuối") nhận `AppLocalizations` làm tham số đầu thay vì trả chữ Việt cứng; tên vai trò dùng `roleName` có sẵn.
- Nhãn "Hôm qua" do `formatNoteTime` trả về được đưa thành hằng `noteTimeYesterday` để đổi sang ngôn ngữ đang chọn.
- Chưa làm: thứ trong tuần ("T2".."CN") của `formatNoteTime` ở tầng `core/utils`, thuộc đợt tầng `data/`.

## Ảnh chụp
Tiếng Nhật (`ja`), iPhone 17 Pro, sáng và tối.
![Trung tâm đồng bộ (ja, sáng)](screenshots/center-ja-light.png)
![Trung tâm đồng bộ (ja, tối)](screenshots/center-ja-dark.png)
![Gộp thay đổi (ja, sáng)](screenshots/conflict-ja-light.png)
![Gộp thay đổi (ja, tối)](screenshots/conflict-ja-dark.png)
![Thay đổi bị từ chối (ja, sáng)](screenshots/rejected-ja-light.png)
![Thay đổi bị từ chối (ja, tối)](screenshots/rejected-ja-dark.png)

## Kiểm thử
- `features_no_hardcoded_strings_test.dart`: quét thêm `lib/features/sync`.
- `sync_ja_test.dart`: mô tả thao tác, số nhiều và "lần cuối" ở ba ngôn ngữ; bốn màn đồng bộ ở ja và en, chữ 200%, sáng/tối: không tràn, không còn chữ Việt.
- `sync_text_test.dart`: cập nhật theo chữ ký mới (vẫn khẳng định chữ Việt).

## Việc còn lại của Q56
`editor` (~400 chuỗi), `gcal`, `workspace/` (tạo, tham gia); nhãn vai trò; tầng `data/`; thanh điều hướng dưới; `repeat_text.dart`. Bản dịch en/ja là bản nháp, cần người bản ngữ rà lại trước khi phát hành.

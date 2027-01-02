# Q99: một số phiên bản cho mọi nơi

> Nhánh: `test/version-consistency-guard` · Ngày: 2026-12-12 · Gói: WP-19 (blocker "version lệch" của PR release) · Không đổi hành vi app, không đổi giao diện.

## Thay đổi
- Thêm `app/test/version_consistency_test.dart`: nguồn gốc là `version:` trong `app/pubspec.yaml` (phần trước dấu `+`); bắt buộc cùng số phiên bản ở:
  1. `appVersion` (`core/env/app_env.dart`, hằng duy nhất trong mã),
  2. mặc định của `CrashEnv.appVersion` (`data/providers/privacy_center_providers.dart`, gắn vào báo lỗi),
  3. mục mới nhất của `releaseNotes` (`features/settings/release_notes.dart`).
  Thêm test quét: không được chép tay chuỗi số phiên bản ở bất kỳ tệp nào khác trong `app/lib` (chỉ `app_env.dart` và `release_notes.dart` được ghi).
- **Gom về một hằng**: `CrashEnv` trước đây chép tay `'0.1.0'`; nay mặc định lấy từ `appVersion` (không đổi giá trị nên không đổi hành vi). Test `app_version_test.dart` hiện có (pubspec ↔ `appVersion`/`appBuild`) giữ nguyên.
- Không sửa nội dung `release_notes.dart` (Tech Lead làm khi phát hành).

## Kiểm tra bộ dò
- Test đơn vị của bộ dò: khớp hết thì sạch; lệch từng nơi cho đúng một thông báo nêu tệp; lệch cả ba cho ba thông báo.
- **Thử cố ý trên mã thật**: đổi `version:` ở `pubspec.yaml` sang `0.2.0+1` thì test đỏ với đủ ba dòng ("appVersion (app_env.dart) = 0.1.0, pubspec = 0.2.0", "CrashEnv…", "mục mới nhất của releaseNotes…"); đã hoàn tác. Trước khi gom hằng, test quét chép tay đỏ ở `privacy_center_providers.dart:23`.

## Khi phát hành bản mới
Đổi `version:` ở pubspec, đổi `appVersion` (và `appBuild`) ở `app_env.dart`, thêm mục mới nhất ở `release_notes.dart`; ba test (`version_consistency_test.dart`, `app_version_test.dart`) sẽ chỉ ra nơi nào còn sót. Lưu ý `app_version_test.dart` còn một dòng ghi cứng "đang phát hành là 0.1.0" cần cập nhật theo.

## Giới hạn
Chưa đọc phiên bản từ `package_info_plus` (còn TODO ở `app_env.dart`); khi nối thì bỏ hằng và hai test tương ứng.

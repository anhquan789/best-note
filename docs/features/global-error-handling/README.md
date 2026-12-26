# Q72: bắt lỗi toàn cục, nhật ký lỗi cục bộ và khối "Có lỗi xảy ra"

> Nhánh: `feat/global-error-handling` · Ngày: 2026-12-11 · Gói: WP-19/phát hành

## Vấn đề
`app/lib` chưa có `runZonedGuarded`, `FlutterError.onError` hay `PlatformDispatcher.onError`: lỗi chưa bắt làm sập app (Future/Timer) hoặc hiện màn đỏ của `ErrorWidget` (build) và không để lại dấu vết.

## Thay đổi
- `bootstrap` chạy trong `runGuarded` (vùng bảo vệ) và cài `installGlobalErrorHandling`: lỗi khung giao diện (build, callback), lỗi nền tảng (`PlatformDispatcher.onError`, trả "đã xử lý") và lỗi Future/Timer không bắt đều vào nhật ký, app không sập. Trình xử lý cũ vẫn được gọi (console); hàm cài đặt trả hàm gỡ.
- **Nhật ký cục bộ** `ErrorLog` (`data/errors/error_log.dart`): vòng **200 mục**, mỗi mục chỉ có nguồn (`flutter`/`platform`/`zone`), loại lỗi (tên kiểu, bỏ ký tự lạ, ≤80 ký tự), thời điểm UTC và màn (`screenOf`: đường dẫn bỏ truy vấn, đoạn có chữ số/quá dài/không phải chữ Latin thành `:id`). **Không** có thông điệp lỗi, ngăn xếp, tiêu đề/nội dung ghi chú, email, token. Lưu ở SharedPreferences (`pref.errorLog`), đọc hỏng thì rỗng.
- **Cổng `CrashReporter`** (`data/errors/crash_reporter.dart`): `LocalCrashReporter` ghi nhật ký (không bao giờ ném); Crashlytics sẽ là một bản cài đặt khác sau khi có Firebase (TODO(M0)). `errorLogProvider`/`crashReporterProvider` trong `error_providers.dart`.
- **Khối "Có lỗi xảy ra"** (`core/widgets/app_error_block.dart`) thay `ErrorWidget`: chữ ARB vi/en/ja (`crashBlock*`), màu theo token, nút Thử lại (`router.refresh`) và Về Ghi chú khi có router; dựng được cả khi lỗi ở tầng trên theme/ngôn ngữ (rơi về tiếng Việt, kiểu mặc định).

## Kiểm thử
- `test/errors/error_log_test.dart`: vòng 200, JSON khứ hồi và dữ liệu hỏng, `screenOf`, **bơm chuỗi "BÍ-MẬT-123", email và token vào thông điệp lỗi, ngăn xếp và đường dẫn rồi khẳng định nhật ký (và bản lưu) không chứa chúng**, `currentScreen` ném lỗi vẫn ghi.
- `test/errors/global_errors_test.dart`: lỗi trong build (hiện khối lỗi, vào nhật ký), lỗi trong callback, lỗi nền tảng, Future không bắt trong vùng bảo vệ, gỡ cài đặt trả lại trình xử lý cũ; khối lỗi vi/en/ja × sáng/tối ở chữ 200% không tràn.
- Bộ quét chuỗi cứng (`core/widgets`) và test quét ARB mồ côi vẫn xanh; độ phủ dòng mới ở `data/` đạt ngưỡng.

## Ảnh chụp
Khối lỗi trên màn cố ý ném lỗi trong build (iPhone 17 Pro), tiếng Nhật và tiếng Việt, sáng và tối:
| | Sáng | Tối |
|---|---|---|
| ja | ![ja sáng](screenshots/error-block-ja-light.png) | ![ja tối](screenshots/error-block-ja-dark.png) |
| vi | ![vi sáng](screenshots/error-block-vi-light.png) | ![vi tối](screenshots/error-block-vi-dark.png) |

## Giới hạn
Chưa có màn xem nhật ký lỗi và chưa gửi đi đâu (chờ Firebase/Crashlytics và đồng ý của người dùng theo quy tắc quyền riêng tư hiện có). Nút Thử lại gọi `router.refresh()`: dựng lại màn hiện tại.

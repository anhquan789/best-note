# Nền tảng đa ngôn ngữ (vi/en/ja)

> Nhánh: `feat/i18n-foundation` · Ngày: 2026-12-07 · PR: xem PR của nhánh này

Mã màn hình: `SCR-SET-LANG` (Ngôn ngữ), `SCR-SET-ABOUT` (Giới thiệu và phiên bản), `SCR-SET-HELP` (Trợ giúp), tiêu đề và ô tìm của `SCR-SET-HOME`. Hàng đợi Q44, WP-18 lát 1.

## Mục tiêu
Dựng hạ tầng `intl` + ARB và chuyển nhóm Giới thiệu/Trợ giúp/Ngôn ngữ/Cài đặt cơ bản sang ba ngôn ngữ; chọn ngôn ngữ trong Cài đặt có hiệu lực ngay và được lưu.

## Cách hoạt động
- Cấu hình `app/l10n.yaml`, nguồn `app/lib/l10n/app_vi.arb` (bản gốc, kèm `@khóa` cho chuỗi có tham số), bản dịch `app_en.arb`, `app_ja.arb`. Mã Dart sinh bằng `flutter gen-l10n` và **được commit** (`app_localizations*.dart`) nên CI không cần chạy lại; sửa ARB xong phải chạy lệnh này.
- `BestNoteApp` dùng `AppLocalizations.delegate` + `supportedLocales`; ngôn ngữ thực dùng vẫn do `effectiveLocaleProvider` (lựa chọn rõ, hoặc ngôn ngữ máy nếu hỗ trợ, nếu không thì tiếng Việt). Lựa chọn lưu trong `shared_preferences`, đổi là cả cây widget dựng lại ngay, không cần khởi động lại.
- Lấy chuỗi trong widget bằng `context.l10n.tênKhóa` (`app/lib/l10n/l10n.dart`). Không có delegate (widget ngoài app, test cũ) hoặc ngôn ngữ lạ thì rơi về **tiếng Việt**, không sập.
- Định dạng ngày/số theo ngôn ngữ: `formatDate`, `formatNumber` (`app/lib/l10n/formats.dart`, dùng `intl`; `initFormats()` nạp dữ liệu lúc khởi động). Dữ liệu ngày chưa nạp thì dùng dạng `yyyy-MM-dd`, không sập. Màn Ngôn ngữ có dòng ví dụ ngày và số của ngôn ngữ đang chọn.
- Đã chuyển sang ARB: Giới thiệu (toàn bộ), Trợ giúp (kể cả 5 câu hỏi thường gặp), Ngôn ngữ (kèm tên ngôn ngữ theo ngôn ngữ đang dùng), nút Quay lại dùng chung của màn con Cài đặt, tiêu đề và ô tìm của Cài đặt. Các chuỗi đó đã bị xóa khỏi `SettingsStrings`.
- Quy ước thêm khóa: thêm vào `app_vi.arb` (và `@khóa` nếu có `{tham số}`), thêm đủ bản en/ja, chạy `flutter gen-l10n`.

## Ảnh chụp
Tiếng Nhật (`ja`), sáng và tối, ba màn:
![Ngôn ngữ (ja, sáng)](screenshots/language-ja-light.png)
![Ngôn ngữ (ja, tối)](screenshots/language-ja-dark.png)
![Trợ giúp (ja, sáng)](screenshots/help-ja-light.png)
![Trợ giúp (ja, tối)](screenshots/help-ja-dark.png)
![Giới thiệu (ja, sáng)](screenshots/about-ja-light.png)
![Giới thiệu (ja, tối)](screenshots/about-ja-dark.png)

## Kiểm thử
- `app/test/l10n/arb_completeness_test.dart`: mọi khóa có đủ vi/en/ja, không rỗng, cùng tham số, `@khóa` khai báo đủ, bản en/ja thật sự đã dịch.
- `app/test/l10n/l10n_runtime_test.dart`: ba ngôn ngữ hỗ trợ, chữ đổi theo ngôn ngữ, chuỗi có tham số, rơi về tiếng Việt khi thiếu delegate, ngôn ngữ lạ không sập, định dạng ngày/số (vi/en/ja).
- `app/test/l10n/language_switch_test.dart`: đổi ngôn ngữ làm màn Trợ giúp/Ngôn ngữ/Giới thiệu đổi chữ ngay, lưu và đọc lại, không tràn ở chữ 200% và giao diện tối (cả ba ngôn ngữ).

## Ghi chú / việc còn lại
- Chưa di chuyển các feature khác (Ghi chú, Lịch, Soạn thảo, Thông báo, phần còn lại của Cài đặt… vẫn là tiếng Việt cho tới các lát i18n sau); màn Ngôn ngữ nói rõ điều này.
- Bản dịch en/ja là bản dịch nháp của dự án, nên có người bản ngữ rà lại trước khi phát hành. Chưa có kiểm tra tự động "không còn chuỗi cứng trong màn đã chuyển".
- Số nhiều (`plural`) và `select` của ICU chưa dùng ở lát này.

# Q92: cổng đo lường `AnalyticsSink`

> Nhánh: `feat/analytics-gate` · Ngày: 2026-12-12 · Gói: WP-15 · Màn: `SCR-PRIV-CONSENT` / màn "Quyền riêng tư" (công tắc chia sẻ dữ liệu sử dụng, nơi lựa chọn chi phối cổng này). **Giao diện không đổi**; hai ảnh dưới đây chỉ để cổng kiểm tra tài liệu và minh họa công tắc mà cổng đọc.

## Thay đổi
- Mới `AnalyticsSink` (`data/analytics/analytics_sink.dart`), giống `CrashReporter` của Q72: bản `LocalAnalyticsSink` ghi vào bộ nhớ (vòng `analyticsBufferCap` = 200 sự kiện). Không gọi Firebase, không đặt khóa ngoài; bản Firebase Analytics nối sau khi có Firebase.
- **Mọi sự kiện đi qua `canSendAnalytics`** (gỡ dòng allowlist) tại thời điểm ghi: phải đã chọn ở đúng phiên bản chính sách, đồng ý chia sẻ dữ liệu sử dụng, cờ từ xa chưa tắt đo lường, hệ điều hành không hạn chế theo dõi. Rút đồng ý giữa chừng thì sự kiện sau không được ghi.
- **Danh sách cho phép** (`analyticsAllowlist`): chỉ `app_open`, `screen_view{screen}`, `feature_used{feature}`, `note_created{source}`, `sync_finished{result}`. Tên lạ hoặc thuộc tính lạ làm bỏ cả sự kiện (không ghi một phần). Giá trị chuỗi chỉ được là chuỗi ngắn (≤ 40) gồm chữ thường không dấu, số và `_ : . -`, nên tên người, câu chữ, email (`@`) bị loại từ cửa; hoặc số hữu hạn, đúng/sai. Không có khóa nào như `title`, `text`, `name`, `email`, `query`, `location` (có test).
- `analyticsSinkProvider` đọc trạng thái mới nhất mỗi lần ghi (không `watch`, bộ nhớ sự kiện không bị tạo lại); `osTrackingRestrictedProvider` (mặc định không hạn chế, TODO nối App Tracking Transparency khi có Firebase); `analyticsBootProvider` ghi `app_open` một lần khi mở app (nơi dùng thật đầu tiên, nối trong `BestNoteApp`).
- Cập nhật chú thích TODO ở `consent_page.dart`.

## Kiểm thử (`test/privacy/analytics_sink_test.dart`, viết trước)
Bảng chân trị: chưa chọn / không đồng ý / phiên bản chính sách cũ / cờ từ xa tắt / hệ điều hành hạn chế đều không ghi gì, đủ điều kiện thì ghi đúng tên, thuộc tính, giờ; điều kiện kiểm tại thời điểm ghi; tên và thuộc tính lạ bị bỏ; giá trị chứa khoảng trắng, chữ hoa, dấu tiếng Việt, `@`, quá dài, kiểu danh sách/bản đồ/ngày giờ/vô cực đều bị bỏ; mọi sự kiện trong danh sách cho phép ghi được; vòng 200; không ném khi điều kiện gửi ném lỗi; nối vào `privacyProvider`, cờ từ xa, hạn chế của hệ điều hành; `app_open` đúng một lần. Coverage dòng mới ở `data/**` 100%.

## Ảnh chụp (giao diện không đổi)
Màn Quyền riêng tư, iPhone 17 Pro; công tắc "Chia sẻ dữ liệu sử dụng ẩn danh" đang tắt nên cổng không ghi gì:
| vi, sáng | ja, tối |
|---|---|
| ![](screenshots/usage-vi-light.png) | ![](screenshots/usage-ja-dark.png) |

## Giới hạn
Chưa có sự kiện nào ngoài `app_open` được gọi từ màn hình (danh sách cho phép sẵn sàng để các màn gọi dần, mỗi lần thêm sự kiện phải thêm vào danh sách và test). Chưa đồng bộ lựa chọn theo tài khoản và chưa nối Firebase Analytics.

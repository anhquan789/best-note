# Q95: ghi các sự kiện đo lường ở đúng thao tác

> Nhánh: `feat/analytics-events` · Ngày: 2026-12-12 · Gói: WP-15 (nối Q92) · **Giao diện không đổi**; hai ảnh chỉ để cổng kiểm tra tài liệu và minh họa các màn có ghi sự kiện (Ghi chú mới vi sáng, chuyển tab ja tối).

## Bảng sự kiện → nơi ghi
Tất cả đi qua `analyticsSinkProvider` (`AnalyticsSink`, Q92), nên chỉ ghi khi người dùng đã đồng ý đúng phiên bản chính sách, cờ từ xa chưa tắt và hệ điều hành không hạn chế theo dõi. Giá trị thuộc tính chỉ là hằng cố định của app, không bao giờ lấy từ nội dung người dùng.

| Sự kiện | Thuộc tính | Ghi khi nào | Nơi ghi |
|---|---|---|---|
| `app_open` | — | mở app (Q92) | `analyticsBootProvider`, `bootstrap.dart` |
| `screen_view` | `screen` = `notes` / `calendar` / `settings` / `notifications` | chạm sang tab chính khác với tab đang mở (chạm lại tab đang mở không ghi); chạm mục Thông báo | `core/router/app_shell.dart` |
| `note_created` | `source` = `blank` / `checklist` / `template` | người dùng chọn cách bắt đầu ở màn Ghi chú mới | `features/notes/new_note_page.dart` (`_start`) |
| `note_created` | `source` = `quick` | Ghi chú nhanh lưu thành công | `features/notes/quick_note_page.dart` (`_save`) |
| `sync_finished` | `result` = `ok` / `error` | một lượt đồng bộ kết thúc khi còn trực tuyến (lỗi hoặc mất mạng giữa chừng = `error`); ngoại tuyến thì không chạy nên không ghi | `data/sync/sync_coordinator.dart` (`onFinished`), nối ở `sync_providers.dart` |
| `feature_used` | `feature` = `search` | mở màn Tìm kiếm | `features/search/search_page.dart` |

Không thêm khóa ngoài danh sách cho phép (`analyticsAllowlist`).

## Kiểm thử (`test/privacy/analytics_events_test.dart`, viết trước)
Mỗi sự kiện ghi đúng một lần ở đúng thao tác (đổi tab ba lần, chạm lại tab đang mở không ghi; Ghi chú trống/Checklist/mẫu; Ghi chú nhanh lưu thành công, lưu trống không ghi; mở Tìm kiếm; đồng bộ thành công/lỗi/ngoại tuyến); chỉ mở màn Ghi chú mới thì không ghi; qua `LocalAnalyticsSink` thật: chưa đồng ý thì không ghi gì, đồng ý thì ghi, rút đồng ý thì dừng; **quét mọi bản ghi** sau một phiên dùng: tên trong danh sách cho phép, khóa thuộc tính hợp lệ, giá trị thuộc tập hằng cố định, và không có chuỗi nào giống tiêu đề ghi chú, tên người, email.

## Giới hạn
- `note_created` ghi lúc người dùng chọn cách bắt đầu (trình soạn thảo mở), chưa phải lúc ghi chú được lưu lần đầu; tạo từ nơi khác (nhân đôi, mẫu ở màn Mẫu, từ sự kiện) chưa ghi.
- `feature_used` mới có `search`; thêm tính năng khác thì thêm hằng, danh sách cho phép và test.
- `sync_finished` ghi mỗi lượt đồng bộ (kể cả lượt không có gì để gửi), chưa gộp.
- Bộ nhớ sự kiện vẫn chỉ ở trong máy; chưa nối Firebase Analytics.

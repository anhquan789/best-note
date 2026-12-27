# Kiểm kê chờ cứng trong test (Q337, Q344)

Sinh bằng `grep -rn "Future.delayed" app/test` (trừ `test/support`). Mục đích: tìm test dễ đỏ giả khi máy chậm.

## Kết quả chạy ép tải
Cả bộ `flutter test --exclude-tags emulator` (13.525 test) chạy 3 lần liên tiếp trên máy macOS 8 nhân khi 8 vòng lặp CPU chạy nền. Kết quả giống hệt nhau cả 3 lần: 354 test đỏ, đều đỏ ở cả 3 lần (khoảng 340 golden sinh trên macOS lệch ảnh CI, và 14 test màn không gian chung/lời mời đỏ ổn định). **Không có test nào đỏ ngẫu nhiên** ở lần đo này, nên các chỗ đổi dưới đây là phòng ngừa theo rủi ro (chờ cứng + việc chạy nền thật), chưa tái hiện được lỗi trong máy này. Lỗi đỏ ngẫu nhiên của #733 cần thêm số đo trên CI Linux.

## Đã đổi sang `waitUntil` (đợi tới điều kiện, có trần 10 giây)
- `test/data/sync/sync_wiring_test.dart`
- `test/reminders/reminder_coordinator_test.dart`
- `test/reminders/reminders_all_workspaces_test.dart`
- `test/timezone/device_zone_unknown_test.dart`
- `test/timezone/timezone_travel_test.dart`
- `test/workspace/workspace_danger_providers_test.dart`
- `test/workspace/workspace_guard_test.dart`

Test khẳng định "không có gì xảy ra" giữ khoảng chờ qua `settleFor`. Không `expect` nào bị đổi, nới hay bỏ; hết trần thì `waitUntil` trả về và `expect` báo lỗi như cũ.

## Đợt Q344
Đổi thêm sang đợi theo điều kiện: `attachments/local_file_picker_test.dart` (`pumpUntil` trong `test/support/wait_until.dart`), `editor/editor_apply_tasks_test.dart`, `editor/editor_notifier_test.dart` (chỗ chờ tự lưu), `editor/editor_trashed_test.dart`, `sync/wrong_clock_test.dart`, `data/providers/local_data_providers_test.dart`. Vẫn chờ đủ khoảng cũ trước, nên khẳng định "không có gì xảy ra" không yếu đi.

Bảng dưới lấy số dòng theo lần kiểm kê Q337.

## Mọi chỗ chờ cứng (kèm quyết định)
| Tệp:dòng | Loại | Quyết định |
|---|---|---|
| `test/settings/calendar_default_view_test.dart:50` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/settings/import_page_test.dart:54` | runAsync + chờ thật | Giữ: chỉ chạy trong bộ nhớ (SQLite và repository trong bộ nhớ, độ trễ giả bằng hẹn giờ), không đụng đĩa. Chuỗi vi tác vụ chạy hết trước khi hẹn giờ nổ, hẹn giờ nổ theo thứ tự hạn, nên máy chậm không đổi kết quả |
| `test/settings/calendar_settings_test.dart:53` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/settings/local_data_page_test.dart:78` | runAsync + chờ thật | Giữ: chỉ chạy trong bộ nhớ (SQLite và repository trong bộ nhớ, độ trễ giả bằng hẹn giờ), không đụng đĩa. Chuỗi vi tác vụ chạy hết trước khi hẹn giờ nổ, hẹn giờ nổ theo thứ tự hạn, nên máy chậm không đổi kết quả |
| `test/settings/text_size_test.dart:47` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/settings/text_size_test.dart:68` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/calendar/full_range_test.dart:79` | runAsync + chờ thật | Giữ: chỉ chạy trong bộ nhớ (SQLite và repository trong bộ nhớ, độ trễ giả bằng hẹn giờ), không đụng đĩa. Chuỗi vi tác vụ chạy hết trước khi hẹn giờ nổ, hẹn giờ nổ theo thứ tự hạn, nên máy chậm không đổi kết quả |
| `test/calendar/full_range_test.dart:122` | runAsync + chờ thật | Giữ: chỉ chạy trong bộ nhớ (SQLite và repository trong bộ nhớ, độ trễ giả bằng hẹn giờ), không đụng đĩa. Chuỗi vi tác vụ chạy hết trước khi hẹn giờ nổ, hẹn giờ nổ theo thứ tự hạn, nên máy chậm không đổi kết quả |
| `test/calendar/calendar_date_page_test.dart:101` | chú thích | Giữ |
| `test/calendar/task_orphan_test.dart:65` | runAsync + chờ thật | Giữ: chỉ chạy trong bộ nhớ (SQLite và repository trong bộ nhớ, độ trễ giả bằng hẹn giờ), không đụng đĩa. Chuỗi vi tác vụ chạy hết trước khi hẹn giờ nổ, hẹn giờ nổ theo thứ tự hạn, nên máy chậm không đổi kết quả |
| `test/calendar/task_orphan_test.dart:110` | runAsync + chờ thật | Giữ: chỉ chạy trong bộ nhớ (SQLite và repository trong bộ nhớ, độ trễ giả bằng hẹn giờ), không đụng đĩa. Chuỗi vi tác vụ chạy hết trước khi hẹn giờ nổ, hẹn giờ nổ theo thứ tự hạn, nên máy chậm không đổi kết quả |
| `test/calendar/daily_note_trashed_test.dart:44` | runAsync + chờ thật | Giữ: chỉ chạy trong bộ nhớ (SQLite và repository trong bộ nhớ, độ trễ giả bằng hẹn giờ), không đụng đĩa. Chuỗi vi tác vụ chạy hết trước khi hẹn giờ nổ, hẹn giờ nổ theo thứ tự hạn, nên máy chậm không đổi kết quả |
| `test/calendar/daily_note_trashed_test.dart:92` | runAsync + chờ thật | Giữ: chỉ chạy trong bộ nhớ (SQLite và repository trong bộ nhớ, độ trễ giả bằng hẹn giờ), không đụng đĩa. Chuỗi vi tác vụ chạy hết trước khi hẹn giờ nổ, hẹn giờ nổ theo thứ tự hạn, nên máy chậm không đổi kết quả |
| `test/calendar/daily_note_trashed_test.dart:138` | runAsync + chờ thật | Giữ: chỉ chạy trong bộ nhớ (SQLite và repository trong bộ nhớ, độ trễ giả bằng hẹn giờ), không đụng đĩa. Chuỗi vi tác vụ chạy hết trước khi hẹn giờ nổ, hẹn giờ nổ theo thứ tự hạn, nên máy chậm không đổi kết quả |
| `test/calendar/working_hours_test.dart:90` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/calendar/calendar_notifier_test.dart:414` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/calendar/calendar_notifier_test.dart:431` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/calendar/quick_event_sheet_test.dart:256` | chú thích | Giữ |
| `test/calendar/tasks_notifier_test.dart:148` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/calendar/event_note_atomic_test.dart:35` | runAsync + chờ thật | Giữ: chỉ chạy trong bộ nhớ (SQLite và repository trong bộ nhớ, độ trễ giả bằng hẹn giờ), không đụng đĩa. Chuỗi vi tác vụ chạy hết trước khi hẹn giờ nổ, hẹn giờ nổ theo thứ tự hạn, nên máy chậm không đổi kết quả |
| `test/calendar/week_numbers_test.dart:67` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/timezone/device_zone_unknown_test.dart:39` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/core/device_time_zone_test.dart:24` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/privacy/privacy_provider_test.dart:57` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/security/app_lock_provider_test.dart:57` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/auth/firebase_auth_providers_test.dart:105` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/auth/session_loss_route_test.dart:49` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/auth/session_loss_route_test.dart:159` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/auth/firebase_auth_repository_test.dart:57` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/settings_scopes/scoped_settings_providers_test.dart:21` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/release/firebase_auth_boot_test.dart:29` | runAsync + chờ thật | Giữ: khởi động cả app, không có một điều kiện chung để đợi (số vòng cố định). Có chạm đĩa thật nên về lý thuyết vẫn phụ thuộc tốc độ máy; chưa thấy đỏ trong các lượt chạy ép tải |
| `test/release/release_safe_providers_test.dart:76` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/release/internal_codes_release_test.dart:47` | runAsync + chờ thật | Giữ: khởi động cả app, không có một điều kiện chung để đợi (số vòng cố định). Có chạm đĩa thật nên về lý thuyết vẫn phụ thuộc tốc độ máy; chưa thấy đỏ trong các lượt chạy ép tải |
| `test/release/release_local_polish_test.dart:108` | runAsync + chờ thật | Giữ: khởi động cả app, không có một điều kiện chung để đợi (số vòng cố định). Có chạm đĩa thật nên về lý thuyết vẫn phụ thuộc tốc độ máy; chưa thấy đỏ trong các lượt chạy ép tải |
| `test/release/release_boot_smoke_test.dart:68` | runAsync + chờ thật | Giữ: khởi động cả app, không có một điều kiện chung để đợi (số vòng cố định). Có chạm đĩa thật nên về lý thuyết vẫn phụ thuộc tốc độ máy; chưa thấy đỏ trong các lượt chạy ép tải |
| `test/region/first_day_test.dart:57` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/region/time_format_test.dart:63` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/notes/note_views_providers_test.dart:55` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/notes/notes_page_test.dart:219` | chờ thật (ms) | Giữ: bơm đồng hồ giả của `WidgetTester`, không phải thời gian thật |
| `test/a11y/large_text_account_sheets_test.dart:110` | runAsync + chờ thật | Giữ: chỉ chạy trong bộ nhớ (SQLite và repository trong bộ nhớ, độ trễ giả bằng hẹn giờ), không đụng đĩa. Chuỗi vi tác vụ chạy hết trước khi hẹn giờ nổ, hẹn giờ nổ theo thứ tự hạn, nên máy chậm không đổi kết quả |
| `test/folders/folders_drag_test.dart:45` | runAsync + chờ thật | Giữ: chỉ chạy trong bộ nhớ (SQLite và repository trong bộ nhớ, độ trễ giả bằng hẹn giờ), không đụng đĩa. Chuỗi vi tác vụ chạy hết trước khi hẹn giờ nổ, hẹn giờ nổ theo thứ tự hạn, nên máy chậm không đổi kết quả |
| `test/folders/folders_drag_test.dart:53` | runAsync + chờ thật | Giữ: chỉ chạy trong bộ nhớ (SQLite và repository trong bộ nhớ, độ trễ giả bằng hẹn giờ), không đụng đĩa. Chuỗi vi tác vụ chạy hết trước khi hẹn giờ nổ, hẹn giờ nổ theo thứ tự hạn, nên máy chậm không đổi kết quả |
| `test/edit_presence/presence_test.dart:81` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/edit_presence/presence_test.dart:83` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/errors/silent_failures_test.dart:158` | runAsync + chờ thật | Giữ: chỉ chạy trong bộ nhớ (SQLite và repository trong bộ nhớ, độ trễ giả bằng hẹn giờ), không đụng đĩa. Chuỗi vi tác vụ chạy hết trước khi hẹn giờ nổ, hẹn giờ nổ theo thứ tự hạn, nên máy chậm không đổi kết quả |
| `test/errors/global_errors_test.dart:80` | chờ thật (ms) | Giữ: chỉ chạy trong bộ nhớ (SQLite và repository trong bộ nhớ, độ trễ giả bằng hẹn giờ), không đụng đĩa. Chuỗi vi tác vụ chạy hết trước khi hẹn giờ nổ, hẹn giờ nổ theo thứ tự hạn, nên máy chậm không đổi kết quả |
| `test/sync/wrong_clock_test.dart:85` | chờ thật (ms) | Đã đổi sang đợi theo điều kiện (Q344) |
| `test/sync/sync_policy_test.dart:91` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/export/export_leftovers_test.dart:34` | chờ thật (ms) | Giữ: khẳng định dương đã đợi bằng `_until` (trần 10 giây); 100 ms còn lại cho khẳng định "không xóa gì" |
| `test/export/local_note_file_sink_test.dart:88` | chờ thật (ms) | Đã là vòng đợi theo điều kiện, trần 5 giây |
| `test/day_done/task_saving_test.dart:29` | chờ thật (ms) | Giữ: phải quan sát lúc ĐANG lưu (repository giả trễ 200 ms); đợi theo điều kiện không kiểm được "chưa xong". Hai hẹn giờ 20 và 200 ms nổ theo thứ tự hạn |
| `test/day_done/task_saving_test.dart:47` | chờ thật (ms) | Giữ: phải quan sát lúc ĐANG lưu (repository giả trễ 200 ms); đợi theo điều kiện không kiểm được "chưa xong". Hai hẹn giờ 20 và 200 ms nổ theo thứ tự hạn |
| `test/attachments/local_file_picker_test.dart:181` | runAsync + chờ thật | Đã đổi sang đợi theo điều kiện (Q344) |
| `test/attachments/attachment_path_after_update_test.dart` | runAsync + chờ thật | Đã đổi sang đợi theo điều kiện (review Q344) |
| `test/settings/kept_copies_page_test.dart` | runAsync + chờ thật, 30 vòng | Giữ: 30 vòng xen kẽ dựng khung, có cả bài khẳng định "không đổi gì" |
| `test/perf/cold_start_phases_test.dart:114` | runAsync + chờ thật | Giữ: vòng bơm khung nằm TRONG phép đo khởi động; vòng lặp đã dừng theo điều kiện (dòng đầu hiện), có trần số vòng |
| `test/perf/cold_start_phases_test.dart:180` | runAsync + chờ thật | Giữ: vòng bơm khung nằm TRONG phép đo khởi động; vòng lặp đã dừng theo điều kiện (dòng đầu hiện), có trần số vòng |
| `test/data/comments/comments_listen_retry_test.dart:52` | chờ thật (ms) | Giữ: chỉ chạy trong bộ nhớ (SQLite và repository trong bộ nhớ, độ trễ giả bằng hẹn giờ), không đụng đĩa. Chuỗi vi tác vụ chạy hết trước khi hẹn giờ nổ, hẹn giờ nổ theo thứ tự hạn, nên máy chậm không đổi kết quả |
| `test/data/comments/cloud_comments_emulator_test.dart:129` | chờ thật (ms) | Giữ: chỉ chạy với emulator (bị loại khỏi lượt chạy thường); đã là vòng đợi theo điều kiện, trần 10 giây |
| `test/data/comments/comments_live_test.dart:69` | chờ thật (ms) | Giữ: chỉ chạy trong bộ nhớ (SQLite và repository trong bộ nhớ, độ trễ giả bằng hẹn giờ), không đụng đĩa. Chuỗi vi tác vụ chạy hết trước khi hẹn giờ nổ, hẹn giờ nổ theo thứ tự hạn, nên máy chậm không đổi kết quả |
| `test/data/providers/note_link_atomic_test.dart:137` | chờ thật (ms) | Giữ: chỉ chạy trong bộ nhớ (SQLite và repository trong bộ nhớ, độ trễ giả bằng hẹn giờ), không đụng đĩa. Chuỗi vi tác vụ chạy hết trước khi hẹn giờ nổ, hẹn giờ nổ theo thứ tự hạn, nên máy chậm không đổi kết quả |
| `test/data/providers/silent_reload_test.dart:30` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/data/providers/silent_reload_test.dart:50` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/data/providers/local_data_providers_test.dart:85` | chờ thật (ms) | Đã đổi sang đợi theo điều kiện (Q344) |
| `test/data/providers/app_link_boot_test.dart:54` | chờ thật (ms) | Giữ: chỉ chạy trong bộ nhớ (SQLite và repository trong bộ nhớ, độ trễ giả bằng hẹn giờ), không đụng đĩa. Chuỗi vi tác vụ chạy hết trước khi hẹn giờ nổ, hẹn giờ nổ theo thứ tự hạn, nên máy chậm không đổi kết quả |
| `test/data/providers/app_link_boot_test.dart:120` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/data/providers/lists_refresh_on_pull_test.dart:56` | chờ thật (ms) | Giữ: chỉ chạy trong bộ nhớ (SQLite và repository trong bộ nhớ, độ trễ giả bằng hẹn giờ), không đụng đĩa. Chuỗi vi tác vụ chạy hết trước khi hẹn giờ nổ, hẹn giờ nổ theo thứ tự hạn, nên máy chậm không đổi kết quả |
| `test/data/providers/folders_tags_refresh_test.dart:50` | chờ thật (ms) | Giữ: chỉ chạy trong bộ nhớ (SQLite và repository trong bộ nhớ, độ trễ giả bằng hẹn giờ), không đụng đĩa. Chuỗi vi tác vụ chạy hết trước khi hẹn giờ nổ, hẹn giờ nổ theo thứ tự hạn, nên máy chậm không đổi kết quả |
| `test/data/workspace/profile_name_retry_test.dart:60` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/data/storage/picker_leftovers_test.dart:40` | chờ thật (ms) | Giữ: khẳng định dương đã đợi bằng `_until` (trần 10 giây); 100 ms còn lại cho khẳng định "không xóa gì" |
| `test/data/firebase/doc_store_contract.dart:81` | chờ thật (ms) | Giữ: cố ý cách 20 ms để hai lượt commit khác giờ máy chủ; chậm hơn vẫn đúng |
| `test/data/sync/sync_wiring_test.dart:24` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/data/sync/sync_coordinator_shared_test.dart:53` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/data/sync/sync_coordinator_shared_test.dart:64` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/data/sync/sync_coordinator_shared_test.dart:106` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/data/sync/sync_coordinator_gate_test.dart:28` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/data/sync/sync_coordinator_gate_test.dart:53` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/data/sync/sync_coordinator_gate_test.dart:157` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/data/sync/sync_coordinator_test.dart:31` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/data/sync/sync_coordinator_test.dart:32` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/data/sync/sync_coordinator_test.dart:57` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/data/sync/sync_gate_test.dart:64` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/data/sync/emulator_editor_trashed_test.dart:55` | chờ thật (ms) | Giữ: chỉ chạy với emulator (bị loại khỏi lượt chạy thường); khoảng chờ 200 ms sau khi kéo về, cần đo trên emulator rồi mới đổi |
| `test/data/sync/sync_parallel_test.dart:27` | chờ thật (ms) | Giữ: độ trễ giả bên trong fake để các lượt đẩy chồng nhau, không phải chờ kết quả |
| `test/data/sync/sync_parallel_test.dart:115` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/data/sync/emulator_note_view_live_test.dart:38` | chờ thật (ms) | Giữ: chỉ chạy với emulator (bị loại khỏi lượt chạy thường); khoảng chờ 100 ms sau khi kéo về, cần đo trên emulator rồi mới đổi |
| `test/data/sync/sync_pull_retry_test.dart:54` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/data/sync/sync_policy_wiring_test.dart:21` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/data/sync/shared_pull_retry_test.dart:62` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/data/sync/sync_query_providers_test.dart:20` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/data/sync/workspace_hub_wiring_test.dart:41` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/migration/local_migration_prompt_test.dart:107` | runAsync + chờ thật | Giữ: chỉ chạy trong bộ nhớ (SQLite và repository trong bộ nhớ, độ trễ giả bằng hẹn giờ), không đụng đĩa. Chuỗi vi tác vụ chạy hết trước khi hẹn giờ nổ, hẹn giờ nổ theo thứ tự hạn, nên máy chậm không đổi kết quả |
| `test/migration/local_migration_prompt_test.dart:114` | runAsync + chờ thật | Giữ: chỉ chạy trong bộ nhớ (SQLite và repository trong bộ nhớ, độ trễ giả bằng hẹn giờ), không đụng đĩa. Chuỗi vi tác vụ chạy hết trước khi hẹn giờ nổ, hẹn giờ nổ theo thứ tự hạn, nên máy chậm không đổi kết quả |
| `test/migration/local_migration_prompt_test.dart:172` | runAsync + chờ thật | Giữ: chỉ chạy trong bộ nhớ (SQLite và repository trong bộ nhớ, độ trễ giả bằng hẹn giờ), không đụng đĩa. Chuỗi vi tác vụ chạy hết trước khi hẹn giờ nổ, hẹn giờ nổ theo thứ tự hạn, nên máy chậm không đổi kết quả |
| `test/migration/local_migration_prompt_test.dart:178` | runAsync + chờ thật | Giữ: chỉ chạy trong bộ nhớ (SQLite và repository trong bộ nhớ, độ trễ giả bằng hẹn giờ), không đụng đĩa. Chuỗi vi tác vụ chạy hết trước khi hẹn giờ nổ, hẹn giờ nổ theo thứ tự hạn, nên máy chậm không đổi kết quả |
| `test/notifications/notification_prefs_test.dart:78` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/reminders/reminder_content_and_availability_test.dart:140` | chờ thật (ms) | Giữ: chỉ chạy trong bộ nhớ (SQLite và repository trong bộ nhớ, độ trễ giả bằng hẹn giờ), không đụng đĩa. Chuỗi vi tác vụ chạy hết trước khi hẹn giờ nổ, hẹn giờ nổ theo thứ tự hạn, nên máy chậm không đổi kết quả |
| `test/reminders/reminder_coordinator_test.dart:165` | chờ thật (ms) | Giữ: độ trễ giả bên trong fake để hai lượt đặt lịch chồng nhau, không phải chờ kết quả |
| `test/editor/editor_apply_tasks_test.dart:57` | chờ thật (ms) | Đã đổi sang đợi theo điều kiện (Q344) |
| `test/editor/note_view_live_test.dart:45` | runAsync + chờ thật | Giữ: chỉ chạy trong bộ nhớ (SQLite và repository trong bộ nhớ, độ trễ giả bằng hẹn giờ), không đụng đĩa. Chuỗi vi tác vụ chạy hết trước khi hẹn giờ nổ, hẹn giờ nổ theo thứ tự hạn, nên máy chậm không đổi kết quả |
| `test/editor/note_view_live_test.dart:81` | runAsync + chờ thật | Giữ: chỉ chạy trong bộ nhớ (SQLite và repository trong bộ nhớ, độ trễ giả bằng hẹn giờ), không đụng đĩa. Chuỗi vi tác vụ chạy hết trước khi hẹn giờ nổ, hẹn giờ nổ theo thứ tự hạn, nên máy chậm không đổi kết quả |
| `test/editor/editor_trashed_test.dart:65` | chờ thật (ms) | Giữ: chỉ chạy trong bộ nhớ (SQLite và repository trong bộ nhớ, độ trễ giả bằng hẹn giờ), không đụng đĩa. Chuỗi vi tác vụ chạy hết trước khi hẹn giờ nổ, hẹn giờ nổ theo thứ tự hạn, nên máy chậm không đổi kết quả |
| `test/editor/editor_trashed_test.dart:130` | chờ thật (ms) | Đã đổi sang đợi theo điều kiện (Q344) |
| `test/editor/editor_notifier_test.dart:36` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/editor/editor_notifier_test.dart:80` | chờ thật (ms) | Giữ: chỉ chạy trong bộ nhớ (SQLite và repository trong bộ nhớ, độ trễ giả bằng hẹn giờ), không đụng đĩa. Chuỗi vi tác vụ chạy hết trước khi hẹn giờ nổ, hẹn giờ nổ theo thứ tự hạn, nên máy chậm không đổi kết quả |
| `test/editor/editor_style_table_page_test.dart:110` | chú thích | Giữ |
| `test/editor/attach_event_picker_test.dart:42` | runAsync + chờ thật | Giữ: chỉ chạy trong bộ nhớ (SQLite và repository trong bộ nhớ, độ trễ giả bằng hẹn giờ), không đụng đĩa. Chuỗi vi tác vụ chạy hết trước khi hẹn giờ nổ, hẹn giờ nổ theo thứ tự hạn, nên máy chậm không đổi kết quả |
| `test/editor/attach_event_picker_test.dart:79` | runAsync + chờ thật | Giữ: chỉ chạy trong bộ nhớ (SQLite và repository trong bộ nhớ, độ trễ giả bằng hẹn giờ), không đụng đĩa. Chuỗi vi tác vụ chạy hết trước khi hẹn giờ nổ, hẹn giờ nổ theo thứ tự hạn, nên máy chậm không đổi kết quả |

## Đo hiệu năng dưới tải (review)
`test/perf/search_full_text_perf_test.dart` không qua hai lần khi chạy cả bộ (`-j 4`, Linux): 200,99 ms và 205 ms, ngưỡng 200 ms; chạy riêng thì qua 6/6. Đã đổi thành đo ba lượt và lấy lượt nhanh nhất của từng truy vấn, mỗi lượt dựng lại `NoteBodies` để vẫn đo lần đầu chưa bỏ dấu sẵn. Ngưỡng giữ nguyên.

## Mọi phép đo trong `test/perf` (Q344)
Mỗi phép đo lấy lượt NHANH NHẤT trong nhiều lượt (`fastestOf`/`fastest` trong `test/support/perf_stats.dart`); ngưỡng giữ nguyên. Máy bận chỉ làm chậm thêm nên lượt nhanh nhất gần chi phí thật nhất, còn thay đổi làm chậm thật thì mọi lượt đều chậm.

Lưu ý khi đọc số: các lượt nằm chung một tiến trình nên từ lượt hai phông và mã đã nạp. "Khung đầu tiên" và "mở lần đầu" vì vậy đo chi phí dựng, không gồm lần biên dịch đầu.

| Tệp | Trước | Sau |
|---|---|---|
| `perf_budget_test.dart` | khởi động và mở 5000 ghi chú đo một lần; gõ lấy trung vị 4 đợt | nhanh nhất trong 3, 3, 4 |
| `cold_start_phases_test.dart` | trung vị | nhanh nhất; riêng hiệu "pha thêm" giữ trung vị các hiệu từng lượt (trừ hai lượt nhanh nhất từng đỏ giả ở ép tải lượt 3) |
| `search_5000_test.dart`, `search_events_5000_test.dart` | trung vị | nhanh nhất |
| `lazy_lists_test.dart` | đo một lần | nhanh nhất trong 3 |
| `search_full_text_perf_test.dart` | đã nhanh nhất trong 3 | giữ |
| `large_library_test.dart`, `overdue_read_test.dart` | không đo thời gian | giữ |

Ngoài `test/perf`: `editor/editor_long_doc_test.dart` và `calendar/event_index_recurrence_test.dart` cũng lấy nhanh nhất trong 3.

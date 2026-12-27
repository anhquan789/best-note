# Kiểm kê chờ cứng trong test (Q337)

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

## Mọi chỗ chờ cứng còn lại
| Tệp:dòng | Loại | Quyết định |
|---|---|---|
| `test/settings/calendar_default_view_test.dart:50` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/settings/import_page_test.dart:54` | runAsync + chờ thật | Chưa đổi: chờ future có độ trễ giả; cần điều kiện riêng từng chỗ (đợt sau) |
| `test/settings/calendar_settings_test.dart:53` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/settings/local_data_page_test.dart:78` | runAsync + chờ thật | Chưa đổi: chờ future có độ trễ giả; cần điều kiện riêng từng chỗ (đợt sau) |
| `test/settings/text_size_test.dart:47` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/settings/text_size_test.dart:68` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/calendar/full_range_test.dart:79` | runAsync + chờ thật | Chưa đổi: chờ future có độ trễ giả; cần điều kiện riêng từng chỗ (đợt sau) |
| `test/calendar/full_range_test.dart:122` | runAsync + chờ thật | Chưa đổi: chờ future có độ trễ giả; cần điều kiện riêng từng chỗ (đợt sau) |
| `test/calendar/calendar_date_page_test.dart:101` | chú thích | Giữ |
| `test/calendar/task_orphan_test.dart:65` | runAsync + chờ thật | Chưa đổi: chờ future có độ trễ giả; cần điều kiện riêng từng chỗ (đợt sau) |
| `test/calendar/task_orphan_test.dart:110` | runAsync + chờ thật | Chưa đổi: chờ future có độ trễ giả; cần điều kiện riêng từng chỗ (đợt sau) |
| `test/calendar/daily_note_trashed_test.dart:44` | runAsync + chờ thật | Chưa đổi: chờ future có độ trễ giả; cần điều kiện riêng từng chỗ (đợt sau) |
| `test/calendar/daily_note_trashed_test.dart:92` | runAsync + chờ thật | Chưa đổi: chờ future có độ trễ giả; cần điều kiện riêng từng chỗ (đợt sau) |
| `test/calendar/daily_note_trashed_test.dart:138` | runAsync + chờ thật | Chưa đổi: chờ future có độ trễ giả; cần điều kiện riêng từng chỗ (đợt sau) |
| `test/calendar/working_hours_test.dart:90` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/calendar/calendar_notifier_test.dart:414` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/calendar/calendar_notifier_test.dart:431` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/calendar/quick_event_sheet_test.dart:256` | chú thích | Giữ |
| `test/calendar/tasks_notifier_test.dart:148` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/calendar/event_note_atomic_test.dart:35` | runAsync + chờ thật | Chưa đổi: chờ future có độ trễ giả; cần điều kiện riêng từng chỗ (đợt sau) |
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
| `test/release/firebase_auth_boot_test.dart:29` | runAsync + chờ thật | Chưa đổi: chờ future có độ trễ giả; cần điều kiện riêng từng chỗ (đợt sau) |
| `test/release/release_safe_providers_test.dart:76` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/release/internal_codes_release_test.dart:47` | runAsync + chờ thật | Chưa đổi: chờ future có độ trễ giả; cần điều kiện riêng từng chỗ (đợt sau) |
| `test/release/release_local_polish_test.dart:108` | runAsync + chờ thật | Chưa đổi: chờ future có độ trễ giả; cần điều kiện riêng từng chỗ (đợt sau) |
| `test/release/release_boot_smoke_test.dart:68` | runAsync + chờ thật | Chưa đổi: chờ future có độ trễ giả; cần điều kiện riêng từng chỗ (đợt sau) |
| `test/region/first_day_test.dart:57` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/region/time_format_test.dart:63` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/notes/note_views_providers_test.dart:55` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/notes/notes_page_test.dart:219` | chờ thật (ms) | Chưa đổi: đợt sau, hoặc đã có `_until` riêng |
| `test/a11y/large_text_account_sheets_test.dart:110` | runAsync + chờ thật | Chưa đổi: chờ future có độ trễ giả; cần điều kiện riêng từng chỗ (đợt sau) |
| `test/folders/folders_drag_test.dart:45` | runAsync + chờ thật | Chưa đổi: chờ future có độ trễ giả; cần điều kiện riêng từng chỗ (đợt sau) |
| `test/folders/folders_drag_test.dart:53` | runAsync + chờ thật | Chưa đổi: chờ future có độ trễ giả; cần điều kiện riêng từng chỗ (đợt sau) |
| `test/edit_presence/presence_test.dart:81` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/edit_presence/presence_test.dart:83` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/errors/silent_failures_test.dart:158` | runAsync + chờ thật | Chưa đổi: chờ future có độ trễ giả; cần điều kiện riêng từng chỗ (đợt sau) |
| `test/errors/global_errors_test.dart:80` | chờ thật (ms) | Chưa đổi: đợt sau, hoặc đã có `_until` riêng |
| `test/sync/wrong_clock_test.dart:85` | chờ thật (ms) | Chưa đổi: đợt sau, hoặc đã có `_until` riêng |
| `test/sync/sync_policy_test.dart:91` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/export/export_leftovers_test.dart:34` | chờ thật (ms) | Chưa đổi: đợt sau, hoặc đã có `_until` riêng |
| `test/export/local_note_file_sink_test.dart:88` | chờ thật (ms) | Chưa đổi: đợt sau, hoặc đã có `_until` riêng |
| `test/day_done/task_saving_test.dart:29` | chờ thật (ms) | Chưa đổi: đợt sau, hoặc đã có `_until` riêng |
| `test/day_done/task_saving_test.dart:47` | chờ thật (ms) | Chưa đổi: đợt sau, hoặc đã có `_until` riêng |
| `test/attachments/local_file_picker_test.dart:181` | runAsync + chờ thật | Chưa đổi: chờ future có độ trễ giả; cần điều kiện riêng từng chỗ (đợt sau) |
| `test/perf/cold_start_phases_test.dart:114` | runAsync + chờ thật | Chưa đổi: chờ future có độ trễ giả; cần điều kiện riêng từng chỗ (đợt sau) |
| `test/perf/cold_start_phases_test.dart:180` | runAsync + chờ thật | Chưa đổi: chờ future có độ trễ giả; cần điều kiện riêng từng chỗ (đợt sau) |
| `test/data/comments/comments_listen_retry_test.dart:52` | chờ thật (ms) | Chưa đổi: đợt sau, hoặc đã có `_until` riêng |
| `test/data/comments/cloud_comments_emulator_test.dart:129` | chờ thật (ms) | Chưa đổi: đợt sau, hoặc đã có `_until` riêng |
| `test/data/comments/comments_live_test.dart:69` | chờ thật (ms) | Chưa đổi: đợt sau, hoặc đã có `_until` riêng |
| `test/data/providers/note_link_atomic_test.dart:137` | chờ thật (ms) | Chưa đổi: đợt sau, hoặc đã có `_until` riêng |
| `test/data/providers/silent_reload_test.dart:30` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/data/providers/silent_reload_test.dart:50` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/data/providers/local_data_providers_test.dart:85` | chờ thật (ms) | Chưa đổi: đợt sau, hoặc đã có `_until` riêng |
| `test/data/providers/app_link_boot_test.dart:54` | chờ thật (ms) | Chưa đổi: đợt sau, hoặc đã có `_until` riêng |
| `test/data/providers/app_link_boot_test.dart:120` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/data/providers/lists_refresh_on_pull_test.dart:56` | chờ thật (ms) | Chưa đổi: đợt sau, hoặc đã có `_until` riêng |
| `test/data/providers/folders_tags_refresh_test.dart:50` | chờ thật (ms) | Chưa đổi: đợt sau, hoặc đã có `_until` riêng |
| `test/data/workspace/profile_name_retry_test.dart:60` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/data/storage/picker_leftovers_test.dart:40` | chờ thật (ms) | Chưa đổi: đợt sau, hoặc đã có `_until` riêng |
| `test/data/firebase/doc_store_contract.dart:81` | chờ thật (ms) | Chưa đổi: đợt sau, hoặc đã có `_until` riêng |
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
| `test/data/sync/emulator_editor_trashed_test.dart:55` | chờ thật (ms) | Chưa đổi: đợt sau, hoặc đã có `_until` riêng |
| `test/data/sync/sync_parallel_test.dart:27` | chờ thật (ms) | Chưa đổi: đợt sau, hoặc đã có `_until` riêng |
| `test/data/sync/sync_parallel_test.dart:115` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/data/sync/emulator_note_view_live_test.dart:38` | chờ thật (ms) | Chưa đổi: đợt sau, hoặc đã có `_until` riêng |
| `test/data/sync/sync_pull_retry_test.dart:54` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/data/sync/sync_policy_wiring_test.dart:21` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/data/sync/shared_pull_retry_test.dart:62` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/data/sync/sync_query_providers_test.dart:20` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/data/sync/workspace_hub_wiring_test.dart:41` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/migration/local_migration_prompt_test.dart:107` | runAsync + chờ thật | Chưa đổi: chờ future có độ trễ giả; cần điều kiện riêng từng chỗ (đợt sau) |
| `test/migration/local_migration_prompt_test.dart:114` | runAsync + chờ thật | Chưa đổi: chờ future có độ trễ giả; cần điều kiện riêng từng chỗ (đợt sau) |
| `test/migration/local_migration_prompt_test.dart:172` | runAsync + chờ thật | Chưa đổi: chờ future có độ trễ giả; cần điều kiện riêng từng chỗ (đợt sau) |
| `test/migration/local_migration_prompt_test.dart:178` | runAsync + chờ thật | Chưa đổi: chờ future có độ trễ giả; cần điều kiện riêng từng chỗ (đợt sau) |
| `test/notifications/notification_prefs_test.dart:78` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/reminders/reminder_content_and_availability_test.dart:140` | chờ thật (ms) | Chưa đổi: đợt sau, hoặc đã có `_until` riêng |
| `test/reminders/reminder_coordinator_test.dart:165` | chờ thật (ms) | Chưa đổi: đợt sau, hoặc đã có `_until` riêng |
| `test/editor/editor_apply_tasks_test.dart:57` | chờ thật (ms) | Chưa đổi: đợt sau, hoặc đã có `_until` riêng |
| `test/editor/note_view_live_test.dart:45` | runAsync + chờ thật | Chưa đổi: chờ future có độ trễ giả; cần điều kiện riêng từng chỗ (đợt sau) |
| `test/editor/note_view_live_test.dart:81` | runAsync + chờ thật | Chưa đổi: chờ future có độ trễ giả; cần điều kiện riêng từng chỗ (đợt sau) |
| `test/editor/editor_trashed_test.dart:65` | chờ thật (ms) | Chưa đổi: đợt sau, hoặc đã có `_until` riêng |
| `test/editor/editor_trashed_test.dart:130` | chờ thật (ms) | Chưa đổi: đợt sau, hoặc đã có `_until` riêng |
| `test/editor/editor_notifier_test.dart:36` | nhường vòng lặp sự kiện | Giữ: không phụ thuộc thời gian thật |
| `test/editor/editor_notifier_test.dart:80` | chờ thật (ms) | Chưa đổi: đợt sau, hoặc đã có `_until` riêng |
| `test/editor/editor_style_table_page_test.dart:110` | chú thích | Giữ |
| `test/editor/attach_event_picker_test.dart:42` | runAsync + chờ thật | Chưa đổi: chờ future có độ trễ giả; cần điều kiện riêng từng chỗ (đợt sau) |
| `test/editor/attach_event_picker_test.dart:79` | runAsync + chờ thật | Chưa đổi: chờ future có độ trễ giả; cần điều kiện riêng từng chỗ (đợt sau) |

## Đo hiệu năng dưới tải (review)
`test/perf/search_full_text_perf_test.dart` không qua hai lần khi chạy cả bộ (`-j 4`, Linux): 200,99 ms và 205 ms, ngưỡng 200 ms; chạy riêng thì qua 6/6. Đã đổi thành đo ba lượt và lấy lượt nhanh nhất của từng truy vấn, mỗi lượt dựng lại `NoteBodies` để vẫn đo lần đầu chưa bỏ dấu sẵn. Ngưỡng giữ nguyên.

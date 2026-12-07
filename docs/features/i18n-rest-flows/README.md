# Đa ngôn ngữ phần còn lại, đợt 3: hủy diệt không gian, kết nối, luồng thông báo, các lần họp (Q56)

> Nhánh: `feat/i18n-rest-flows` · Ngày: 2026-12-08 · PR: xem PR của nhánh này

Hàng đợi Q56, WP-18 lát 4, đợt 3 (sau #215 và #216). **Q56 chưa hoàn tất.**

Màn hình: SCR-WS-TRANSFER / TRANSFER-CONFIRM / DELETE / LEAVE (chuyển quyền, xóa, rời không gian), SCR-SYNC-OFFLINE/NEEDNET/LOADING và "Cần mạng hay không?", luồng xin quyền thông báo (SCR-NOTIF-PRIMER/OSPROMPT/DENIED), các lần họp của chuỗi (SCR-EVN-SERIES/PREVIOUS/DELETED, SCR-MEET-SERIES).

## Mục tiêu
Chuyển chữ của `WsDangerStrings`, `ConnectivityStrings`, `NotifFlowStrings`, `SeriesStrings` và nhãn hành động ngoại tuyến (12 hành động) sang ARB vi/en/ja, không đổi hành vi (tiếng Việt giữ nguyên).

## Cách hoạt động
- Thêm 193 khóa vào `app/lib/l10n/app_{vi,en,ja}.arb` (`wsDanger*`, `connectivity*`, `notifFlow*`, `series*`, `offlineAct*`); bốn lớp cũ đã xóa.
- Phần chọn/ghép theo giá trị nằm trong `FlowsL10n` (`app/lib/l10n/flows_l10n.dart`): hệ quả khi xóa/rời không gian, tên và động từ của từng hành động ngoại tuyến.
- `OfflineAction` (tầng dữ liệu) không còn mang chữ: bỏ `label` và `verb`, chữ tra qua ARB theo `id`; logic `gateAction` không đổi. Câu "Cần mạng để …" ghép đúng ngữ pháp từng ngôn ngữ (ja: "…するにはネットワーク接続が必要です").
- Danh sách mẫu thông báo ở màn giải thích đổi từ `static` sang hàm nhận `AppLocalizations`.
- Số nhiều tiếng Anh dùng ICU `plural`.
- Sửa các lint `use_build_context_synchronously` ở `series_timeline.dart` và `event_deleted_card.dart` (lấy chuỗi trước `await`); `flutter analyze` sạch, kể cả `info`.

## Ảnh chụp
Tiếng Nhật (`ja`), iPhone 17 Pro, sáng và tối: màn "Cần mạng hay không?" và Rời không gian làm việc. Tên không gian, người dùng là dữ liệu mẫu.
![Cần mạng hay không (ja, sáng)](screenshots/offline-actions-ja-light.png)
![Cần mạng hay không (ja, tối)](screenshots/offline-actions-ja-dark.png)
![Rời không gian (ja, sáng)](screenshots/leave-ja-light.png)
![Rời không gian (ja, tối)](screenshots/leave-ja-dark.png)

## Kiểm thử
- `features_no_hardcoded_strings_test.dart`: quét thêm 16 tệp đã chuyển (kể cả `data/sync/connectivity_states.dart`) và kiểm bốn lớp cũ không còn.
- `flows_ja_test.dart`: hàm chọn/ghép và khóa tham số ở ba ngôn ngữ; mọi hành động ngoại tuyến có nhãn và động từ ở ba ngôn ngữ; màn "Cần mạng hay không?" bằng ja; **ja ở 5 màn không tràn ở chữ 200% và giao diện tối**.
- `connectivity_states_test` đổi sang `offlineActionLabel/Verb`; `connectivity_widgets_test`, `offline_actions_page_test`, `notes_page_test` cập nhật theo ARB.

## Việc còn lại của Q56
`editor` (~400 chuỗi), `auth`, `sync`, `gcal`, `privacy`, `comments`, `attachments`; `workspace/` (tạo, tham gia); còn trong `core/widgets`: `app_lock_strings`, `feature_off_strings`, `skeleton`, `logout_sheet`; nhãn vai trò (`WorkspaceRole.label/description`); tầng `data/` (lý do lỗi, mẫu); thanh điều hướng dưới; `repeat_text.dart`. Bản dịch en/ja là bản nháp, cần người bản ngữ rà lại trước khi phát hành.

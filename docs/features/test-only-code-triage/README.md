# Q71: rà 44 mục "chỉ test dùng" của dead_code_allow

> Nhánh: `chore/test-only-code-triage` · Ngày: 2026-12-11 · Gói: WP-19 (nối Q69)

## Kết quả
- **(a) Nối: 1.** `duplicateNote` nay là đường thật của `DriftNoteActionsRepository.duplicate` (trước đó Drift tự viết lại logic, nên nhân đôi một bản sao ra "X (bản sao) (bản sao)" thay vì "(bản sao 2)"). Test Drift mới khẳng định đếm tiếp; hành vi SCR-NOTE-ACTIONS không đổi ở màn nên không cần ảnh.
- **(b) Xóa/chuyển: 3.** `AttachmentPolicy` và `uniqueFileName` (cả `data/notes/attachment_policy.dart`) là bản trùng lặp của `core/utils/attachment_rules.dart` đang dùng thật (`checkAttachment`, `cleanAttachmentName`, `uniqueAttachmentName`; còn `attachment_rules_test`): **xóa** cùng `attachment_policy_test.dart` (chỉ kiểm mã trùng đã chết) và các thứ chỉ phục vụ nó (`StoredTexts.fileFallback`, khóa ARB `storedFileFallback` ở vi/en/ja). `unzipStore` chỉ để test đọc lại zip: **chuyển** sang `test/support/zip_reader.dart`, giữ nguyên 3 test.
- **(c) Giữ: 41**, mỗi dòng trong `tool/dead_code_allow.txt` có gói WP, màn `SCR-*` và điều kiện mở khóa; `python3 tool/dead_code_scan.py --check --require-wp` kiểm điều này (chạy trong `run_all.sh`, test Python mới).
- Lát lớn không làm ở đây (cần nối nhiều màn hoặc cổng thật): nhóm WP-13 (xóa không gian, rời, bộ chuyển), WP-12 (ngoại tuyến), WP-15 (nhập/xuất, cài đặt), WP-17 (Google). Không có mục nào ngoài prototype ngoài cặp (b) ở trên, nên không xóa thêm.
- Ghi chú để Tech Lead: `estimateArchiveBytes` có trong prototype (`set-export.html` có dòng ước tính) nhưng màn Xuất của app chưa hiện; nối là lát nhỏ (1 màn, cần ảnh sáng/tối), tôi chưa làm vì cần quyết định hiển thị chỗ nào; đề nghị tạo mục riêng nếu muốn.

## Bảng quyết định (45 dòng: 44 mục cũ + khóa ARB `aboutVersionLine`)
| Mục | Nhóm | Gói WP | Màn | Quyết định | Lý do / điều kiện mở khóa |
|---|---|---|---|---|---|
| `FakeConnectivityService` | (c) giữ | WP-12 | SCR-SYNC-OFFLINE | giữ | lớp giả cho test/debug; giữ tới khi có máy thật/CI cần giả mạng khác |
| `FakeRemoteGateway` | (c) giữ | WP-07 | (đồng bộ) | giữ | cổng giả cho test/debug; mở khóa: khi có cổng Firebase thật thì test chuyển sang hợp đồng chung |
| `icsToEvents` | (c) giữ | WP-15 | SCR-SET-EXPORT | giữ | đọc .iCalendar; mở khóa: màn Nhập lịch |
| `importJson` | (c) giữ | WP-15 | SCR-SET-EXPORT | giữ | đọc gói JSON; mở khóa: màn Nhập gói xuất |
| `markdownToNote` | (c) giữ | WP-15 | SCR-NOTE-EXPORT | giữ | đọc Markdown; mở khóa: nhập ghi chú từ Markdown |
| `estimateArchiveBytes` | (c) giữ | WP-15 | SCR-SET-EXPORT | giữ | prototype có dòng ước tính dung lượng; mở khóa: thêm dòng ước tính vào màn Xuất (lát nhỏ, cần ảnh sáng/tối) |
| `parseShareLink` | (c) giữ | WP-14 | SCR-LINK-OPEN | giữ | phân tích liên kết https; mở khóa: khi có domain chia sẻ thật và màn mở liên kết |
| `changeEventTimeZone` | (c) giữ | WP-08 | SCR-CAL-TZ | giữ | đổi múi giờ giữ thời điểm; mở khóa: lựa chọn đổi múi giờ sự kiện ở màn sửa |
| `snapOutOfGap` | (c) giữ | WP-08 | SCR-CAL-TIME | giữ | đẩy giờ ra khỏi khoảng nhảy giờ mùa hè khi kéo giờ; mở khóa: kéo-thả giờ trên lưới ngày |
| `gcalRequestedScopes` | (c) giữ | WP-17 | SCR-GCAL-CONNECT | giữ | phạm vi OAuth chỉ đọc; mở khóa: cổng Google Calendar thật |
| `canModifyExternal` | (c) giữ | WP-17 | SCR-GCAL-OVERLAY | giữ | quy tắc chỉ-đọc cho sự kiện Google; mở khóa: cổng Google Calendar thật |
| `canConnectGcal` | (c) giữ | WP-17 | SCR-GCAL-CONNECT | giữ | kết nối cần mạng; mở khóa: cổng Google Calendar thật |
| `removeLinksForEvent` | (c) giữ | WP-09 | SCR-EVN-DELETED | giữ | tính liên kết bị gỡ khi xóa sự kiện; mở khóa: kho liên kết thật xử lý xóa sự kiện trong một giao dịch |
| `removeLinksForNote` | (c) giữ | WP-09 | SCR-EVN-DELETED | giữ | tính liên kết bị gỡ khi xóa ghi chú; mở khóa: như trên |
| `availableNoteActions` | (c) giữ | WP-01 | SCR-NOTE-ACTIONS | giữ | lọc hành động theo vai trò/thùng rác; mở khóa: sheet hành động lọc theo vai trò (đổi giao diện, cần ảnh) |
| `planFiguresFinal` | (c) giữ | WP-16 | SCR-PLAN-CURRENT | giữ | cờ số liệu gói đã chốt; mở khóa: chủ dự án chốt số liệu gói |
| `offlineOverflow` | (c) giữ | WP-16 | SCR-PLAN-LIMIT | giữ | mục vượt giới hạn tạo ngoại tuyến; mở khóa: đồng bộ thật áp giới hạn |
| `canSendAnalytics` | (c) giữ | WP-15 | SCR-PRIV-CONSENT | giữ | điều kiện gửi đo lường; mở khóa: bộ gửi đo lường thật |
| `planReminders` | (c) giữ | WP-11 | SCR-NOTIF-REMINDER | giữ | kế hoạch nhắc nhiều sự kiện, cắt theo giới hạn hệ điều hành; mở khóa: bộ hẹn nhắc nối nhiều sự kiện |
| `findOwnershipIssue` | (c) giữ | WP-13 | SCR-WS-TRANSFER-CONFIRM | giữ | bất biến một chủ sở hữu; mở khóa: kho thành viên thật kiểm bất biến |
| `applyLeave` | (c) giữ | WP-13 | SCR-WS-LEAVE | giữ | áp dụng rời không gian; mở khóa: kho thành viên thật |
| `checkRemoveMember` | (c) giữ | WP-13 | SCR-WS-MEMBER-DETAIL | giữ | quyền xóa thành viên; mở khóa: nối nút Xóa thành viên vào kiểm tra này |
| `effectiveSwipe` | (c) giữ | WP-15 | SCR-SET-GESTURES | giữ | hành động vuốt thực tế; mở khóa: danh sách ghi chú đọc cài đặt vuốt |
| `shouldOfferSetup` | (c) giữ | WP-15 | SCR-SET-SETUP | giữ | gợi ý thiết lập lần đầu; mở khóa: luồng sau đăng nhập gọi gợi ý |
| `shortcutFor` | (c) giữ | WP-15 | SCR-SET-SHORTCUTS | giữ | tra phím tắt; mở khóa: bàn phím ngoài / iPad |
| `loadPhase` | (c) giữ | WP-12 | SCR-SYNC-LOADING | giữ | pha tải của màn mở app; mở khóa: màn mở app đọc pha thật |
| `tasksAssignedTo` | (c) giữ | WP-10 | SCR-MEET-TODO | giữ | việc giao cho một người; mở khóa: lọc việc theo người trên Lịch |
| `purgeDue` | (c) giữ | WP-13 | SCR-WS-DELETE | giữ | đến hạn xóa thật; mở khóa: máy chủ/tác vụ xóa không gian thật |
| `holdProgress` | (c) giữ | WP-13 | SCR-WS-DELETE | giữ | tiến độ giữ nút; mở khóa: nút giữ để xóa dùng tiến độ này |
| `holdCompleted` | (c) giữ | WP-13 | SCR-WS-DELETE | giữ | hoàn tất giữ nút; mở khóa: như trên |
| `canDeleteWorkspace` | (c) giữ | WP-13 | SCR-WS-DELETE | giữ | quyền xóa không gian; mở khóa: nút xóa ở Cài đặt không gian kiểm theo hàm này |
| `totalUnreadElsewhere` | (c) giữ | WP-13 | SCR-WS-SWITCHER | giữ | tổng chưa đọc ở không gian khác; mở khóa: huy hiệu ở bộ chuyển không gian |
| `OfflineNoData` | (c) giữ | WP-12 | SCR-SYNC-OFFLINE | giữ | trang 'chưa có dữ liệu, cần mạng'; mở khóa: màn dùng nó khi ngoại tuyến lần đầu |
| `inboxUnreadProvider` | (c) giữ | WP-11 | SCR-NOTIF-LIST | giữ | số chưa đọc; mở khóa: huy hiệu chuông ở đầu trang |
| `featureAvailableProvider` | (c) giữ | WP-15 | SCR-PRIV-KILLSWITCH | giữ | cờ tắt tính năng từ xa; mở khóa: cờ từ xa thật |
| `reminderAutoSyncProvider` | (c) giữ | WP-11 | SCR-NOTIF-REMINDER | giữ | tự đồng bộ lịch nhắc khi sự kiện đổi; mở khóa: bộ hẹn nhắc thật khả dụng |
| `notesPrefsProvider` | (c) giữ | WP-15 | SCR-SET-NOTES | giữ | tùy chọn ghi chú theo phạm vi; mở khóa: màn danh sách đọc tùy chọn này |
| `setupDoneProvider` | (c) giữ | WP-15 | SCR-SET-SETUP | giữ | đã thiết lập lần đầu; mở khóa: luồng sau đăng nhập |
| `NoteSearchIndex` | (c) giữ | WP-19 | (Tìm kiếm) | giữ | chỉ mục tìm kiếm bất biến trong bộ nhớ; mở khóa: tìm kiếm trên >5.000 ghi chú cần chỉ mục thay cho quét tuần tự |
| `knownMessages` | (c) giữ | WP-18 | (test) | giữ | móc cho test đối chiếu bảng thông báo; giữ |
| `aboutVersionLine` | (c) giữ | WP-18 | (test) | giữ | khóa mẫu của test l10n runtime; giữ |
| `duplicateNote` | (a) nối | WP-01 | SCR-NOTE-ACTIONS | nối | NỐI: DriftNoteActionsRepository.duplicate dùng hàm thuần này (đếm tiếp (bản sao 2), test Drift mới) |
| `AttachmentPolicy` | (b) xóa/chuyển | WP-02 | SCR-NOTE-ATTACH | xóa | XÓA: trùng lặp với core/utils/attachment_rules.dart (đang dùng thật); xóa cùng attachment_policy_test |
| `uniqueFileName` | (b) xóa/chuyển | WP-02 | SCR-NOTE-ATTACH | xóa | XÓA: trùng với uniqueAttachmentName đang dùng |
| `unzipStore` | (b) xóa/chuyển | WP-15 | SCR-SET-EXPORT | chuyển | CHUYỂN sang test/support/zip_reader.dart: chỉ test dùng, ứng dụng chưa có màn nhập gói |

## Kiểm tra
`flutter analyze` sạch; toàn bộ test Flutter đạt; `bash tool/tests/run_all.sh` đạt; `python3 tool/dead_code_scan.py --check --require-wp` thoát 0.

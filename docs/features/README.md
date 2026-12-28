# Mục lục tài liệu chức năng

> Tệp này SINH RA từ phần đầu của `docs/features/*/README.md` bằng `python3 tool/features_index.py`; đừng sửa tay ở đây.
> Mỗi dòng đọc từ chính README (tiêu đề, `Gói:`, `SCR-*` trong khối trích dẫn đầu); chỗ nào README không ghi thì để trống. Mẫu viết README: [`_TEMPLATE.md`](_TEMPLATE.md).

| Thư mục | Tiêu đề | Gói | Màn |
|---|---|---|---|
| [a11y-reading-order](a11y-reading-order/README.md) | Q75: thứ tự đọc của trình đọc màn hình ở 8 màn chính | WP-19 |  |
| [a11y-reading-order-new-screens](a11y-reading-order-new-screens/README.md) | Q93: thứ tự đọc của trình đọc màn hình cho các màn đổi ở Q76–Q90 | WP-19 |  |
| [a11y-semantics](a11y-semantics/README.md) | Trợ năng: kiểm toán Semantics, công tắc giảm chuyển động và chữ đậm |  |  |
| [accent-text-contrast](accent-text-contrast/README.md) | Q278: chữ màu hổ phách đủ tương phản |  |  |
| [account-delete-client](account-delete-client/README.md) | Xóa tài khoản ở máy khách (gói Spark, không Functions) |  |  |
| [account-page](account-page/README.md) | Tài khoản và đăng nhập |  |  |
| [analytics-allowlist-guard](analytics-allowlist-guard/README.md) | Q98: test quét mã giữ cho đo lường không bị lạm dụng | WP-15 |  |
| [analytics-events](analytics-events/README.md) | Q95: ghi các sự kiện đo lường ở đúng thao tác | WP-15 |  |
| [analytics-gate](analytics-gate/README.md) | Q92: cổng đo lường `AnalyticsSink` | WP-15 | `SCR-PRIV-CONSENT` |
| [app-content-by-workspace](app-content-by-workspace/README.md) | Nội dung đọc/ghi đúng không gian đang chọn (Q189, phần 1) |  |  |
| [app-content-by-workspace-2](app-content-by-workspace-2/README.md) | Nội dung theo không gian, phần 2 (Q189) |  |  |
| [app-content-by-workspace-3](app-content-by-workspace-3/README.md) | Nội dung theo không gian, phần 3 (Q189 phần 2b) |  |  |
| [app-icon](app-icon/README.md) | Icon ứng dụng BestMemo |  |  |
| [app-invite-real](app-invite-real/README.md) | Mời bằng mã và tham gia không gian chung (lát A4) |  |  |
| [app-lock](app-lock/README.md) | Khóa ứng dụng |  |  |
| [app-multi-workspace-sync](app-multi-workspace-sync/README.md) | Đồng bộ nhiều không gian chung (lát A2 của R3-DESIGN, không đổi giao diện) |  |  |
| [app-workspace-account-cleanup](app-workspace-account-cleanup/README.md) | Xóa tài khoản khi có không gian chung, và đồng bộ bị từ chối (lát A3, phần 2) |  |  |
| [app-workspace-id-schema](app-workspace-id-schema/README.md) | Lược đồ DB: cột `workspace_id` (Drift v15), chỉ nội bộ |  |  |
| [app-workspace-real-admin](app-workspace-real-admin/README.md) | Quản trị không gian chung thật (lát A3 của R3-DESIGN, phần 1) |  |  |
| [attach-event-picker](attach-event-picker/README.md) | Q302: bảng chọn sự kiện để gắn lại ghi chú |  |  |
| [attach-file-picker](attach-file-picker/README.md) | Đính kèm tệp/ảnh thật ở bản release |  | `SCR-NOTE-ATTACH`, `SCR-NOTE-IMAGES` |
| [attachment-path-after-update](attachment-path-after-update/README.md) | Ảnh/tệp đính kèm vẫn tìm thấy sau khi iOS đổi thư mục app |  |  |
| [auth-apple](auth-apple/README.md) | Đăng nhập Apple thật (iOS) — lát 3: sign_in_with_apple có nonce, entitlements theo flavor |  |  |
| [auth-firebase-email](auth-firebase-email/README.md) | Đăng nhập Email/Password bằng Firebase Auth (LOGIC-FIRST L2 = Q148) |  |  |
| [auth-google](auth-google/README.md) | Đăng nhập Google thật — lát 2: adapter google_sign_in, URL scheme iOS theo flavor, Android |  |  |
| [auth-providers](auth-providers/README.md) | Đăng nhập Google/Apple — lát 1: cổng nhà cung cấp, lỗi có kiểu, liên kết, nút trên màn đăng nhập |  |  |
| [author-names-offline](author-names-offline/README.md) | Tên người viết ở không gian chung khi không có mạng (Q385) |  |  |
| [backlog-lint](backlog-lint/README.md) | Lint khuôn docs/BACKLOG.md |  |  |
| [calendar-default-view](calendar-default-view/README.md) | Kiểu xem mặc định của Lịch | WP-19 |  |
| [calendar-editor-shortcuts](calendar-editor-shortcuts/README.md) | Q89: phím tắt màn Lịch (và phần soạn thảo) | WP-15/WP-08/WP-02 | `SCR-SET-SHORTCUTS`, `SCR-CAL-MONTH` |
| [calendar-full-range](calendar-full-range/README.md) | Q299: lịch và việc ở mọi ngày có trong máy |  |  |
| [calendar-meeting-marks](calendar-meeting-marks/README.md) | Họp và ghi chú: dấu ghi chú trên lịch và bộ lọc | WP-10 | `SCR-MEET-MARKS` |
| [calendar-settings](calendar-settings/README.md) | Cài đặt lịch (thời lượng mặc định) |  |  |
| [calendar-soon-buttons](calendar-soon-buttons/README.md) | Nút ở các màn Lịch mở màn thật (Q258) |  |  |
| [calendar-time-color-delete](calendar-time-color-delete/README.md) | Lịch: chọn giờ 15 phút, chọn màu, xóa theo phạm vi, lịch khi ngoại tuyến | WP-08 | `SCR-CAL-TIME`, `SCR-CAL-COLOR`, `SCR-CAL-DELETE`, `SCR-CAL-OFFLINE` |
| [calendar-tz-dst-wiring](calendar-tz-dst-wiring/README.md) | Đổi múi giờ giữ đúng thời điểm và đẩy giờ khỏi khoảng nhảy giờ mùa hè | WP-08 | `SCR-CAL-TZ`, `SCR-CAL-TIME` |
| [calendar-week-numbers](calendar-week-numbers/README.md) | Hiện số tuần ISO ở lịch tháng |  |  |
| [cleared-fields-sync](cleared-fields-sync/README.md) | Bỏ lời nhắc, bỏ giờ, tắt lặp phải đồng bộ (tìm thấy ở Q275) |  |  |
| [clipped-text-sheets](clipped-text-sheets/README.md) | Quét chữ bị cắt ở bảng trượt, hộp thoại và trạng thái lỗi/trống/ngoại tuyến (Q350) |  |  |
| [clipped-text-sweep](clipped-text-sweep/README.md) | Quét chữ bị cắt ở mọi màn (200%, 300 px, 402 px) |  |  |
| [comments-filters-counts](comments-filters-counts/README.md) | Danh sách bình luận: số đếm, bộ lọc và thẻ luồng đầy đủ hơn | WP-19 | `SCR-CMT-LIST` |
| [comments-paging](comments-paging/README.md) | Tải bình luận theo con trỏ và báo mất quyền |  |  |
| [comments-ui](comments-ui/README.md) | Bình luận neo đoạn (lát 1) | WP-07 | `SCR-CMT-LIST`, `SCR-CMT-NEW`, `SCR-CMT-THREAD`, `SCR-CMT-ORPHAN` |
| [compressed-backup](compressed-backup/README.md) | Gói xuất được nén (Q359) |  |  |
| [container-size-burndown-1](container-size-burndown-1/README.md) | Giảm `Container(width/height)` số cứng, đợt 1 | WP-19 |  |
| [container-size-burndown-2](container-size-burndown-2/README.md) | Giảm `Container(width/height)` số cứng, đợt 2 | WP-19 |  |
| [container-size-burndown-3](container-size-burndown-3/README.md) | Dọn Container(width/height) cứng: đợt 3 (Q117) |  |  |
| [container-size-burndown-4](container-size-burndown-4/README.md) | Dọn Container(width/height) cứng: đợt 4 (Q117) |  |  |
| [container-size-burndown-5](container-size-burndown-5/README.md) | Dọn Container(width/height) cứng: đợt 5 (Q117) |  |  |
| [container-size-burndown-6](container-size-burndown-6/README.md) | Dọn Container(width/height) cứng: đợt 6 (Q117) |  |  |
| [container-size-burndown-7](container-size-burndown-7/README.md) | Dọn Container(width/height) cứng: đợt 7 (Q117) |  |  |
| [container-size-burndown-8](container-size-burndown-8/README.md) | Dọn Container(width/height) cứng: đợt 8 (Q117) |  |  |
| [container-size-burndown-9](container-size-burndown-9/README.md) | Dọn Container(width/height) cứng: đợt 9, xong Q117 |  |  |
| [core-widgets-spacing-burndown](core-widgets-spacing-burndown/README.md) | Giảm số cứng khoảng cách/bo góc ở `core/widgets` (đợt 1) | WP-19 |  |
| [core-widgets-spacing-burndown-2](core-widgets-spacing-burndown-2/README.md) | Giảm số cứng khoảng cách/bo góc ở `core/widgets` (đợt 2) | WP-19 |  |
| [core-widgets-spacing-burndown-3](core-widgets-spacing-burndown-3/README.md) | Giảm số cứng khoảng cách/bo góc ở `core/widgets` và `app_shell` (đợt 3, xong Q110) | WP-19 |  |
| [daily-note](daily-note/README.md) | Ghi chú hằng ngày (SCR-DAY-DAILY) |  |  |
| [daily-note-trashed](daily-note-trashed/README.md) | Q291: ghi chú ngày và chế độ họp khi ghi chú vào thùng rác |  |  |
| [date-page-viewer-commands](date-page-viewer-commands/README.md) | Trang ngày cho người chỉ đọc |  |  |
| [day-done-sync](day-done-sync/README.md) | Hoàn thành công việc ở Lịch và Ghi chú |  |  |
| [db-open-failure](db-open-failure/README.md) | Không mở được dữ liệu trên máy (Q325) |  |  |
| [db-per-user](db-per-user/README.md) | DB cục bộ tách theo người dùng |  |  |
| [dead-code-allow-guard](dead-code-allow-guard/README.md) | Q100: bảo vệ danh sách ngoại lệ mã chết | WP-19 |  |
| [dead-code-sweep](dead-code-sweep/README.md) | Q69: quét mã chết trong app/lib | WP-19 |  |
| [dead-code-test-only-pair](dead-code-test-only-pair/README.md) | Xử lý hai mục "test_only" của dead_code_scan | WP-19 |  |
| [default-reminder](default-reminder/README.md) | Q269: lời nhắc mặc định |  |  |
| [delete-account-providers](delete-account-providers/README.md) | Xóa tài khoản cho người chỉ dùng Google/Apple (Q199) |  | `SCR-AUTH-DELETE-CONFIRM` |
| [delete-account-real-steps](delete-account-real-steps/README.md) | Xóa tài khoản: xử lý không gian bằng dữ liệu thật |  |  |
| [device-time-zone](device-time-zone/README.md) | Múi giờ theo máy khi chưa chọn ở Hồ sơ (Q254) |  |  |
| [duplicate-note-attributes](duplicate-note-attributes/README.md) | Bản sao ghi chú giữ màu, biểu tượng, thẻ ở máy khác (tìm thấy ở Q279) |  |  |
| [edit-after-remote-delete](edit-after-remote-delete/README.md) | Q289: mục đang sửa bị máy khác xóa |  |  |
| [edit-ime-offline](edit-ime-offline/README.md) | Gõ tiếng Việt/Nhật (IME) và sửa ngoại tuyến rồi gộp |  |  |
| [edit-presence](edit-presence/README.md) | Ai đang xem ghi chú (hiện diện) |  |  |
| [editor-comment-underline](editor-comment-underline/README.md) | Trình soạn thảo: đoạn có bình luận được tô nhạt, nút bình luận ở tiêu đề | WP-19 | `SCR-NOTE-EDIT` |
| [editor-header-compact](editor-header-compact/README.md) | Đầu màn soạn ghi chú gọn: 3 nút nhanh và menu "Thêm" | WP-19 | `SCR-EDIT-NOTE` |
| [editor-inline-format](editor-inline-format/README.md) | Định dạng chữ trong dòng: in đậm, nghiêng, gạch chân | WP-19 | `SCR-EDIT-NOTE` |
| [editor-note-trashed](editor-note-trashed/README.md) | Đang soạn mà ghi chú bị đưa vào thùng rác (Q287) |  |  |
| [editor-open-last](editor-open-last/README.md) | Q90: mở lại ghi chú đang sửa dở khi mở app | WP-15/WP-02 | `SCR-SET-NOTES` |
| [editor-reads-notes-prefs](editor-reads-notes-prefs/README.md) | Q88: trình soạn thảo đọc cài đặt Ghi chú | WP-15/WP-02 | `SCR-SET-NOTES`, `SCR-EDITOR` |
| [empty-trash-function](empty-trash-function/README.md) | Q265: máy chủ dọn thùng rác quá 30 ngày ở không gian chung |  |  |
| [event-meeting-mode](event-meeting-mode/README.md) | Chế độ họp và Chữ thành sự kiện |  |  |
| [event-note-series](event-note-series/README.md) | Chuỗi họp, so với lần trước, ghi chú của sự kiện đã xóa (lát 2) | WP-09 | `SCR-EVN-SERIES`, `SCR-EVN-PREVIOUS`, `SCR-EVN-DELETED`, `SCR-MEET-SERIES` |
| [event-note-sheet](event-note-sheet/README.md) | Ghi chú gắn với sự kiện (lát 1) | WP-09 | `SCR-EVN-NOTE`, `SCR-EVN-ACCESS`, `SCR-EVN-OFFLINE` |
| [event-search-dates](event-search-dates/README.md) | Ngày trong kết quả Tìm kiếm sự kiện (Q306) |  |  |
| [export-estimated-size](export-estimated-size/README.md) | Q74: khối "Dung lượng ước tính" ở màn Xuất dữ liệu | WP-15 | `SCR-SET-EXPORT` |
| [export-file-sink](export-file-sink/README.md) | Xuất ghi chú ra tệp thật ở bản release |  |  |
| [export-import-limits](export-import-limits/README.md) | Xuất dữ liệu: báo trước phần không nhập lại được (Q345) |  |  |
| [export-share-once](export-share-once/README.md) | Bấm "Chia sẻ" hai lần chỉ mở một hộp chia sẻ (Q392) |  |  |
| [find-replace-tables](find-replace-tables/README.md) | Q271: tìm và thay thế trong ô bảng |  |  |
| [firebase-config](firebase-config/README.md) | Cấu hình Firebase theo flavor |  |  |
| [firebase-emulator-rules](firebase-emulator-rules/README.md) | Nền Firebase: .firebaserc đúng project và chạy test Rules bằng Emulator |  |  |
| [firebase-project-best-note](firebase-project-best-note/README.md) | App nối project Firebase mới `best-note-cfce7` |  |  |
| [first-download-status](first-download-status/README.md) | Màn đồng bộ cho biết đang tải dữ liệu lần đầu (Q303) |  |  |
| [first-sync-permission](first-sync-permission/README.md) | Lượt đồng bộ đầu tiên bị Rules từ chối (`DocPermissionDenied`) |  |  |
| [flutter-token-scan-ratchet](flutter-token-scan-ratchet/README.md) | Bộ quét token phía Flutter: kết quả kiểm và bánh cóc cho ngoài `lib/features` | WP-19 |  |
| [folder-drag-order](folder-drag-order/README.md) | Q280: kéo thả đổi thứ tự thư mục |  |  |
| [folders-real-count](folders-real-count/README.md) | Màn Thư mục đếm ghi chú thật |  |  |
| [folders-tags-refresh](folders-tags-refresh/README.md) | Thư mục và thẻ tự cập nhật |  |  |
| [font-size-ts-helper](font-size-ts-helper/README.md) | Q59: cỡ chữ cứng trong `ts(màu, cỡ)` thành token (WP-19 lát 7) |  |  |
| [gcal-readonly](gcal-readonly/README.md) | Lịch Google chỉ đọc (WP-17) |  |  |
| [global-error-handling](global-error-handling/README.md) | Q72: bắt lỗi toàn cục, nhật ký lỗi cục bộ và khối "Có lỗi xảy ra" | WP-19 |  |
| [golden-multilang-key-screens](golden-multilang-key-screens/README.md) | Q70: golden 8 màn chính ở vi/en/ja | WP-18/WP-19 |  |
| [golden-new-screens](golden-new-screens/README.md) | Q91: golden cho các màn đổi giao diện ở Q76–Q89 | WP-19 |  |
| [haptics-setting-effect](haptics-setting-effect/README.md) | Rung và âm thanh thao tác theo đúng cài đặt (Q257) |  |  |
| [help-copy-truth](help-copy-truth/README.md) | Trợ giúp, câu hỏi thường gặp, điều khoản, dòng phụ Cài đặt: đối chiếu với app (Q372) |  |  |
| [help-faq](help-faq/README.md) | Trợ giúp (câu hỏi thường gặp) |  |  |
| [hide-demo-screens](hide-demo-screens/README.md) | Ẩn màn thử và bỏ tên mẫu ở lời mời |  |  |
| [hide-unavailable-entries](hide-unavailable-entries/README.md) | Q262: ẩn lối vào dẫn tới "chưa khả dụng ở bản này" |  |  |
| [high-contrast](high-contrast/README.md) | Q272: tăng độ tương phản |  |  |
| [i18n-calendar](i18n-calendar/README.md) | Đa ngôn ngữ cho nhóm Lịch (Q48, phần 2/2) |  |  |
| [i18n-data-layer-1](i18n-data-layer-1/README.md) | Q61 lát 1: nhật ký cài đặt theo ngôn ngữ (chữ ở tầng `data/`) |  |  |
| [i18n-data-layer-2](i18n-data-layer-2/README.md) | Q61 lát 2: mẫu ghi chú có sẵn theo ngôn ngữ |  |  |
| [i18n-data-layer-3](i18n-data-layer-3/README.md) | Q61 lát 3: mã lỗi có kiểu (`ErrCode`) thay cho tra bảng theo chữ |  |  |
| [i18n-data-layer-4](i18n-data-layer-4/README.md) | Q61 lát 4: nhãn vai trò, "Khóa lại sau" và xung đột vai trò chuyển sang ARB |  |  |
| [i18n-data-layer-5](i18n-data-layer-5/README.md) | Q61 lát 5: lời nhắc kiểm tên và quy tắc không gian chuyển sang ErrCode + ARB |  |  |
| [i18n-data-layer-6](i18n-data-layer-6/README.md) | Q61 lát 6: nhãn thời gian ghi chú là giá trị có kiểu (`NoteTime`) |  |  |
| [i18n-data-layer-7](i18n-data-layer-7/README.md) | Q61 lát 7: lời nhắc kiểm tên thẻ/thư mục/mẫu và "còn N ngày" theo ngôn ngữ |  |  |
| [i18n-data-layer-8](i18n-data-layer-8/README.md) | Q61 lát 8: lý do xác thực có kiểu, bỏ chuỗi Việt chết ở khóa, đính kèm, ma trận quyền |  |  |
| [i18n-data-layer-9](i18n-data-layer-9/README.md) | Q61 lát 9 (kết): quét chuỗi cứng `lib/data/**` và `lib/core/**`, sửa các chỗ rò còn lại |  |  |
| [i18n-foundation](i18n-foundation/README.md) | Nền tảng đa ngôn ngữ (vi/en/ja) |  |  |
| [i18n-hardcode-pr-gate](i18n-hardcode-pr-gate/README.md) | Rà chỗ hở của bộ quét chuỗi cứng và thêm quét còn thiếu | WP-18 |  |
| [i18n-ja-all-routes](i18n-ja-all-routes/README.md) | Q57: duyệt mọi route ở ja/en, chữ 200%, sáng/tối |  |  |
| [i18n-notes-calendar](i18n-notes-calendar/README.md) | Đa ngôn ngữ cho nhóm Ghi chú (Q48, phần 1/2) |  |  |
| [i18n-rest](i18n-rest/README.md) | Đa ngôn ngữ phần còn lại, đợt 1: quản trị không gian, thành viên, sheet giao việc (Q56) |  |  |
| [i18n-rest-auth](i18n-rest-auth/README.md) | Đa ngôn ngữ phần còn lại, đợt 6: Xác thực (Q56) |  |  |
| [i18n-rest-collab](i18n-rest-collab/README.md) | Đa ngôn ngữ phần còn lại, đợt 5: Bình luận, Tệp đính kèm, Ảnh (Q56) |  |  |
| [i18n-rest-core](i18n-rest-core/README.md) | Đa ngôn ngữ phần còn lại, đợt 11: nhãn vai trò, ma trận quyền, thanh điều hướng dưới (Q56) |  |  |
| [i18n-rest-data-1](i18n-rest-data-1/README.md) | Đa ngôn ngữ phần còn lại, đợt 12: thông báo lỗi của tầng dữ liệu (Q56) |  |  |
| [i18n-rest-editor-1](i18n-rest-editor-1/README.md) | Đa ngôn ngữ phần còn lại, đợt 9: Trình soạn thảo, phần 1 (Q56) |  |  |
| [i18n-rest-editor-2](i18n-rest-editor-2/README.md) | Đa ngôn ngữ phần còn lại, đợt 10: Trình soạn thảo, phần 2 (Q56) |  |  |
| [i18n-rest-final](i18n-rest-final/README.md) | Đa ngôn ngữ phần còn lại, đợt 13: nghiệm thu quét toàn bộ giao diện (Q56) |  |  |
| [i18n-rest-flows](i18n-rest-flows/README.md) | Đa ngôn ngữ phần còn lại, đợt 3: hủy diệt không gian, kết nối, luồng thông báo, các lần họp (Q56) |  |  |
| [i18n-rest-gcal-workspace](i18n-rest-gcal-workspace/README.md) | Đa ngôn ngữ phần còn lại, đợt 8: Lịch Google và Không gian làm việc (Q56) |  |  |
| [i18n-rest-library](i18n-rest-library/README.md) | Đa ngôn ngữ phần còn lại, đợt 2: Tìm kiếm, Thùng rác, Thẻ, Thư mục (Q56) |  |  |
| [i18n-rest-privacy](i18n-rest-privacy/README.md) | Đa ngôn ngữ phần còn lại, đợt 4: Quyền riêng tư, khóa ứng dụng, tính năng tạm tắt, đăng xuất (Q56) |  |  |
| [i18n-rest-sync](i18n-rest-sync/README.md) | Đa ngôn ngữ phần còn lại, đợt 7: Đồng bộ (Q56) |  |  |
| [i18n-settings](i18n-settings/README.md) | Đa ngôn ngữ cho Cài đặt, đợt 1 (Q49, phần 2a) |  |  |
| [i18n-settings-final](i18n-settings-final/README.md) | Đa ngôn ngữ cho Cài đặt, đợt cuối (Q49, hoàn tất) |  |  |
| [i18n-settings-rest](i18n-settings-rest/README.md) | Đa ngôn ngữ cho Cài đặt, đợt 2a: danh mục và ba màn (Q49, phần 2b) |  |  |
| [i18n-settings-share](i18n-settings-share/README.md) | Đa ngôn ngữ cho Gói, Thông báo và Chia sẻ (Q49, lát 1/2) |  |  |
| [i18n-stored-strings](i18n-stored-strings/README.md) | Q65: chuỗi lưu vào dữ liệu chốt theo ngôn ngữ lúc tạo | WP-18 |  |
| [import-calendar](import-calendar/README.md) | Q292: nhập sự kiện, việc và mẫu |  |  |
| [import-folders](import-folders/README.md) | Q290: nhập giữ thư mục |  |  |
| [import-keeps-everything](import-keeps-everything/README.md) | Nhập lại bản sao lưu không mất dữ liệu (Q353) |  |  |
| [import-notes](import-notes/README.md) | Q283: nhập ghi chú |  |  |
| [import-zip](import-zip/README.md) | Q286: nhập thẳng gói zip |  |  |
| [intro-honest-copy](intro-honest-copy/README.md) | Trang giới thiệu nói đúng điều app làm được |  |  |
| [invite-ask-honest](invite-ask-honest/README.md) | Nút xin lời mời mới gửi thật |  |  |
| [invite-deep-link](invite-deep-link/README.md) | Liên kết mời dạng scheme riêng của app (Q194, phần còn lại của A4) |  |  |
| [ios-notifications-share-setup](ios-notifications-share-setup/README.md) | Cấu hình iOS cho thông báo và chia sẻ tệp (+ kiểm tra Android) |  |  |
| [keep-rejected-personal](keep-rejected-personal/README.md) | Không còn quyền sửa: giữ bản của mình ở không gian cá nhân |  |  |
| [keep-text-after-removal](keep-text-after-removal/README.md) | "Giữ thành ghi chú mới" sau khi bị gỡ khỏi không gian (Q386) |  |  |
| [kept-damaged-files](kept-damaged-files/README.md) | Bản dữ liệu hỏng được giữ lại (Q340) |  |  |
| [large-text-auth](large-text-auth/README.md) | Màn đăng nhập/pháp lý ở cỡ chữ 200% |  |  |
| [large-text-profile](large-text-profile/README.md) | Hồ sơ ở cỡ chữ lớn (200%) |  |  |
| [legal-delete-truth](legal-delete-truth/README.md) | "Trước khi xóa" nói đủ, điều khoản không còn nút giả (Q371) |  |  |
| [legal-draft-wording](legal-draft-wording/README.md) | Màn điều khoản: bỏ mã nội bộ, ghi chú bản nháp đúng (Q367) |  |  |
| [live-role](live-role/README.md) | Vai của mình theo máy chủ khi app đang mở (Q386) |  |  |
| [local-migration-core](local-migration-core/README.md) | Đưa dữ liệu `local` vào tài khoản: lõi `LocalDataMigrator` (lát M1, chỉ nội bộ) |  |  |
| [local-migration-prompt](local-migration-prompt/README.md) | Hộp hỏi "Đưa dữ liệu trên máy này vào tài khoản?" (lát M2) |  |  |
| [local-migration-settings](local-migration-settings/README.md) | Cài đặt "Dữ liệu trên máy này": đưa vào sau, hoàn tác 7 ngày, tạm dừng khi hạn mức |  |  |
| [local-reminders](local-reminders/README.md) | Nhắc hẹn cục bộ thật (thông báo của hệ điều hành) |  |  |
| [locale-format-audit](locale-format-audit/README.md) | Q64: định dạng ngày, giờ, số, dung lượng theo intl và ngôn ngữ ứng dụng | WP-18 |  |
| [login-cleanup](login-cleanup/README.md) | Dọn màn đăng nhập cũ |  |  |
| [login-local-mode-honest](login-local-mode-honest/README.md) | Đăng nhập trung thực khi chưa có đăng nhập đám mây |  |  |
| [login-provider-errors](login-provider-errors/README.md) | Đăng nhập hỏng: bảng từng trường hợp (Q348) |  |  |
| [meeting-find-todo](meeting-find-todo/README.md) | Tìm trong ghi chú họp + Việc từ cuộc họp |  |  |
| [member-dialog-empty-name](member-dialog-empty-name/README.md) | Thành viên chưa có tên không còn để chỗ trống giữa câu |  |  |
| [month-cell-more-allday](month-cell-more-allday/README.md) | Ô ngày lịch tháng: nền theo số sự kiện, dấu cả ngày, nhãn đọc được | WP-19 | `SCR-CAL-MONTH` |
| [month-day-row-spacing](month-day-row-spacing/README.md) | Lịch tháng: dòng ngày ở bảng dưới có khoảng thở giữa "Mở ngày" và "+ Thêm" | WP-19 | `SCR-CAL-MONTH` |
| [month-grid-200-scale](month-grid-200-scale/README.md) | Lưới tháng ở cỡ chữ 200% |  |  |
| [month-hint-arrows](month-hint-arrows/README.md) | Lịch tháng: mũi tên đổi tháng nhỏ ở dòng gợi ý | WP-19 | `SCR-CAL-MONTH` |
| [new-screens-a11y-sweep](new-screens-a11y-sweep/README.md) | Quét a11y các màn đổi trong đợt Q118–Q134 | WP-19 |  |
| [no-soon-toasts](no-soon-toasts/README.md) | Q260: bỏ các nút chỉ báo "sẽ có ở bước sau" |  |  |
| [note-actions](note-actions/README.md) | Thao tác ghi chú: ghim, thư mục, thẻ, nhân đôi, xóa · Ghim và Gần đây · Ghi chú nhanh | WP-01 | `SCR-NOTE-ACTIONS`, `SCR-NOTE-PINNED`, `SCR-NOTE-QUICK` |
| [note-attach-image](note-attach-image/README.md) | Tệp đính kèm và ảnh trong ghi chú (lát 1: lưu cục bộ) | WP-02 | `SCR-NOTE-ATTACH`, `SCR-NOTE-IMAGE` |
| [note-export-lock](note-export-lock/README.md) | Xuất ghi chú và khóa từng ghi chú |  |  |
| [note-find-collapse](note-find-collapse/README.md) | Tìm trong ghi chú và gập/mở mục | WP-03 | `SCR-NOTE-FIND`, `SCR-NOTE-COLLAPSE` |
| [note-find-replace](note-find-replace/README.md) | Q268: thay thế trong một ghi chú (SCR-EDIT-FIND) |  |  |
| [note-long-doc](note-long-doc/README.md) | Ghi chú dài (5000+ khối) |  |  |
| [note-readonly-outline](note-readonly-outline/README.md) | Ghi chú chỉ đọc theo vai trò và mục lục | WP-03 | `SCR-EDIT-READONLY`, `SCR-NOTE-OUTLINE` |
| [note-style-checkdue-backlink](note-style-checkdue-backlink/README.md) | Màu/biểu tượng ghi chú, Checklist có hạn và nhắc, Liên kết giữa ghi chú |  |  |
| [note-textstyle-table](note-textstyle-table/README.md) | Kiểu chữ, tô sáng và bảng trong ghi chú | WP-04 | `SCR-NOTE-TEXTSTYLE`, `SCR-NOTE-TABLE` |
| [note-versions-more](note-versions-more/README.md) | Lịch sử phiên bản: so sánh, đặt tên, dòng thời gian (lát 2) | WP-06 | `SCR-VER-COMPARE`, `SCR-VER-NAME`, `SCR-VER-SCRUB` |
| [note-versions-ui](note-versions-ui/README.md) | Lịch sử, xem và khôi phục phiên bản ghi chú |  |  |
| [note-view-live](note-view-live/README.md) | Q285: màn xem ghi chú tự cập nhật |  |  |
| [notes-fab-hold-hint](notes-fab-hold-hint/README.md) | Danh sách ghi chú: giữ nút "+" để chọn mẫu, kèm chú thích lần đầu | WP-19 | `SCR-NOTE-LIST` |
| [notes-loading-status](notes-loading-status/README.md) | Màn Ghi chú không báo "Đã đồng bộ" khi chưa tải được |  |  |
| [notes-sync-pill-truth](notes-sync-pill-truth/README.md) | Viên đồng bộ nói đúng trạng thái |  |  |
| [notes-views](notes-views/README.md) | Chế độ thư viện và Thư mục thông minh |  |  |
| [notice-under-sheet](notice-under-sheet/README.md) | Câu báo không bị bảng đang mở che (Q324) |  |  |
| [notif-filter-chips](notif-filter-chips/README.md) | Thông báo: chip lọc "Tất cả" và "Chưa đọc · N" | WP-19 | `SCR-NOTIF-LIST` |
| [notif-more](notif-more/README.md) | Thông báo: giờ yên lặng cho lời nhắc, hộp Thông báo |  |  |
| [notif-permission-flow](notif-permission-flow/README.md) | Luồng xin quyền thông báo (lát 1) | WP-11 | `SCR-NOTIF-PRIMER`, `SCR-NOTIF-OSPROMPT`, `SCR-NOTIF-DENIED`, `SCR-NOTIF-SETTINGS` |
| [notif-row-style](notif-row-style/README.md) | Thông báo: dạng dòng theo prototype (avatar kèm biểu tượng loại, nhãn "Mới", thẻ theo nhóm) | WP-19 | `SCR-NOTIF-LIST` |
| [offline-copy-truth](offline-copy-truth/README.md) | Báo mất mạng không hứa đồng bộ khi đồng bộ chưa chạy |  |  |
| [offline-prefs-honest](offline-prefs-honest/README.md) | Màn "Dùng khi không có mạng" chỉ nói điều app làm thật (Q255) |  |  |
| [one-hand-effect](one-hand-effect/README.md) | "Chế độ một tay" không có tác dụng (Q256) |  |  |
| [orphan-attachment-files](orphan-attachment-files/README.md) | Dọn tệp đính kèm mồ côi trên máy |  |  |
| [outbox-coalesce](outbox-coalesce/README.md) | Gộp thao tác outbox `update` liên tiếp |  |  |
| [outbox-stuck-op](outbox-stuck-op/README.md) | Q274: một thay đổi lỗi không giữ cả hàng đợi |  |  |
| [own-note-author](own-note-author/README.md) | Ghi chú của chính mình không còn hiện "Thành viên cũ" |  |  |
| [parity-audit-1](parity-audit-1/README.md) | Đối chiếu prototype và app, đợt 1 (6 màn dùng nhiều nhất) | WP-19 |  |
| [parity-audit-2](parity-audit-2/README.md) | Đối chiếu prototype và app, đợt 2 (5 nhóm màn: đăng nhập, không gian, thông báo/đồng bộ, chia sẻ, gói) | WP-19 |  |
| [parity-audit-3](parity-audit-3/README.md) | Đối chiếu prototype và app, đợt 3 (soạn thảo cộng tác, lịch gắn ghi chú, Google Calendar, cài đặt mở rộng) | WP-19 |  |
| [parity-check-3](parity-check-3/README.md) | Kiểm các mục "cần kiểm lại" của parity-audit-2 | WP-19 |  |
| [parity-check-4](parity-check-4/README.md) | Kiểm các mục "cần kiểm lại" của parity-audit-3 | WP-19 |  |
| [perf-cold-start-budget](perf-cold-start-budget/README.md) | Q67: ngân sách khởi động nguội theo pha (dữ liệu thật) | WP-19 |  |
| [perf-flake-hardening](perf-flake-hardening/README.md) | Test đo thời gian bớt chập chờn (`app/test/perf/`) | WP-15 |  |
| [perf-lazy-lists-rest](perf-lazy-lists-rest/README.md) | WP-19 lát 6: danh sách dài còn lại dựng lười (Q58, phần 1) |  |  |
| [perf-lazy-lists-tasks](perf-lazy-lists-tasks/README.md) | WP-19 lát 6 phần 2: danh sách công việc dựng lười (Q58) |  |  |
| [perf-open-last-startup](perf-open-last-startup/README.md) | Q94: đo khởi động khi bật "Mở lại ghi chú đang sửa dở" | WP-19 |  |
| [perf-search-5000](perf-search-5000/README.md) | Đo tìm kiếm với 5.000 ghi chú và quyết định về `NoteSearchIndex` | WP-19 | `SCR-SEARCH` |
| [perf-startup](perf-startup/README.md) | Ngân sách hiệu năng và danh sách ghi chú dựng lười (Q50) |  |  |
| [plans-limits](plans-limits/README.md) | Gói và giới hạn: gói hiện tại, so sánh/nâng cấp, chạm giới hạn |  |  |
| [profile-own-email](profile-own-email/README.md) | Hồ sơ: luôn thấy email của chính mình |  |  |
| [profile-real-save](profile-real-save/README.md) | Hồ sơ: nối dữ liệu thật, Lưu ghi thật, kiểm tên | WP-19 | `SCR-AUTH-PROFILE` |
| [prototype-token-burndown](prototype-token-burndown/README.md) | Giảm ngoại lệ màu hardcode ở prototype (components.css) | WP-19 |  |
| [prototype-token-guard](prototype-token-guard/README.md) | Q101: test cấm hardcode màu trong prototype | WP-19 |  |
| [provider-reason-contrast](provider-reason-contrast/README.md) | Dòng lý do trên nút Google/Apple bị khóa dễ đọc |  |  |
| [quick-event-details](quick-event-details/README.md) | Tạo nhanh sự kiện: các nút làm thật, và Nhân bản (Q259) |  |  |
| [quick-parse-dates](quick-parse-dates/README.md) | Q66: câu nhập nhanh hiểu ngày cụ thể, "tuần sau" và khoảng giờ | WP-18 |  |
| [quick-parse-multilang](quick-parse-multilang/README.md) | Q62: câu nhập nhanh hiểu tiếng Việt, tiếng Anh, tiếng Nhật | WP-18 |  |
| [r4-comments](r4-comments/README.md) | Bình luận thật ở không gian chung |  |  |
| [r4-comments-live](r4-comments-live/README.md) | Bình luận tự hiện và đọc được lúc mất mạng |  |  |
| [real-account-status](real-account-status/README.md) | Đăng xuất, giờ đồng bộ và thẻ hồ sơ dùng dữ liệu thật |  |  |
| [real-data-in-debug-flavors](real-data-in-debug-flavors/README.md) | Dev/staging dùng dữ liệu thật kể cả ở debug; Trung tâm đồng bộ nêu lý do lỗi thật |  |  |
| [real-share-sheet](real-share-sheet/README.md) | Q261: cổng chia sẻ thật ở bản phát hành |  |  |
| [reauth-in-place](reauth-in-place/README.md) | Xác minh lại tại chỗ khi chuyển quyền chủ hoặc xóa không gian |  |  |
| [recently-opened-real](recently-opened-real/README.md) | "Mở gần đây" theo ghi chú đã mở (Q253) |  |  |
| [regen-generated](regen-generated/README.md) | Một lệnh sinh lại các tệp sinh ra (`tool/regen_generated.sh`) | WP-19 |  |
| [region-settings](region-settings/README.md) | Ngày đầu tuần theo cài đặt vùng |  |  |
| [release-app-lock](release-app-lock/README.md) | Khóa ứng dụng thật ở bản release (LOGIC-FIRST L1) |  |  |
| [release-boot-smoke](release-boot-smoke/README.md) | Smoke test bản release: dùng được từ đầu đến cuối, không cần mạng |  |  |
| [release-local-mode-polish](release-local-mode-polish/README.md) | Phiên cục bộ ở bản release: hết dữ liệu demo, giữ trạng thái qua lần mở sau |  |  |
| [release-notes-draft-refresh](release-notes-draft-refresh/README.md) | Bản nháp "Có gì mới" luôn khớp docs/features | WP-19 |  |
| [release-readiness-check](release-readiness-check/README.md) | Q102: `tool/release_readiness.py` liệt kê blocker của PR release | WP-19 |  |
| [release-safe-providers](release-safe-providers/README.md) | Bản release mở được và dùng được ngoại tuyến: ba provider không còn ném |  |  |
| [remember-workspace](remember-workspace/README.md) | Q267: mở lại app vào đúng không gian đang dùng |  |  |
| [reminder-other-workspace](reminder-other-workspace/README.md) | Chạm thông báo nhắc của không gian khác (Q189 phần d) |  |  |
| [removed-attachment-file](removed-attachment-file/README.md) | Gỡ tệp đính kèm thì xóa luôn tệp trong kho |  |  |
| [rescue-damaged-data](rescue-damaged-data/README.md) | Lưu phần còn đọc được khi tệp dữ liệu hỏng (Q329) |  |  |
| [rules-unicode-size](rules-unicode-size/README.md) | Rules và độ dài chuỗi Unicode (Q167) |  |  |
| [sample-names-in-copy](sample-names-in-copy/README.md) | Bỏ tên mẫu khỏi câu người dùng thấy |  |  |
| [save-note-as-template](save-note-as-template/README.md) | Q270: lưu ghi chú đang mở thành mẫu |  |  |
| [search-empty-state](search-empty-state/README.md) | Màn tìm kiếm khi chưa gõ: Gần đây, Thử ngay, quyền riêng tư | WP-19 | `SCR-SRCH-HOME` |
| [search-events-tab](search-events-tab/README.md) | Tab "Sự kiện" của tìm kiếm tìm thật trong lịch | WP-19 | `SCR-SRCH-HOME` |
| [search-filter-chips](search-filter-chips/README.md) | Tìm kiếm: chip lọc "Tất cả" và "Chỉ lịch" | WP-19 | `SCR-SRCH-HOME` |
| [search-full-text](search-full-text/README.md) | Tìm kiếm trong toàn bộ nội dung ghi chú (Q252) |  |  |
| [session-expired-route](session-expired-route/README.md) | Mất phiên ngoài ý muốn → màn "Phiên hết hạn" |  |  |
| [settings-devices-report](settings-devices-report/README.md) | Thiết bị đã đăng nhập, Bảo mật, Báo cáo lạm dụng |  |  |
| [settings-more-2](settings-more-2/README.md) | Nhật ký cài đặt, Cài đặt nhanh, Tùy chỉnh lần đầu, Studio giao diện |  |  |
| [settings-offline-layout](settings-offline-layout/README.md) | Cài đặt: tải sẵn ngoại tuyến, bố cục và xoay màn hình, phạm vi cài đặt (WP-15 lát 2) |  |  |
| [settings-prefs](settings-prefs/README.md) | Cài đặt Ghi chú, Cử chỉ, Phím tắt iPad, Xuất dữ liệu |  |  |
| [settings-privacy](settings-privacy/README.md) | Quyền riêng tư: trung tâm, báo lỗi không lộ nội dung, tính năng tạm tắt (WP-15 lát 1) |  |  |
| [settings-profile-card](settings-profile-card/README.md) | Thẻ hồ sơ ở đầu Cài đặt | WP-19 | `SCR-SET-HOME` |
| [settings-quick-chips](settings-quick-chips/README.md) | Cài đặt: chip nhanh đúng thứ tự prototype và làm đúng việc | WP-19 | `SCR-SET-HOME` |
| [settings-reach](settings-reach/README.md) | Vùng với tới của ngón cái |  |  |
| [share-links](share-links/README.md) | Chia sẻ liên kết: mời qua liên kết, chia sẻ sự kiện, mở liên kết, thẻ xem trước |  |  |
| [shared-note-author](shared-note-author/README.md) | Ghi chú của người khác ở không gian chung không hiện "Thành viên cũ" |  |  |
| [sheet-grabber-token](sheet-grabber-token/README.md) | Widget `SheetGrabber` bằng token và bộ dò `Container(width/height)` cứng | WP-19 |  |
| [small-label-polish](small-label-polish/README.md) | Ba lỗi chữ nhỏ: tên không gian ở màn hẹp, nút liên kết mời, ngày sự kiện |  |  |
| [start-fresh-after-damage](start-fresh-after-damage/README.md) | Bắt đầu với dữ liệu trống sau khi tệp dữ liệu hỏng (Q336) |  |  |
| [state-block-center](state-block-center/README.md) | Khối trạng thái nằm giữa màn (Q246) |  |  |
| [storage-usage](storage-usage/README.md) | Dung lượng trên máy |  |  |
| [subpage-toast](subpage-toast/README.md) | Thông báo ở các màn con hiện ra |  |  |
| [sync-calendar-tasks](sync-calendar-tasks/README.md) | Đẩy sự kiện, việc, thẻ, mẫu, liên kết sự kiện–ghi chú |  |  |
| [sync-conflicts](sync-conflicts/README.md) | Gộp xung đột giữa hai máy và kéo lại tài liệu bị bỏ qua |  |  |
| [sync-error-log-release](sync-error-log-release/README.md) | Lỗi đồng bộ ở bản release không lộ uid (Q166) |  |  |
| [sync-gateway-contract](sync-gateway-contract/README.md) | Cổng đồng bộ Firestore: hợp đồng chung, thư mục, không gian cá nhân |  |  |
| [sync-merge-no-loss](sync-merge-no-loss/README.md) | Q60: gộp ba bên không mất chữ (kiểm an toàn cho tự gộp) |  |  |
| [sync-notes](sync-notes/README.md) | Đẩy ghi chú lên Firestore (cổng + Rules CAS) |  |  |
| [sync-pause-expiry-label](sync-pause-expiry-label/README.md) | Hết giờ tạm dừng đồng bộ thì màn đang mở tự đổi (Q251) |  |  |
| [sync-pull](sync-pull/README.md) | Kéo dữ liệu về theo con trỏ (pull) |  |  |
| [sync-pull-all-entities](sync-pull-all-entities/README.md) | Kéo về cho thẻ, mẫu, sự kiện, việc và liên kết sự kiện–ghi chú |  |  |
| [sync-reject-reasons](sync-reject-reasons/README.md) | Lý do từ chối đồng bộ bằng câu dễ hiểu |  |  |
| [sync-states](sync-states/README.md) | Trạng thái kết nối: ngoại tuyến, cần mạng, khung chờ mở app |  |  |
| [sync-status](sync-status/README.md) | Trạng thái đồng bộ (lối vào từ Cài đặt) |  |  |
| [sync-status-real](sync-status-real/README.md) | Đồng bộ lên tài khoản: nối vào app (mặc định tắt) |  |  |
| [sync-three-way](sync-three-way/README.md) | Gộp ba bên khi đồng bộ (Q55, WP-07 lát 4) |  |  |
| [table-sync](table-sync/README.md) | Đồng bộ ghi chú có bảng (Q273) |  |  |
| [task-any-time](task-any-time/README.md) | Q300: đặt giờ bất kỳ cho việc |  |  |
| [task-edit](task-edit/README.md) | Q295: sửa, dời ngày và xóa việc |  |  |
| [task-orphan](task-orphan/README.md) | Q296: việc sinh từ khối khi khối hay ghi chú không còn |  |  |
| [team-copy-personal](team-copy-personal/README.md) | Câu "cả team" chỉ ở không gian chung đang đồng bộ (Q249) |  |  |
| [template-creator-id](template-creator-id/README.md) | Q281: người tạo mẫu là mã người dùng |  |  |
| [test-only-code-triage](test-only-code-triage/README.md) | Q71: rà 44 mục "chỉ test dùng" của dead_code_allow | WP-19 |  |
| [time-format](time-format/README.md) | Định dạng giờ 12/24 |  |  |
| [time-labels-past-midnight](time-labels-past-midnight/README.md) | Nhãn giờ tự đổi khi qua nửa đêm (Q248) |  |  |
| [time-sheet-ambiguous-hour](time-sheet-ambiguous-hour/README.md) | Bảng chọn giờ báo giờ mơ hồ khi đồng hồ lùi | WP-08 | `SCR-CAL-TIME` |
| [transfer-show-target](transfer-show-target/README.md) | Màn xác nhận chuyển quyền cho thấy người nhận |  |  |
| [trash-auto-purge](trash-auto-purge/README.md) | Q264: tự xóa hẳn ghi chú cá nhân quá 30 ngày trong thùng rác |  |  |
| [trash-name-and-invite-cta](trash-name-and-invite-cta/README.md) | Q266: tên người xóa ở Thùng rác và nút mời sau khi tạo không gian |  |  |
| [trial-build-truth](trial-build-truth/README.md) | Bản dùng thử: rà mọi lời "đã xong" (Q360) |  |  |
| [trial-delete-wording](trial-delete-wording/README.md) | Bản dùng thử: lời xóa tài khoản nói đúng (Q355) |  |  |
| [version-consistency-guard](version-consistency-guard/README.md) | Q99: một số phiên bản cho mọi nơi | WP-19 |  |
| [versions-timeline](versions-timeline/README.md) | Lịch sử phiên bản dạng dòng thời gian | WP-19 | `SCR-VER-LIST` |
| [vi-200-overflow](vi-200-overflow/README.md) | Q63: duyệt mọi route cả ở tiếng Việt 200% và sửa chỗ tràn | WP-19/WP-18 |  |
| [web-delete-honest](web-delete-honest/README.md) | Trang xóa tài khoản trên web nói đúng (Q366) |  |  |
| [week-drag-hint](week-drag-hint/README.md) | Lịch tuần: gợi ý lần đầu "kéo để tạo, giữ rồi kéo để dời" |  | `SCR-CAL-WEEK` |
| [whats-new](whats-new/README.md) | Có gì mới (ghi chú phát hành) |  |  |
| [wire-hold-to-delete](wire-hold-to-delete/README.md) | Q84: nút giữ để xóa không gian | WP-13 | `SCR-WS-DELETE` |
| [wire-keyboard-shortcuts](wire-keyboard-shortcuts/README.md) | Q87: phím tắt bàn phím ngoài / iPad hoạt động thật | WP-15 | `SCR-SET-SHORTCUTS` |
| [wire-load-phase](wire-load-phase/README.md) | Q82: màn mở app đọc pha tải thật | WP-12 | `SCR-SYNC-LOADING` |
| [wire-member-remove-check](wire-member-remove-check/README.md) | Q78: nút "Xóa thành viên" kiểm quyền bằng `checkRemoveMember` | WP-13 | `SCR-WS-MEMBER-DETAIL` |
| [wire-note-actions-by-role](wire-note-actions-by-role/README.md) | Q86: bảng thao tác ghi chú lọc hành động theo vai trò | WP-01 | `SCR-NOTE-ACTIONS`, `SCR-NOTE-TRASH` |
| [wire-notes-prefs](wire-notes-prefs/README.md) | Q85: màn tạo ghi chú mới đọc cài đặt Ghi chú | WP-15 | `SCR-SET-NOTES`, `SCR-NOTE-NEW` |
| [wire-offline-no-data](wire-offline-no-data/README.md) | Q80: trang "chưa có dữ liệu, cần mạng" khi mở app lần đầu ngoại tuyến | WP-12 | `SCR-SYNC-OFFLINE` |
| [wire-setup-offer](wire-setup-offer/README.md) | Q81: gợi ý thiết lập lần đầu một lần sau đăng nhập | WP-15 | `SCR-SET-SETUP` |
| [wire-swipe-setting](wire-swipe-setting/README.md) | Q77: vuốt dòng ghi chú theo cài đặt cử chỉ | WP-15 | `SCR-NOTE-LIST`, `SCR-SET-GESTURES` |
| [wire-tasks-by-assignee](wire-tasks-by-assignee/README.md) | Q79: lọc việc từ cuộc họp theo người được giao | WP-10 | `SCR-MEET-TODO` |
| [wire-unread-badges](wire-unread-badges/README.md) | Q76: huy hiệu số chưa đọc trên chuông và nút chuyển không gian | WP-11/WP-13 | `SCR-NOTIF-LIST`, `SCR-WS-SWITCHER` |
| [working-hours](working-hours/README.md) | Q276: giờ làm việc |  |  |
| [workspace-danger](workspace-danger/README.md) | Không gian làm việc: chuyển quyền, xóa, rời (WP-13 lát 2) |  |  |
| [workspace-info-real](workspace-info-real/README.md) | Đổi tên, màu không gian chung và đồng bộ tên hiển thị |  |  |
| [workspace-settings](workspace-settings/README.md) | Không gian làm việc: cài đặt, vai trò, chi tiết thành viên, chuyển nhanh |  |  |
| [ws-settings-back](ws-settings-back/README.md) | "Quay lại" ở Cài đặt không gian làm việc về đúng chỗ (Q397) |  |  |
| [ws-settings-header-card](ws-settings-header-card/README.md) | Cài đặt không gian: thẻ đầu trang gộp avatar, tên, số thành viên, vai trò, ô tên và bảng màu | WP-19 | `SCR-WS-SETTINGS` |
| [ws-settings-rows-wired](ws-settings-rows-wired/README.md) | Cài đặt không gian: nối hai hàng "Liên kết mời" và "Xuất dữ liệu" | WP-19 | `SCR-WS-SETTINGS` |

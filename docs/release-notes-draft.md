# Có gì mới: BẢN NHÁP

> Sinh tự động bằng `python3 tool/release_notes_draft.py` từ `docs/features/*/README.md`. Đây là BẢN NHÁP: chủ dự án duyệt, viết lại cho người dùng đọc
> (mỗi mục một câu ngắn) rồi mới đưa vào ARB và `app/lib/features/settings/release_notes.dart` bằng một PR riêng. Mỗi dòng ghi thư mục nguồn để đối chiếu.

## Menu hành động, ghi nhanh, ghim/gần đây

- Thao tác ghi chú: ghim, thư mục, thẻ, nhân đôi, xóa · Ghim và Gần đây · Ghi chú nhanh. _(nguồn: docs/features/note-actions)_
- Bảng thao tác ghi chú lọc hành động theo vai trò. _(nguồn: docs/features/wire-note-actions-by-role)_

## Tệp đính kèm và ảnh

- Tệp đính kèm và ảnh trong ghi chú. _(nguồn: docs/features/note-attach-image)_

## Đọc và điều hướng ghi chú dài

- Ghi chú dài (5000+ khối). _(nguồn: docs/features/note-long-doc)_
- Người xem và người bình luận đọc ghi chú với trạng thái chỉ đọc rõ ràng; mọi người đọc ghi chú dài dễ hơn nhờ số từ, thời gian đọc và mục lục nhảy tới từng mục. _(nguồn: docs/features/note-readonly-outline)_

## Định dạng và liên kết

- Người dùng định dạng khối chữ (tiêu đề, tiêu đề phụ, nội dung, monospace, tô sáng) và chèn bảng để nhập số liệu ngay trong ghi chú; mọi thứ lưu, đồng bộ, gộp xung đột và xuất Ma… _(nguồn: docs/features/note-textstyle-table)_

## Tổ chức và tiện ích

- Xuất ghi chú và khóa từng ghi chú. _(nguồn: docs/features/note-export-lock)_

## Phiên bản

- Từ danh sách phiên bản xem được sự khác nhau giữa hai bản bất kỳ, đặt tên cho bản quan trọng ("Bản gửi khách") và kéo thanh dòng thời gian để thấy ghi chú ở từng thời điểm. _(nguồn: docs/features/note-versions-more)_
- Lịch sử, xem và khôi phục phiên bản ghi chú. _(nguồn: docs/features/note-versions-ui)_

## Cộng tác

- Góp ý đúng chỗ trong ghi chú: bình luận gắn vào một đoạn, trả lời, đánh dấu đã xử lý, và không mất khi đoạn bị xóa. _(nguồn: docs/features/comments-ui)_
- Ai đang xem ghi chú (hiện diện). _(nguồn: docs/features/edit-presence)_
- Gộp ba bên khi đồng bộ. _(nguồn: docs/features/sync-three-way)_

## Sự kiện

- Người dùng đặt giờ sự kiện theo bước 15 phút, chọn màu có tên và hình riêng, xóa sự kiện (kể cả lặp theo phạm vi) và hoàn tác được, và xem các thay đổi lịch đang chờ đồng bộ khi… _(nguồn: docs/features/calendar-time-color-delete)_
- Người dùng đổi múi giờ của sự kiện mà không lệch giờ họp, và không vô tình đặt giờ rơi vào khoảng đồng hồ nhảy khi sang giờ mùa hè. _(nguồn: docs/features/calendar-tz-dst-wiring)_
- Bảng chọn giờ báo giờ mơ hồ khi đồng hồ lùi. _(nguồn: docs/features/time-sheet-ambiguous-hour)_

## Ghi chú sự kiện / tờ họp

- Hoàn thành công việc ở Lịch và Ghi chú. _(nguồn: docs/features/day-done-sync)_
- Họp lặp thì mỗi lần một ghi chú riêng: xem được mọi lần của chuỗi, so với lần trước và mang việc chưa xong sang, và ghi chú không mất khi sự kiện bị xóa. _(nguồn: docs/features/event-note-series)_
- Ghi chú gắn với sự kiện. _(nguồn: docs/features/event-note-sheet)_

## Họp và ghi chú trên lịch

- Người dùng thấy ngay cuộc họp nào đã có ghi chú, cuộc họp nào đã diễn ra mà chưa ghi, lọc theo đó, và ghi nhanh cho cuộc họp đã qua. _(nguồn: docs/features/calendar-meeting-marks)_
- Tìm trong ghi chú họp + Việc từ cuộc họp. _(nguồn: docs/features/meeting-find-todo)_
- Có nút đúng người (không có mình, không có người không việc) kèm số; chọn người chỉ còn việc người đó và tiến độ tính lại, bấm lại trả đủ; "Tất cả" bỏ chọn người; chỉ một lựa ch… _(nguồn: docs/features/wire-tasks-by-assignee)_

## Thông báo

- Thông báo: giờ yên lặng cho lời nhắc, hộp Thông báo. _(nguồn: docs/features/notif-more)_
- Xin quyền thông báo đúng cách ở mọi lối vào (màn sự kiện lẫn Cài đặt › Thông báo): giải thích trước, chỉ hỏi hệ điều hành khi còn hỏi được, chỉ đường bật lại khi bị chặn; thử đư… _(nguồn: docs/features/notif-permission-flow)_
- Huy hiệu số chưa đọc trên chuông và nút chuyển không gian. _(nguồn: docs/features/wire-unread-badges)_

## Mở app và ngoại tuyến

- Người dùng luôn biết app đang ở trạng thái mạng nào và việc mình làm có cần mạng không. _(nguồn: docs/features/sync-states)_
- Màn mở app đọc pha tải thật. _(nguồn: docs/features/wire-load-phase)_
- Trang "chưa có dữ liệu, cần mạng" khi mở app lần đầu ngoại tuyến. _(nguồn: docs/features/wire-offline-no-data)_

## Không gian làm việc

- Nút giữ để xóa không gian. _(nguồn: docs/features/wire-hold-to-delete)_
- Chủ sở hữu chuyển quyền hoặc xóa không gian một cách an toàn (không thể lỡ tay, hoàn tác được); thành viên rời không gian; không bao giờ để không gian không có hoặc có hai chủ s… _(nguồn: docs/features/workspace-danger)_
- Không gian làm việc: cài đặt, vai trò, chi tiết thành viên, chuyển nhanh. _(nguồn: docs/features/workspace-settings)_

## Chia sẻ và liên kết

- Chia sẻ liên kết: mời qua liên kết, chia sẻ sự kiện, mở liên kết, thẻ xem trước. _(nguồn: docs/features/share-links)_

## Cài đặt còn lại

- Ghi các sự kiện đo lường ở đúng thao tác. _(nguồn: docs/features/analytics-events)_
- Bảng chân trị: chưa chọn / không đồng ý / phiên bản chính sách cũ / cờ từ xa tắt / hệ điều hành hạn chế đều không ghi gì, đủ điều kiện thì ghi đúng tên, thuộc tính, giờ; điều ki… _(nguồn: docs/features/analytics-gate)_
- Phím tắt màn Lịch (và phần soạn thảo). _(nguồn: docs/features/calendar-editor-shortcuts)_
- Mở lại ghi chú đang sửa dở khi mở app. _(nguồn: docs/features/editor-open-last)_
- Backlog ghi "gõ - không đổi thành checklist". _(nguồn: docs/features/editor-reads-notes-prefs)_
- Ước tính giả có công thức rõ: đổi lựa chọn thì số đổi (1,9 → 1,4 MB), đổi định dạng "Cả hai" thì gấp đôi, không chọn gì thì "Chưa chọn gì" và bấm nút không chạy xuất, đúng chữ v… _(nguồn: docs/features/export-estimated-size)_
- Thiết bị đã đăng nhập, Bảo mật, Báo cáo lạm dụng. _(nguồn: docs/features/settings-devices-report)_
- Nhật ký cài đặt, Cài đặt nhanh, Tùy chỉnh lần đầu, Studio giao diện. _(nguồn: docs/features/settings-more-2)_
- Người dùng chọn nơi app giữ sẵn dữ liệu cho lúc mất mạng, thấy app đổi bố cục theo bề rộng cửa sổ (kể cả khi xoay ngang) mà không mất việc đang làm, chọn thanh điều hướng 3 hay… _(nguồn: docs/features/settings-offline-layout)_
- Quyền riêng tư: trung tâm, báo lỗi không lộ nội dung, tính năng tạm tắt. _(nguồn: docs/features/settings-privacy)_
- Vùng với tới của ngón cái. _(nguồn: docs/features/settings-reach)_
- Màn tạo ghi chú mới đọc cài đặt Ghi chú. _(nguồn: docs/features/wire-notes-prefs)_
- Gợi ý thiết lập lần đầu một lần sau đăng nhập. _(nguồn: docs/features/wire-setup-offer)_
- Mặc định vuốt trái xóa + Hoàn tác khôi phục đúng ghi chú, vuốt phải ghim; đổi cài đặt (trái = ghim, phải = xóa) thì hành động đổi theo; "Giữ nguyên" không làm gì; Chuyển thư mục… _(nguồn: docs/features/wire-swipe-setting)_

## Gói và giới hạn

- Người dùng biết team đang ở gói nào, đã dùng bao nhiêu so với giới hạn, và chuyện gì xảy ra khi chạm giới hạn: **dữ liệu không bao giờ mất hay bị khóa**, chỉ việc thêm mới bị chặn. _(nguồn: docs/features/plans-limits)_

## Lịch Google

- Người dùng kết nối Lịch Google để xem sự kiện Google ngay cạnh lịch của không gian làm việc. _(nguồn: docs/features/gcal-readonly)_

## i18n vi/en/ja bằng intl và ARB

- Đa ngôn ngữ cho nhóm Lịch. _(nguồn: docs/features/i18n-calendar)_
- Nhật ký cài đặt theo ngôn ngữ (chữ ở tầng data/). _(nguồn: docs/features/i18n-data-layer-1)_
- Đa ngôn ngữ cho nhóm Ghi chú. _(nguồn: docs/features/i18n-notes-calendar)_
- Đa ngôn ngữ phần còn lại,: quản trị không gian, thành viên, sheet giao việc. _(nguồn: docs/features/i18n-rest)_
- Đa ngôn ngữ phần còn lại,: Xác thực. _(nguồn: docs/features/i18n-rest-auth)_
- Đa ngôn ngữ phần còn lại,: Bình luận, Tệp đính kèm, Ảnh. _(nguồn: docs/features/i18n-rest-collab)_
- Đa ngôn ngữ phần còn lại,: nhãn vai trò, ma trận quyền, thanh điều hướng dưới. _(nguồn: docs/features/i18n-rest-core)_
- Đa ngôn ngữ phần còn lại,: thông báo lỗi của tầng dữ liệu. _(nguồn: docs/features/i18n-rest-data-1)_
- Đa ngôn ngữ phần còn lại,: Trình soạn thảo, phần 1. _(nguồn: docs/features/i18n-rest-editor-1)_
- Đa ngôn ngữ phần còn lại,: Trình soạn thảo, phần 2. _(nguồn: docs/features/i18n-rest-editor-2)_
- Hàng đợi,, đợt cuối. _(nguồn: docs/features/i18n-rest-final)_
- Đa ngôn ngữ phần còn lại,: hủy diệt không gian, kết nối, luồng thông báo, các lần họp. _(nguồn: docs/features/i18n-rest-flows)_
- Đa ngôn ngữ phần còn lại,: Lịch Google và Không gian làm việc. _(nguồn: docs/features/i18n-rest-gcal-workspace)_
- Đa ngôn ngữ phần còn lại,: Tìm kiếm, Thùng rác, Thẻ, Thư mục. _(nguồn: docs/features/i18n-rest-library)_
- Đa ngôn ngữ phần còn lại,: Quyền riêng tư, khóa ứng dụng, tính năng tạm tắt, đăng xuất. _(nguồn: docs/features/i18n-rest-privacy)_
- Đa ngôn ngữ phần còn lại,: Đồng bộ. _(nguồn: docs/features/i18n-rest-sync)_
- Đa ngôn ngữ cho Cài đặt. _(nguồn: docs/features/i18n-settings)_
- Đa ngôn ngữ cho Cài đặt, đợt cuối. _(nguồn: docs/features/i18n-settings-final)_
- Đa ngôn ngữ cho Cài đặt, a: danh mục và ba màn. _(nguồn: docs/features/i18n-settings-rest)_
- Đa ngôn ngữ cho Gói, Thông báo và Chia sẻ. _(nguồn: docs/features/i18n-settings-share)_
- Tầng dữ liệu còn tiếng Việt cứng ở những chuỗi được LƯU: hậu tố "(bản sao)", mô tả mẫu "Mẫu của team.", tên thư mục thông minh dự phòng, tên tệp dự phòng "tệp", và tên tác giả đ… _(nguồn: docs/features/i18n-stored-strings)_
- Câu nhập nhanh hiểu ngày cụ thể, "tuần sau" và khoảng giờ. _(nguồn: docs/features/quick-parse-dates)_
- Câu nhập nhanh hiểu tiếng Việt, tiếng Anh, tiếng Nhật. _(nguồn: docs/features/quick-parse-multilang)_

## Trợ năng và hiệu năng

- (đang chọn "Tuần"). _(nguồn: docs/features/calendar-default-view)_
- Danh sách bình luận chỉ có ba chip "Đang mở / Đã xử lý / Tất cả" không số, và thẻ luồng chỉ có tên, nội dung, "N trả lời". _(nguồn: docs/features/comments-filters-counts)_
- Bình luận neo theo đoạn nhưng trong trình soạn thảo không thấy đoạn nào đang có bình luận, và lối vào bình luận chỉ nằm trong nhóm nút tắt. _(nguồn: docs/features/editor-comment-underline)_
- Khối ~12 nút tắt ở đầu màn soạn ghi chú chiếm khoảng 40% chiều cao màn trước khi tới nội dung. _(nguồn: docs/features/editor-header-compact)_
- Người dùng chọn một đoạn chữ rồi in đậm, nghiêng hoặc gạch chân; định dạng được lưu, đồng bộ, xuất Markdown và không làm hỏng ghi chú cũ. _(nguồn: docs/features/editor-inline-format)_
- Bắt lỗi toàn cục, nhật ký lỗi cục bộ và khối "Có lỗi xảy ra". _(nguồn: docs/features/global-error-handling)_
- Ô ngày ở lịch tháng theo đúng quy tắc của prototype. _(nguồn: docs/features/month-cell-more-allday)_
- Ở bảng ngày phía dưới lịch tháng (khung 402), chữ "Mở ngày" nằm sát nút "+ Thêm" và tiêu đề nằm sát "Mở ngày", nhìn như một cụm dính liền. _(nguồn: docs/features/month-day-row-spacing)_
- Prototype đặt hai mũi tên nhỏ ngay đầu dòng gợi ý "Vuốt ngang để đổi tháng · chạm ngày để xem trước" (ngoài cặp mũi tên lớn cạnh "Hôm nay"). _(nguồn: docs/features/month-hint-arrows)_
- Prototype: giữ nút "+" mở chọn mẫu và có chú thích nổi "Giữ để chọn mẫu". _(nguồn: docs/features/notes-fab-hold-hint)_
- Prototype có hàng chip "Tất cả" và "Chưa đọc · N" ở đầu hộp thông báo; app không có. _(nguồn: docs/features/notif-filter-chips)_
- Dòng thông báo của app là biểu tượng phẳng, giờ ở cột phải và nền chưa đọc tô đặc. _(nguồn: docs/features/notif-row-style)_
- Hồ sơ: nối dữ liệu thật, Lưu ghi thật, kiểm tên. _(nguồn: docs/features/profile-real-save)_
- Khi chưa gõ, màn tìm kiếm hiện đúng bố cục prototype thay vì danh sách "Tất cả ghi chú" dài. _(nguồn: docs/features/search-empty-state)_
- Tab "Sự kiện" trước đây hiện nhưng chỉ ghi "sắp có". _(nguồn: docs/features/search-events-tab)_
- Tìm kiếm: chip lọc "Tất cả" và "Chỉ lịch". _(nguồn: docs/features/search-filter-chips)_
- Đầu màn Cài đặt có thẻ hồ sơ như prototype thay vì dải "Đồng bộ" đơn lẻ: người dùng thấy ngay mình là ai, đang ở không gian nào, gói gì, đồng bộ ra sao, và bấm từng hàng đi tới… _(nguồn: docs/features/settings-profile-card)_
- Prototype có hàng chip nhanh "Chữ lớn, Tối, Gói, Xuất dữ liệu". _(nguồn: docs/features/settings-quick-chips)_
- Lịch sử phiên bản của app là một thẻ liệt kê phẳng. _(nguồn: docs/features/versions-timeline)_
- chỉ duyệt route ở ja và en. _(nguồn: docs/features/vi-200-overflow)_
- App đặt một ô chuyển không gian rời rồi ô tên và bảng màu rời nhau, không có nhãn vai trò và số thành viên ở đầu. _(nguồn: docs/features/ws-settings-header-card)_
- Cài đặt không gian: nối hai hàng "Liên kết mời" và "Xuất dữ liệu". _(nguồn: docs/features/ws-settings-rows-wired)_

## Khác

- Chữ nhỏ dùng accent trên nền sáng không đạt 4,5:1. _(nguồn: docs/features/accent-text-contrast)_
- Xóa tài khoản ở máy khách (gói Spark, không Functions). _(nguồn: docs/features/account-delete-client)_
- Người dùng xem mình đang đăng nhập bằng tài khoản nào (tên, email, Google hay Apple) và biết tài khoản không có mật khẩu riêng. _(nguồn: docs/features/account-page)_
- Nội dung theo không gian, phần 2. _(nguồn: docs/features/app-content-by-workspace-2)_
- Backlog: (b). _(nguồn: docs/features/app-content-by-workspace-3)_
- Chủ sở hữu, quản trị viên tạo mã mời; người nhận dán mã, xem tên không gian và vai, rồi tham gia. _(nguồn: docs/features/app-invite-real)_
- Người dùng bật khóa app bằng xác thực của hệ điều hành (Face ID / vân tay / mật mã máy); app che nội dung khi vào màn hình đa nhiệm và hỏi xác thực lại sau khoảng thời gian chờ… _(nguồn: docs/features/app-lock)_
- Đồng bộ nhiều không gian chung (lát A2 của R3-DESIGN, không đổi giao diện). _(nguồn: docs/features/app-multi-workspace-sync)_
- Xóa tài khoản không để lại hồ sơ trong không gian chung; thay đổi bị máy chủ từ chối ở không gian chung không bị giấu. _(nguồn: docs/features/app-workspace-account-cleanup)_
- Người đã đăng nhập thật tạo được không gian chung, thấy các không gian mình thuộc và quản trị thành viên qua Cloud Functions. _(nguồn: docs/features/app-workspace-real-admin)_
- Ghi chú của sự kiện đã xóa → "Gắn vào sự kiện khác". _(nguồn: docs/features/attach-event-picker)_
- Ở không gian chung, mở app lúc không có mạng thì danh sách thành viên không đọc được, nên bình luận, lịch sử phiên bản và thùng rác đoán mọi người khác là "Thành viên cũ"; danh… _(nguồn: docs/features/author-names-offline)_
- Trước: chỉ đọc từ tháng -2 đến tháng +2, ngoài đó báo "chưa được tải về máy, cần mạng" dù dữ liệu nằm trong DB máy; sự kiện tạo cho sáu tháng sau không xem lại được; việc quá hạ… _(nguồn: docs/features/calendar-full-range)_
- Cài đặt lịch (thời lượng mặc định). _(nguồn: docs/features/calendar-settings)_
- **Lỗi:** nút Tìm, "⋯" và "Chi tiết" (băng ngoại tuyến) ở nhiều màn Lịch chỉ báo "sẽ có ở bước sau" dù màn đích đã có. _(nguồn: docs/features/calendar-soon-buttons)_
- Người dùng bật "Hiện số tuần" để lịch tháng có thêm cột số tuần ISO 8601 bên trái. _(nguồn: docs/features/calendar-week-numbers)_
- Máy chủ ghi kiểu gộp, còn payload bỏ hẳn khóa khi giá trị rỗng, nên máy khác vẫn giữ: lời nhắc đã bỏ của việc, giờ đã bỏ của việc, lặp đã tắt của sự kiện. _(nguồn: docs/features/cleared-fields-sync)_
- Ghi chú nhiều bình luận tốn ít lượt đọc hơn; người bị gỡ quyền thấy đúng lý do thay vì "Thử lại". _(nguồn: docs/features/comments-paging)_
- Thư viện lớn vẫn xuất ra tệp đủ nhỏ để nhập lại: trần 50 MB tính trên tệp, nay tệp được nén. _(nguồn: docs/features/compressed-backup)_
- Trước đây "Ghi chú hằng ngày" ở lịch ngày chỉ báo "sẽ có ở bước sau" và ô luôn "chưa có". _(nguồn: docs/features/daily-note)_
- Ghi chú ngày và chế độ họp khi ghi chú vào thùng rác. _(nguồn: docs/features/daily-note-trashed)_
- Người xem và người bình luận không còn thấy lệnh bấm không được. _(nguồn: docs/features/date-page-viewer-commands)_
- Không mở được dữ liệu trên máy. _(nguồn: docs/features/db-open-failure)_
- Hai người dùng đăng nhập lần lượt trên cùng một máy **không bao giờ thấy dữ liệu của nhau**. _(nguồn: docs/features/db-per-user)_
- Cài đặt › Lịch › Sự kiện mới có "Lời nhắc mặc định", chọn riêng cho sự kiện có giờ và cả ngày (cả ngày tính từ mốc 9:00). _(nguồn: docs/features/default-reminder)_
- Bước "chuyển quyền hoặc xóa không gian" trước đây là màn mẫu: không gian bịa, nút không làm gì. _(nguồn: docs/features/delete-account-real-steps)_
- **Lỗi:** chưa chọn múi giờ thì app luôn dùng giờ Việt Nam, máy ở Nhật thấy và tạo sự kiện lệch 2 giờ. _(nguồn: docs/features/device-time-zone)_
- Thao tác tạo chỉ gửi nội dung nên máy khác thấy bản nhân bản mất màu, biểu tượng và thẻ; "giữ thành ghi chú mới" mất màu. _(nguồn: docs/features/duplicate-note-attributes)_
- Không tự tạo lại mục nào: người dùng phải bấm nút. _(nguồn: docs/features/edit-after-remote-delete)_
- Trước đây, máy khác đưa ghi chú vào thùng rác trong lúc bạn đang soạn thì trình soạn vẫn lưu tiếp vào bản ở thùng rác, không báo gì; hết hạn là mất chữ. _(nguồn: docs/features/editor-note-trashed)_
- Máy chủ dọn thùng rác quá 30 ngày ở không gian chung. _(nguồn: docs/features/empty-trash-function)_
- Chế độ họp và Chữ thành sự kiện. _(nguồn: docs/features/event-meeting-mode)_
- Từ Tìm kiếm thấy sự kiện của mọi năm, nên mỗi dòng kết quả phải cho biết đúng ngày. _(nguồn: docs/features/event-search-dates)_
- Xuất ghi chú ra tệp thật ở bản release. _(nguồn: docs/features/export-file-sink)_
- Trước khi tạo tệp xuất, người dùng biết phần nào của tệp sẽ không nhập lại được vào Best Note. _(nguồn: docs/features/export-import-limits)_
- Ở màn "Xuất dữ liệu", khi tệp đã tạo xong, bấm **Chia sẻ** hai lần liền (máy chậm, hộp chia sẻ của hệ điều hành chưa kịp hiện) gọi chia sẻ hai lần: hai hộp chia sẻ nối nhau (hoặ… _(nguồn: docs/features/export-share-once)_
- Trước đây màn Tìm trong ghi chú bỏ qua ô bảng nên báo "Không có" dù chữ nằm trong bảng. _(nguồn: docs/features/find-replace-tables)_
- Máy mới cài hoặc máy thứ hai: trong lúc kéo toàn bộ dữ liệu về, Trung tâm đồng bộ và màn hàng đợi ghi "Đang tải dữ liệu lần đầu" thay vì "đang gửi" hay "đã đồng bộ hết". _(nguồn: docs/features/first-download-status)_
- Màn Thư mục có tay cầm ở cuối mỗi dòng: giữ và kéo để đổi thứ tự; kéo sát mép thì danh sách tự cuộn. _(nguồn: docs/features/folder-drag-order)_
- "Không thư mục" và "Tất cả ghi chú" là số thật, không phải số mẫu 4 của prototype. _(nguồn: docs/features/folders-real-count)_
- Số ghi chú của từng thư mục đổi theo khi ghi chú được thêm, chuyển, xóa; thư mục và thẻ kéo từ máy chủ về tự hiện. _(nguồn: docs/features/folders-tags-refresh)_
- **Lỗi:** tắt "Rung phản hồi" không có tác dụng; "Âm thanh thao tác" được lưu nhưng không nơi nào phát tiếng. _(nguồn: docs/features/haptics-setting-effect)_
- Trợ giúp, câu hỏi thường gặp, điều khoản, dòng phụ Cài đặt: đối chiếu với app. _(nguồn: docs/features/help-copy-truth)_
- Người dùng tự tìm câu trả lời cho các thắc mắc phổ biến và lấy được địa chỉ email hỗ trợ khi cần liên hệ. _(nguồn: docs/features/help-faq)_
- Bản phát hành không đưa người dùng tới màn dùng dữ liệu bịa, và lời mời không hiện tên, email mẫu. _(nguồn: docs/features/hide-demo-screens)_
- Ẩn lối vào dẫn tới "chưa khả dụng ở bản này". _(nguồn: docs/features/hide-unavailable-entries)_
- Công tắc "Tăng độ tương phản" ở Cài đặt → Cỡ chữ và trợ năng. _(nguồn: docs/features/high-contrast)_
- Mẫu ghi chú có sẵn theo ngôn ngữ. _(nguồn: docs/features/i18n-data-layer-2)_
- Lý do xác thực có kiểu, bỏ chuỗi Việt chết ở khóa, đính kèm, ma trận quyền. _(nguồn: docs/features/i18n-data-layer-8)_
- Lát cuối của. _(nguồn: docs/features/i18n-data-layer-9)_
- Nhập sự kiện, việc và mẫu. _(nguồn: docs/features/import-calendar)_
- Nhập giữ thư mục. _(nguồn: docs/features/import-folders)_
- Nhập lại bản sao lưu không mất dữ liệu. _(nguồn: docs/features/import-keeps-everything)_
- Cài đặt → Dữ liệu → "Nhập ghi chú" (người chỉnh sửa trở lên): chọn tệp → xem trước → nhập → có thể Hoàn tác. _(nguồn: docs/features/import-notes)_
- Cài đặt → Dữ liệu → "Nhập ghi chú" nhận thêm tệp.zip do app xuất. _(nguồn: docs/features/import-zip)_
- Người mới không bị hứa đồng sửa thời gian thực, thứ app chưa có. _(nguồn: docs/features/intro-honest-copy)_
- App không báo "đã nhắn" khi chưa gửi gì. _(nguồn: docs/features/invite-ask-honest)_
- Liên kết mời dạng scheme riêng của app. _(nguồn: docs/features/invite-deep-link)_
- Người bị hạ xuống vai xem (hoặc bình luận) giữ được chữ đã gõ mà không phải chép tay. _(nguồn: docs/features/keep-rejected-personal)_
- Đang gõ dở ở màn sửa của một không gian chung thì bị gỡ: app báo "Bạn không còn ở …", chuyển về không gian cá nhân, màn sửa báo ghi chú đã xóa hẳn và đưa nút **"Giữ thành ghi ch… _(nguồn: docs/features/keep-text-after-removal)_
- Bản dữ liệu hỏng được giữ lại. _(nguồn: docs/features/kept-damaged-files)_
- Quét bốn chỗ ghi ở (chiều cao cố định) và sửa những chỗ thật sự cắt chữ hoặc tràn ở cỡ chữ 200%. _(nguồn: docs/features/large-text-auth)_
- Ở cỡ chữ 200%, màn Hồ sơ không cắt "Tiếng Việt" thành "Tiếng" và chữ trong ô nhập không sát mép. _(nguồn: docs/features/large-text-profile)_
- "Trước khi xóa" nói đủ, điều khoản không còn nút giả. _(nguồn: docs/features/legal-delete-truth)_
- Màn điều khoản: bỏ mã nội bộ, ghi chú bản nháp đúng. _(nguồn: docs/features/legal-draft-wording)_
- Ở không gian chung, khi người khác **hạ vai** của mình (xuống chỉ xem), **nâng vai** hoặc **chuyển quyền chủ** cho mình lúc app đang mở, vai ở máy không đổi cho tới khi chuyển k… _(nguồn: docs/features/live-role)_
- **Không.** Không có mã nào xóa tệp DB khi đăng xuất hay đổi tài khoản (DB tách theo uid, người sau không thấy dữ liệu người trước nhưng tệp vẫn nằm trên đĩa). _(nguồn: docs/features/local-migration-core)_
- Hộp hỏi "Đưa dữ liệu trên máy này vào tài khoản?" (lát M2). _(nguồn: docs/features/local-migration-prompt)_
- Cài đặt "Dữ liệu trên máy này": đưa vào sau, hoàn tác 7 ngày, tạm dừng khi hạn mức. _(nguồn: docs/features/local-migration-settings)_
- Phần tính lời nhắc, đồng bộ và xin quyền đã có, nhưng ở release không có bộ lập lịch thật nên lời nhắc "chưa khả dụng": không có thông báo nào hiện. _(nguồn: docs/features/local-reminders)_
- Dọn màn đăng nhập cũ. _(nguồn: docs/features/login-cleanup)_
- Đăng nhập trung thực khi chưa có đăng nhập đám mây. _(nguồn: docs/features/login-local-mode-honest)_
- Hộp thoại gỡ thành viên, đổi vai và chuyển quyền đọc được trọn câu khi người kia chưa đặt tên hiển thị. _(nguồn: docs/features/member-dialog-empty-name)_
- Ở cỡ chữ 200%, tờ ngày bên dưới (cao tối đa 34% màn) ép lưới tháng còn ~17dp mỗi hàng ở hàng cuối, nên ô ngày nhỏ hơn 44dp và bị cắt (ảnh "trước"). _(nguồn: docs/features/month-grid-200-scale)_
- Quy tắc: chỗ đã có màn đích thì nối tới, chỗ chưa có thì ẩn. _(nguồn: docs/features/no-soon-toasts)_
- Màn Tìm trong ghi chú có thêm nút "Thay thế": ô "Thay bằng…", nút "Thay" (chỗ đang chọn) và "Thay tất cả". _(nguồn: docs/features/note-find-replace)_
- Màn xem (tìm, gập mục, xuất, việc đến hạn) và ghi chú ngày đổi theo ngay khi có bản kéo về từ máy khác, không nháy khung xương, giữ vị trí cuộn. _(nguồn: docs/features/note-view-live)_
- Đang tải lần đầu hoặc tải lỗi thì app chưa biết gì, nên không khẳng định đã đồng bộ và không đếm "0 ghi chú". _(nguồn: docs/features/notes-loading-status)_
- Không ghi "Đã đồng bộ" khi ghi chú thật ra chỉ nằm trên máy. _(nguồn: docs/features/notes-sync-pill-truth)_
- Chế độ thư viện và Thư mục thông minh. _(nguồn: docs/features/notes-views)_
- Câu báo không bị bảng đang mở che. _(nguồn: docs/features/notice-under-sheet)_
- Đồng bộ mặc định tắt, nên câu "sẽ đồng bộ khi có mạng" là hứa sai với đa số người dùng mới. _(nguồn: docs/features/offline-copy-truth)_
- **Lỗi:** màn cho chọn không gian giữ sẵn và số tháng lịch, nhưng không nơi nào dùng lựa chọn đó. _(nguồn: docs/features/offline-prefs-honest)_
- **Kiểm trước:** thanh công cụ soạn thảo vốn đã ở đáy màn; lựa chọn "một tay" chỉ màn Vùng với tới đọc, không đổi gì ở trình soạn. _(nguồn: docs/features/one-hand-effect)_
- Ghi chú bị xóa hẳn trước có thể để lại tệp trong kho attachments/ mà không bản ghi nào trỏ tới (tốn chỗ). _(nguồn: docs/features/orphan-attachment-files)_
- Gộp thao tác outbox update liên tiếp. _(nguồn: docs/features/outbox-coalesce)_
- Trước đây mọi lỗi khi gửi đều dừng cả lượt đồng bộ, nên một thay đổi luôn lỗi làm mọi thay đổi khác không lên được và không tải về được. _(nguồn: docs/features/outbox-stuck-op)_
- Ở danh sách ghi chú, dòng tác giả của ghi chú do **chính người dùng** viết hiện ảnh "?" và chữ **"Thành viên cũ"**, kể cả ở bản dùng thử một người. _(nguồn: docs/features/own-note-author)_
- Người có vai Người xem, Người bình luận hoặc Người chỉnh sửa mở Hồ sơ vẫn thấy email của mình (trước đây ô trống dù dòng dưới ghi "Lấy từ tài khoản Google"). _(nguồn: docs/features/profile-own-email)_
- **Lỗi:** chạm giờ, múi giờ, "Thêm chi tiết" ở tạo nhanh và "Nhân bản" sự kiện chỉ báo "sẽ có ở bước sau". _(nguồn: docs/features/quick-event-details)_
- Thành viên không gian chung bình luận vào từng đoạn của ghi chú và thấy bình luận của nhau. _(nguồn: docs/features/r4-comments)_
- Đang mở màn bình luận thì thấy ngay lời người khác viết; mở app lúc mất mạng vẫn đọc được bình luận đã tải. _(nguồn: docs/features/r4-comments-live)_
- Hộp đăng xuất, giờ đồng bộ ở Cài đặt và thẻ hồ sơ nói đúng tình trạng thật của tài khoản, không còn dữ liệu mẫu. _(nguồn: docs/features/real-account-status)_
- Cổng chia sẻ thật ở bản phát hành. _(nguồn: docs/features/real-share-sheet)_
- Máy chủ đòi "vừa đăng nhập" khi chuyển quyền chủ và hẹn xóa không gian. _(nguồn: docs/features/reauth-in-place)_
- **Lỗi:** dải "Mở gần đây" ở màn Ghim và Gần đây chỉ lấy 5 ghi chú đầu danh sách, không liên quan tới việc đã mở. _(nguồn: docs/features/recently-opened-real)_
- Người dùng chọn tuần bắt đầu từ Thứ Hai, Chủ Nhật hoặc Thứ Bảy (hoặc để app theo ngôn ngữ), và mọi màn lịch (tháng, tuần, ngày, theo ngày) đổi theo ngay. _(nguồn: docs/features/region-settings)_
- Khóa ứng dụng thật ở bản release (LOGIC-FIRST L1). _(nguồn: docs/features/release-app-lock)_
- Phiên cục bộ ở bản release: hết dữ liệu demo, giữ trạng thái qua lần mở sau. _(nguồn: docs/features/release-local-mode-polish)_
- Trước đây mở lại app luôn về không gian cá nhân. _(nguồn: docs/features/remember-workspace)_
- Backlog: phần cuối. _(nguồn: docs/features/reminder-other-workspace)_
- dọn tệp mồ côi một lần; gỡ từng tệp trước đây chỉ xóa bản ghi nên mỗi lần gỡ lại sinh một tệp mồ côi mới. _(nguồn: docs/features/removed-attachment-file)_
- Màn "Chưa mở được dữ liệu trên máy", trường hợp tệp hỏng, có thêm nút "Lưu phần còn đọc được". _(nguồn: docs/features/rescue-damaged-data)_
- Người dùng không còn thấy tên của bản thiết kế (Studio Hoa Mai, Quân, Linh, 田中, Phòng Sen) như thể là dữ liệu của mình. _(nguồn: docs/features/sample-names-in-copy)_
- Trình soạn thảo › Thêm › "Lưu thành mẫu": đặt tên (gợi ý sẵn tiêu đề ghi chú) rồi lưu vào mẫu của không gian đang mở. _(nguồn: docs/features/save-note-as-template)_
- **Lỗi:** tìm ghi chú chỉ dò tiêu đề, thẻ và 140 ký tự đầu: từ nằm sâu hơn thì báo "Không có kết quả". _(nguồn: docs/features/search-full-text)_
- Mất phiên ngoài ý muốn → màn "Phiên hết hạn". _(nguồn: docs/features/session-expired-route)_
- Ở không gian chung, ghi chú do **một thành viên khác** viết hiện ảnh "?" và chữ **"Thành viên cũ"** trên máy mọi người, dù người đó vẫn đang là thành viên. _(nguồn: docs/features/shared-note-author)_
- Chữ quan trọng đọc được ở máy hẹp; không lệch nút, không lặp thông tin. _(nguồn: docs/features/small-label-polish)_
- Trên màn báo tệp hỏng, sau khi đã lưu phần còn đọc được, hoặc không có gì để lưu, hiện thêm "Bắt đầu với dữ liệu trống". _(nguồn: docs/features/start-fresh-after-damage)_
- **Lỗi:** ở Tìm kiếm khi không có kết quả, khối biểu tượng và chữ lệch về bên trái nếu chữ ngắn hơn bề ngang màn. _(nguồn: docs/features/state-block-center)_
- Người dùng xem app đang chiếm bao nhiêu dung lượng trên máy và có bao nhiêu ghi chú, sự kiện, việc, thay đổi chưa đồng bộ. _(nguồn: docs/features/storage-usage)_
- Thông báo ở các màn con hiện ra. _(nguồn: docs/features/subpage-toast)_
- Đẩy sự kiện, việc, thẻ, mẫu, liên kết sự kiện–ghi chú. _(nguồn: docs/features/sync-calendar-tasks)_
- Hai máy sửa cùng một bản ghi khi ngoại tuyến rồi đồng bộ lại thì hội tụ mà **không mất chữ của người dùng**; chỉ khi hai bên sửa CÙNG một khối nội dung mới chờ người dùng chọn. _(nguồn: docs/features/sync-conflicts)_
- Lỗi đồng bộ ở bản release không lộ uid. _(nguồn: docs/features/sync-error-log-release)_
- Cổng đồng bộ Firestore: hợp đồng chung, thư mục, không gian cá nhân. _(nguồn: docs/features/sync-gateway-contract)_
- Đẩy ghi chú lên Firestore (cổng + Rules CAS). _(nguồn: docs/features/sync-notes)_
- **Lỗi:** tạm dừng 1 giờ rồi để màn Cài đặt đồng bộ mở: hết giờ đồng bộ đã chạy lại nhưng màn vẫn ghi đang tạm dừng. _(nguồn: docs/features/sync-pause-expiry-label)_
- Kéo dữ liệu về theo con trỏ (pull). _(nguồn: docs/features/sync-pull)_
- Kéo về cho thẻ, mẫu, sự kiện, việc và liên kết sự kiện–ghi chú. _(nguồn: docs/features/sync-pull-all-entities)_
- Lý do từ chối đồng bộ bằng câu dễ hiểu. _(nguồn: docs/features/sync-reject-reasons)_
- Từ Cài đặt, người dùng mở được "Trung tâm đồng bộ" (hàng đợi chưa gửi, xung đột, thay đổi bị từ chối) thay vì gặp thông báo "Màn này sẽ có ở bước sau". _(nguồn: docs/features/sync-status)_
- Lần đầu **nối đồng bộ Firestore vào app**, nhưng an toàn theo quyết định của chủ dự án: **mặc định TẮT**, hỏi **một lần**, chỉ chạy khi đủ **ba điều kiện**, ghi chú khóa **không… _(nguồn: docs/features/sync-status-real)_
- Ô của bảng được gửi lên dạng mảng lồng mảng (cells: [["a","b"]]). _(nguồn: docs/features/table-sync)_
- Lưới giờ của việc chỉ có 06:00 đến 21:30, bước 30 phút. _(nguồn: docs/features/task-any-time)_
- Bấm vào tên việc (lịch ngày, tuần, tháng, ghi chú ngày) mở bảng sửa: tên, ngày, giờ, nhắc; nút Xóa ghim ở đáy cùng nút Lưu. _(nguồn: docs/features/task-edit)_
- Không xóa việc nào của người dùng. _(nguồn: docs/features/task-orphan)_
- **Lỗi:** màn trống hứa "cả team cùng xem" cả khi đang ở không gian cá nhân hoặc đồng bộ chưa chạy. _(nguồn: docs/features/team-copy-personal)_
- Người tạo mẫu là mã người dùng. _(nguồn: docs/features/template-creator-id)_
- **Lỗi:** app để mở qua nửa đêm (hoặc mở lại từ nền) thì nhãn theo ngày đứng yên: ghi chú vẫn ghi "08:00" thay vì "Hôm qua". _(nguồn: docs/features/time-labels-past-midnight)_
- Chuyển quyền chủ không tự lấy lại được, nên trước khi giữ nút phải thấy rõ đang giao cho ai, kể cả khi người đó chưa đặt tên. _(nguồn: docs/features/transfer-show-target)_
- Giao diện hứa "giữ 30 ngày rồi tự xóa hẳn" nhưng trước đây không nơi nào xóa: ghi chú quá hạn chỉ bị ẩn khỏi Thùng rác, dữ liệu vẫn nằm trên máy. _(nguồn: docs/features/trash-auto-purge)_
- Tên người xóa ở Thùng rác và nút mời sau khi tạo không gian. _(nguồn: docs/features/trash-name-and-invite-cta)_
- Bản dùng thử: lời xóa tài khoản nói đúng. _(nguồn: docs/features/trial-delete-wording)_
- Trang xóa tài khoản trên web nói đúng. _(nguồn: docs/features/web-delete-honest)_
- Prototype có dòng gợi ý trên lưới tuần; app chưa có nên người mới không biết lưới tuần kéo được. _(nguồn: docs/features/week-drag-hint)_
- Người dùng xem danh sách các bản phát hành và thay đổi chính của từng bản; bản đang chạy có nhãn "Bạn đang dùng". _(nguồn: docs/features/whats-new)_
- Cài đặt → Lịch → "Giờ làm việc": chọn giờ bắt đầu và kết thúc, chỉnh từng 30 phút bằng nút (có nhãn cho trình đọc màn hình). _(nguồn: docs/features/working-hours)_
- Chủ sở hữu và quản trị viên đổi được tên, màu không gian chung; đổi tên hồ sơ thì thành viên khác thấy tên mới. _(nguồn: docs/features/workspace-info-real)_
- "Quay lại" ở Cài đặt không gian làm việc về đúng chỗ. _(nguồn: docs/features/ws-settings-back)_

## Nội bộ (không đưa vào Có gì mới)

- a11y-reading-order: nhánh `test/a11y-reading-order` là việc nội bộ (test/chore), không đưa vào Có gì mới
- a11y-reading-order-new-screens: nhánh `test/a11y-reading-order-new-screens` là việc nội bộ (test/chore), không đưa vào Có gì mới
- a11y-semantics: nhánh `chore/a11y-semantics` là việc nội bộ (test/chore), không đưa vào Có gì mới
- analytics-allowlist-guard: nhánh `test/analytics-allowlist-guard` là việc nội bộ (test/chore), không đưa vào Có gì mới
- app-content-by-workspace: chỉ còn mô tả kỹ thuật hoặc mã màn hình, chủ dự án quyết có đưa vào không và tự viết lại
- app-icon: chỉ còn mô tả kỹ thuật hoặc mã màn hình, chủ dự án quyết có đưa vào không và tự viết lại
- app-workspace-id-schema: chỉ còn mô tả kỹ thuật hoặc mã màn hình, chủ dự án quyết có đưa vào không và tự viết lại
- attach-file-picker: chỉ còn mô tả kỹ thuật hoặc mã màn hình, chủ dự án quyết có đưa vào không và tự viết lại
- attachment-path-after-update: chỉ còn mô tả kỹ thuật hoặc mã màn hình, chủ dự án quyết có đưa vào không và tự viết lại
- auth-apple: chỉ còn mô tả kỹ thuật hoặc mã màn hình, chủ dự án quyết có đưa vào không và tự viết lại
- auth-firebase-email: chỉ còn mô tả kỹ thuật hoặc mã màn hình, chủ dự án quyết có đưa vào không và tự viết lại
- auth-google: chỉ còn mô tả kỹ thuật hoặc mã màn hình, chủ dự án quyết có đưa vào không và tự viết lại
- auth-providers: chỉ còn mô tả kỹ thuật hoặc mã màn hình, chủ dự án quyết có đưa vào không và tự viết lại
- backlog-lint: nhánh `chore/backlog-lint` là việc nội bộ (test/chore), không đưa vào Có gì mới
- clipped-text-sheets: nhánh `test/clipped-text-sheets` là việc nội bộ (test/chore), không đưa vào Có gì mới
- clipped-text-sweep: nhánh `test/clipped-text-sweep` là việc nội bộ (test/chore), không đưa vào Có gì mới
- container-size-burndown-1: nhánh `chore/container-size-burndown` là việc nội bộ (test/chore), không đưa vào Có gì mới
- container-size-burndown-2: nhánh `chore/container-size-burndown-2` là việc nội bộ (test/chore), không đưa vào Có gì mới
- container-size-burndown-3: nhánh `chore/container-size-burndown-3` là việc nội bộ (test/chore), không đưa vào Có gì mới
- container-size-burndown-4: nhánh `chore/container-size-burndown-4` là việc nội bộ (test/chore), không đưa vào Có gì mới
- container-size-burndown-5: nhánh `chore/container-size-burndown-5` là việc nội bộ (test/chore), không đưa vào Có gì mới
- container-size-burndown-6: nhánh `chore/container-size-burndown-6` là việc nội bộ (test/chore), không đưa vào Có gì mới
- container-size-burndown-7: nhánh `chore/container-size-burndown-7` là việc nội bộ (test/chore), không đưa vào Có gì mới
- container-size-burndown-8: nhánh `chore/container-size-burndown-8` là việc nội bộ (test/chore), không đưa vào Có gì mới
- container-size-burndown-9: nhánh `chore/container-size-burndown-9` là việc nội bộ (test/chore), không đưa vào Có gì mới
- core-widgets-spacing-burndown: nhánh `chore/core-widgets-spacing-burndown` là việc nội bộ (test/chore), không đưa vào Có gì mới
- core-widgets-spacing-burndown-2: nhánh `chore/core-widgets-spacing-burndown-2` là việc nội bộ (test/chore), không đưa vào Có gì mới
- core-widgets-spacing-burndown-3: nhánh `chore/core-widgets-spacing-burndown-3` là việc nội bộ (test/chore), không đưa vào Có gì mới
- dead-code-allow-guard: nhánh `test/dead-code-allow-guard` là việc nội bộ (test/chore), không đưa vào Có gì mới
- dead-code-sweep: nhánh `chore/dead-code-sweep` là việc nội bộ (test/chore), không đưa vào Có gì mới
- dead-code-test-only-pair: nhánh `chore/dead-code-test-only-pair` là việc nội bộ (test/chore), không đưa vào Có gì mới
- delete-account-providers: chỉ còn mô tả kỹ thuật hoặc mã màn hình, chủ dự án quyết có đưa vào không và tự viết lại
- edit-ime-offline: chỉ còn mô tả kỹ thuật hoặc mã màn hình, chủ dự án quyết có đưa vào không và tự viết lại
- firebase-config: chỉ còn mô tả kỹ thuật hoặc mã màn hình, chủ dự án quyết có đưa vào không và tự viết lại
- firebase-emulator-rules: chỉ còn mô tả kỹ thuật hoặc mã màn hình, chủ dự án quyết có đưa vào không và tự viết lại
- firebase-project-best-note: chỉ còn mô tả kỹ thuật hoặc mã màn hình, chủ dự án quyết có đưa vào không và tự viết lại
- first-sync-permission: chỉ còn mô tả kỹ thuật hoặc mã màn hình, chủ dự án quyết có đưa vào không và tự viết lại
- flutter-token-scan-ratchet: nhánh `test/flutter-token-scan-ratchet` là việc nội bộ (test/chore), không đưa vào Có gì mới
- font-size-ts-helper: nhánh `chore/font-size-ts-helper` là việc nội bộ (test/chore), không đưa vào Có gì mới
- golden-multilang-key-screens: nhánh `test/golden-multilang-key-screens` là việc nội bộ (test/chore), không đưa vào Có gì mới
- golden-new-screens: nhánh `test/golden-new-screens` là việc nội bộ (test/chore), không đưa vào Có gì mới
- i18n-data-layer-3: chỉ còn mô tả kỹ thuật hoặc mã màn hình, chủ dự án quyết có đưa vào không và tự viết lại
- i18n-data-layer-4: chỉ còn mô tả kỹ thuật hoặc mã màn hình, chủ dự án quyết có đưa vào không và tự viết lại
- i18n-data-layer-5: chỉ còn mô tả kỹ thuật hoặc mã màn hình, chủ dự án quyết có đưa vào không và tự viết lại
- i18n-data-layer-6: chỉ còn mô tả kỹ thuật hoặc mã màn hình, chủ dự án quyết có đưa vào không và tự viết lại
- i18n-data-layer-7: chỉ còn mô tả kỹ thuật hoặc mã màn hình, chủ dự án quyết có đưa vào không và tự viết lại
- i18n-foundation: chỉ còn mô tả kỹ thuật hoặc mã màn hình, chủ dự án quyết có đưa vào không và tự viết lại
- i18n-hardcode-pr-gate: nhánh `test/i18n-hardcode-pr-gate` là việc nội bộ (test/chore), không đưa vào Có gì mới
- i18n-ja-all-routes: nhánh `test/i18n-ja-all-routes` là việc nội bộ (test/chore), không đưa vào Có gì mới
- ios-notifications-share-setup: chỉ còn mô tả kỹ thuật hoặc mã màn hình, chủ dự án quyết có đưa vào không và tự viết lại
- locale-format-audit: nhánh `test/locale-format-audit` là việc nội bộ (test/chore), không đưa vào Có gì mới
- login-provider-errors: nhánh `test/login-provider-errors` là việc nội bộ (test/chore), không đưa vào Có gì mới
- new-screens-a11y-sweep: nhánh `test/new-screens-a11y-sweep` là việc nội bộ (test/chore), không đưa vào Có gì mới
- note-find-collapse: chỉ còn mô tả kỹ thuật hoặc mã màn hình, chủ dự án quyết có đưa vào không và tự viết lại
- note-style-checkdue-backlink: chỉ còn mô tả kỹ thuật hoặc mã màn hình, chủ dự án quyết có đưa vào không và tự viết lại
- parity-audit-1: nhánh `docs/parity-audit-1` là việc nội bộ (test/chore), không đưa vào Có gì mới
- parity-audit-2: nhánh `docs/parity-audit-2` là việc nội bộ (test/chore), không đưa vào Có gì mới
- parity-audit-3: nhánh `docs/parity-audit-3` là việc nội bộ (test/chore), không đưa vào Có gì mới
- parity-check-3: nhánh `docs/parity-check-3` là việc nội bộ (test/chore), không đưa vào Có gì mới
- parity-check-4: nhánh `docs/parity-check-4` là việc nội bộ (test/chore), không đưa vào Có gì mới
- perf-cold-start-budget: nhánh `test/perf-cold-start-budget` là việc nội bộ (test/chore), không đưa vào Có gì mới
- perf-flake-hardening: nhánh `test/perf-flake-hardening` là việc nội bộ (test/chore), không đưa vào Có gì mới
- perf-lazy-lists-rest: nhánh `chore/perf-lazy-lists-rest` là việc nội bộ (test/chore), không đưa vào Có gì mới
- perf-lazy-lists-tasks: nhánh `chore/perf-lazy-lists-tasks` là việc nội bộ (test/chore), không đưa vào Có gì mới
- perf-open-last-startup: nhánh `test/perf-open-last-startup` là việc nội bộ (test/chore), không đưa vào Có gì mới
- perf-search-5000: nhánh `perf/search-5000-notes` là việc nội bộ (test/chore), không đưa vào Có gì mới
- perf-startup: nhánh `chore/perf-startup` là việc nội bộ (test/chore), không đưa vào Có gì mới
- prototype-token-burndown: nhánh `chore/prototype-token-burndown` là việc nội bộ (test/chore), không đưa vào Có gì mới
- prototype-token-guard: nhánh `test/prototype-token-guard` là việc nội bộ (test/chore), không đưa vào Có gì mới
- provider-reason-contrast: chỉ còn mô tả kỹ thuật hoặc mã màn hình, chủ dự án quyết có đưa vào không và tự viết lại
- real-data-in-debug-flavors: chỉ còn mô tả kỹ thuật hoặc mã màn hình, chủ dự án quyết có đưa vào không và tự viết lại
- regen-generated: nhánh `test/pr-ci-merge-ref-check` là việc nội bộ (test/chore), không đưa vào Có gì mới
- release-boot-smoke: nhánh `test/release-boot-smoke` là việc nội bộ (test/chore), không đưa vào Có gì mới
- release-notes-draft-refresh: nhánh `chore/release-notes-draft-refresh` là việc nội bộ (test/chore), không đưa vào Có gì mới
- release-readiness-check: nhánh `chore/release-readiness-check` là việc nội bộ (test/chore), không đưa vào Có gì mới
- release-safe-providers: chỉ còn mô tả kỹ thuật hoặc mã màn hình, chủ dự án quyết có đưa vào không và tự viết lại
- rules-unicode-size: nhánh `test/rules-unicode-size` là việc nội bộ (test/chore), không đưa vào Có gì mới
- settings-prefs: chỉ còn mô tả kỹ thuật hoặc mã màn hình, chủ dự án quyết có đưa vào không và tự viết lại
- sheet-grabber-token: nhánh `chore/sheet-grabber-token` là việc nội bộ (test/chore), không đưa vào Có gì mới
- sync-merge-no-loss: nhánh `test/sync-merge-no-loss` là việc nội bộ (test/chore), không đưa vào Có gì mới
- test-only-code-triage: nhánh `chore/test-only-code-triage` là việc nội bộ (test/chore), không đưa vào Có gì mới
- time-format: chỉ còn mô tả kỹ thuật hoặc mã màn hình, chủ dự án quyết có đưa vào không và tự viết lại
- trial-build-truth: nhánh `test/trial-build-truth` là việc nội bộ (test/chore), không đưa vào Có gì mới
- version-consistency-guard: nhánh `test/version-consistency-guard` là việc nội bộ (test/chore), không đưa vào Có gì mới
- wire-keyboard-shortcuts: chỉ còn mô tả kỹ thuật hoặc mã màn hình, chủ dự án quyết có đưa vào không và tự viết lại
- wire-member-remove-check: chỉ còn mô tả kỹ thuật hoặc mã màn hình, chủ dự án quyết có đưa vào không và tự viết lại

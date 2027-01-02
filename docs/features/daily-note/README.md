# Ghi chú hằng ngày (SCR-DAY-DAILY)

> Nhánh: `feat/daily-note` · Ngày: 2026-12-21 · Q168 · Từ kết luận mục 7 của `docs/features/parity-check-4/README.md` (#498, Should)

## Việc làm
Trước đây "Ghi chú hằng ngày" ở lịch ngày chỉ báo "sẽ có ở bước sau" và ô luôn "chưa có". Nay có màn thật theo `day-daily.html`:
- **Route** `/calendar/daily/<yyyy-MM-dd>` (`app_router.dart`; thanh điều hướng ẩn như màn sự kiện).
- **Màn soạn** (`features/calendar/daily_note_page.dart`): banner "Một ghi chú chung cho cả không gian"; ngày chưa có thì hiện trạng thái trống với nút **Tạo ghi chú**; có rồi thì soạn thẳng, **tự lưu** sau 600 ms ngừng gõ và khi rời màn (trạng thái "Đã lưu" / "Đã lưu trên máy · chưa đồng bộ" / "Chưa lưu được"); **Chèn mẫu theo ngày** (ngày + Mục tiêu hôm nay / Đã làm / Vướng mắc / Việc ngày mai; ngày chưa có thì tạo luôn bằng mẫu, đã có thì mẫu lên trên, chữ cũ giữ nguyên); **đổi ngày** bằng nút trước/sau hoặc **vuốt ngang**; mục **"Việc từ ghi chú này"** (việc có `noteId` là ghi chú của ngày đó, tích xong được); nút **"Xem cả ngày trên lịch"**.
- **Lịch ngày** (`calendar_date_page.dart`): ô ghi chú đọc dữ liệu thật (hiện dòng đầu, tối đa 2 dòng), chạm (hoặc mục "Ghi chú hằng ngày" của nút +) mở màn soạn. Bỏ thông báo tạm, khoá l10n `dayDailySoon` và `TODO(M4)` của mục này.
- **Người chỉ xem**: không tạo được (nói rõ), ghi chú có sẵn chỉ đọc, không có nút mẫu; ô trống ở lịch ngày không mở.

## Dữ liệu
Một ghi chú thường (Drift → outbox → đồng bộ `notes`, **không thêm bộ sưu tập hay trường Rules, không cần deploy lại Rules**) có **mã cố định theo ngày** `daily-<yyyy-MM-dd>` (`data/daily/daily_note.dart`): mỗi không gian (mỗi DB theo `uid`/không gian) chỉ có một ghi chú cho mỗi ngày, tạo lần đầu khi chạm Tạo hoặc gõ chữ đầu tiên (`create` giữ mã máy khách và không ghi đè nên lệnh phát lại an toàn). Nội dung là các đoạn, mỗi dòng văn bản một đoạn (giữ dòng trống); chỉ ghi lại khi chữ thật sự đổi nên xem ghi chú tạo ở nơi khác (có khối công việc/tiêu đề) không làm mất định dạng. Tiêu đề: "Ghi chú hằng ngày · <nhãn ngày>". Ghi chú hằng ngày vẫn hiện trong danh sách ghi chú như ghi chú thường.
Hai máy cùng tạo ghi chú của một ngày khi ngoại tuyến: trùng mã nên đi vào luồng xung đột ghi chú sẵn có (không mất chữ, không bị từ chối; giữ bản của mình thì hai máy hội tụ); xem test.

## Ba ngôn ngữ, theme
Chuỗi mới `daily*` (vi/en/ja) trong ARB; màu, cỡ chữ, khoảng cách đều dùng token (không thêm token mới). Chữ 200% không tràn; vùng chạm ≥ 44 (nút 48).

## Chưa làm / ghi chú
- **"Giao việc"** (SCR-DAY-ASSIGN) từ màn này chưa có (cùng TODO với lịch ngày); mục "Việc từ ghi chú này" hiện chỉ liệt kê và tích xong.
- Soạn bằng ô văn bản thuần (một đoạn mỗi dòng), chưa dùng trình soạn khối đầy đủ; "Hà ghi thêm ở máy khác"/con trỏ cộng tác của prototype là phòng thử, không làm.
- Ghi chú cùng ngày bị xung đột phiên bản khi lưu thì ghi đè lên bản mới nhất bằng chữ đang soạn.
- Chưa kiểm trên simulator iPhone 17 Pro; ảnh dựng bằng widget test.

## Ảnh
`screenshots/`: `daily-empty-{light,dark}` (ngày chưa có), `daily-note-{light,dark}` (có nội dung từ mẫu, việc gắn), `date-cell-{light,dark}` (ô trong lịch ngày hiện dòng đầu).

## Kiểm thử
`test/data/daily/daily_note_test.dart`, `test/calendar/daily_note_page_test.dart` (tạo, tự lưu, lưu khi rời màn, mở lại, đổi ngày, vuốt, mẫu, chỉ xem, việc, chữ 200%), `test/calendar/calendar_date_page_test.dart` (ô đọc dữ liệu thật, quyền), `test/data/sync/daily_note_sync_test.dart` (hai máy).

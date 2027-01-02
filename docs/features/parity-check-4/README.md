# Kiểm các mục "cần kiểm lại" của parity-audit-3

> Nhánh: `docs/parity-check-4` · Ngày: 2026-12-20 · PR: Q143 · Gói: WP-19 · **Chỉ ghi nhận, không sửa `app/lib`.** Tech Lead chuyển các mục "cần làm" thành task riêng. Nối tiếp `docs/features/parity-audit-3/README.md` (các mục 7, 8, 10, 13).

## Cách làm
- **Mã**: đọc `calendar_date_page.dart`, `meeting_marks_page.dart`, `gcal_overlay_page.dart`, `app_lock_page.dart` và `app_router.dart`, đối chiếu với `day-daily.html`, `meet-marks.html`, `gcal-overlay.html`, `set-applock.html`.
- **Ảnh app**: dựng từng màn bằng widget test (tệp tạm, đã xóa) ở 402×874 (x2), sáng và tối, dữ liệu giả có sẵn của các test hiện có: lịch ngày 26/10 (`calendar_date_page_test`), tuần có cuộc họp đã ghi (`meeting_marks_page_test`), `FakeGcalGateway` đã kết nối (`gcal_ui_test`), `FakeAppLockService` (`app_lock_page_test`).
- **Giới hạn**: không phải simulator iPhone 17 Pro; phông thử nghiệm chỉ có Roboto. **Không chụp ảnh prototype** (kết luận dựa trên đọc mã HTML của prototype). Ảnh "Khóa ứng dụng đã bật" chụp ngay sau khi bật, công tắc còn đang chuyển động nên hiện như tắt; nhìn vào hàng lựa chọn "Khóa lại sau" để thấy trạng thái bật.

## Kết luận
| Mục | Câu hỏi | Kết luận | Mức đề xuất |
|---|---|---|---|
| 7 | Ghi chú hằng ngày: có màn soạn riêng chưa? | **Không có, cần làm.** Ô "Chưa có — chạm để viết ghi chú cho 26/10" và mục "Ghi chú hằng ngày" trong menu nút + chỉ hiện thông báo "Ghi chú hằng ngày sẽ có ở bước sau". Không có đường dẫn nào cho màn này trong `app_router.dart`; mã còn `TODO(M4): ghi chú hằng ngày thật (SCR-DAY-DAILY)`. Ô luôn ở trạng thái "chưa có" (không đọc dữ liệu). | Should |
| 8 | Họp: dòng "Quyết định", chip "1 việc mở", avatar người dự | **Một phần.** Chip "1 việc mở" **có** (cạnh nhãn "Ghi chú", khi cuộc họp có ghi chú và còn việc mở). Dòng xem trước **có** nhưng chỉ là dòng đầu của ghi chú ("Chốt phạm vi beta"), **không có** nhãn "Quyết định:" vì app không tách mục quyết định trong ghi chú. Avatar người dự **không có** (thẻ chỉ có thanh màu, giờ, tiêu đề, nhãn và xem trước). Lần trước không thấy vì dữ liệu giả của ảnh cũ chưa có cuộc họp đã ghi. | Could (nhãn "Quyết định" cần mô hình tách quyết định; avatar cần danh sách người dự trên thẻ) |
| 10 | Lớp Lịch Google đã kết nối | **Có, khác bố cục.** App không phải lưới tháng có sự kiện Google xen vào: là màn danh sách riêng `/calendar/google` ("Lịch có lớp Google"): thẻ "Ai thấy lịch Google của bạn? Chỉ mình bạn", công tắc "Hiện lớp Google trên Lịch", rồi sự kiện Google nhóm theo ngày, mỗi thẻ có chấm "G". Không có viền đứt "Chỉ mình bạn" trên từng sự kiện và không có lưới tháng; tới đó bằng menu của màn Lịch. Prototype (`gcal-overlay.html`) trộn sự kiện Google viền đứt vào lưới tháng và dòng thời gian. | Could (nếu muốn trộn vào lưới tháng) |
| 13 | Khóa ứng dụng: luồng tạo mã 6 số | **Không có, theo thiết kế khác.** App dùng `AppLockService` (local_auth: Face ID, vân tay hoặc mật mã máy) nên bật công tắc không có bước tạo mã 6 số, không có màn giới thiệu (hình ổ khóa, ba ý lợi ích, nút "Tạo mã 6 số", "Để sau"). Bật công tắc hỏi xác thực hệ điều hành rồi hiện hàng "Khóa lại sau" (Ngay lập tức, 1, 5, 15 phút). Ghi rõ ở đầu `app_lock_page.dart`. | Could (chỉ cần làm nếu chủ dự án muốn mã riêng) |

## Chi tiết

### Mục 7 — Ghi chú hằng ngày
- `features/calendar/calendar_date_page.dart`: ô chạm gọi `onDaily` → `_toast(dayDailySoon)`; mục `daily` của menu nút "+" cũng chỉ báo "sẽ có ở bước sau". Test `chạm ô ghi chú hằng ngày báo chưa có` khoá hành vi này.
- Prototype `day-daily.html`: màn soạn riêng, banner "Một ghi chú chung cho cả không gian", chèn mẫu theo ngày, vuốt đổi ngày, "Việc từ ghi chú này". Không phần nào có trong app.
- Ảnh: `app-daily-tap-{light,dark}.png` (ô ngay sau khi chạm; thông báo hiện ở lớp thông báo của màn, không lọt vào ảnh).

### Mục 8 — Họp và ghi chú
- `features/calendar/meeting_marks_page.dart`: thẻ gồm nhãn `Ghi chú` (`meetingNote`) hoặc `Chưa ghi`, chip `N việc mở` (`entry.openTasks > 0`) và dòng xem trước `entry.preview` (tối đa 2 dòng).
- Ảnh `app-meet-marks-{light,dark}.png`: cuộc họp 30/11 có ghi chú → "Ghi chú", "1 việc mở", "Chốt phạm vi beta"; các buổi chưa ghi có nút "Ghi nhanh".
- Thiếu so với `meet-marks.html`: tiền tố "Quyết định:" (prototype lấy `m.decisions[0]`) và avatar người dự.

### Mục 10 — Lớp Lịch Google
- `features/gcal/gcal_overlay_page.dart` đã kết nối: công tắc lớp, danh sách sự kiện theo ngày (giờ, nhóm lịch Cá nhân/Công việc/Gia đình, chấm "G"). Ảnh `app-gcal-connected-{light,dark}.png` (kết nối bằng `FakeGcalGateway`, 10/12/2026).
- Quyền riêng tư đúng ý prototype: thẻ "Chỉ mình bạn. Đồng đội và cả quản trị viên đều không thấy."

### Mục 13 — Khóa ứng dụng
- `features/settings/app_lock_page.dart`: thẻ công tắc + hộp "Hãy biết giới hạn" (4 ý); khi bật thêm hàng "Khóa lại sau". Ảnh `app-applock-off-*` và `app-applock-on-*` (xem giới hạn về công tắc ở trên).

## Gợi ý cho Tech Lead (không tự chuyển thành task)
- (7) Should: màn soạn ghi chú hằng ngày (`SCR-DAY-DAILY`) và lưu thật; nên đi cùng dữ liệu ghi chú hằng ngày theo ngày.
- (8), (10), (13) Could: chỉ làm nếu muốn khớp prototype hơn; (13) là quyết định sản phẩm (mã riêng hay khoá hệ điều hành).

## Ảnh
`screenshots/`: `app-daily-tap`, `app-meet-marks`, `app-gcal-connected`, `app-applock-off`, `app-applock-on` (mỗi loại có `-light` và `-dark`).

## Kiểm thử
Không đổi mã nguồn: `git diff origin/staging -- app/lib` rỗng. Chưa kiểm trên máy thật.

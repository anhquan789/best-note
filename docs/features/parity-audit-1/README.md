# Đối chiếu prototype và app, đợt 1 (6 màn dùng nhiều nhất)

> Nhánh: `docs/parity-audit-1` · Ngày: 2026-12-13 · PR: Q115 · Gói: WP-19 · **Chỉ ghi nhận, không sửa `app/lib`.** Tech Lead chuyển các mục Must thành task riêng.

## Phạm vi và cách làm
`tool/screen_coverage.py` chỉ đo "màn có dấu vết trong app"; chưa đo app có đủ chức năng và bố cục như prototype không. Đợt này đối chiếu 6 màn (tên mã theo `design/prototype/assets/js/manifest.js`: `SCR-NOTE-EDIT` trong BACKLOG là `SCR-EDIT-NOTE`, `SCR-SEARCH` là `SCR-SRCH-HOME`), trạng thái mặc định, tiếng Việt, sáng và tối, khung 402×874.
- **Prototype**: mở `screens/<...>.html?raw=1&embed=1&theme=light|dark` ở khung 402×874, chụp trong trình duyệt của app.
- **App**: chạy `BestNoteApp` thật (router, theme như app) bằng widget test ở 402×874 (x2), vai trò chủ sở hữu, dữ liệu giả có sẵn, rồi chụp lớp dựng; ảnh nằm ở `screenshots/app-*.png`. Dữ liệu giả của app khác dữ liệu mẫu của prototype nên **không so nội dung dòng/sự kiện, chỉ so cấu trúc, chức năng, bố cục**.
- **Giới hạn**: phông thử nghiệm chỉ có Roboto nên chữ Nhật trong ảnh app hiện ô vuông (không phải lỗi app); đồng hồ giả lập của app làm lưới tuần cuộn tới 03:00 còn prototype cuộn tới ~10:00 (không tính là lệch); chỉ so trạng thái mặc định (chưa so rỗng/tải/lỗi); mỗi dòng dưới đây là quan sát bằng mắt trên cặp ảnh, chưa đo từng điểm ảnh.

Mức: **Must** = thiếu chức năng cốt lõi hoặc nút trông có mà không làm gì; **Should** = lệch bố cục/chức năng phụ rõ rệt; **Could** = khác nhỏ hoặc prototype chưa chốt.

## Bảng khác biệt
(Số thứ tự là mã dòng để tham chiếu; mã 14 đã bỏ vì chỉ là chip "Chỉ xem" của vai trò thấp ở ảnh nháp đầu, không còn ở ảnh chủ sở hữu.)

| # | Màn | Chỗ lệch | Mức | Prototype | Mã app |
|---|---|---|---|---|---|
| 1 | Danh sách ghi chú | App thêm dòng "Ghim và Gần đây" (có mũi tên) dưới thanh tiêu đề; prototype không có dòng này ở mặc định | Could | `screens/03-notes/note-list.html` | `features/notes/notes_page.dart` |
| 2 | Danh sách ghi chú | App có huy hiệu số chưa đọc trên chuông (4) và trên nút chuyển không gian (3); prototype chuông không huy hiệu | Could | cùng trên | `features/notes/widgets/notes_header.dart` |
| 3 | Danh sách ghi chú | App thêm nút "⋮" ở từng thẻ (menu hành động); prototype dùng giữ-để-chọn, không có nút | Could | cùng trên | `features/notes/widgets/note_row.dart` |
| 4 | Danh sách ghi chú | Prototype có chú thích nổi "Giữ để chọn mẫu" ở nút "+"; app không hiện gợi ý này | Could | cùng trên | `features/notes/notes_page.dart` (`_Fab`) |
| 5 | Danh sách ghi chú | Thẻ ghi chú, nhóm "Đã ghim / Ghi chú", thanh bộ lọc, chuyển danh sách/lưới, trạng thái "Đã đồng bộ" khớp | khớp | cùng trên | cùng trên |
| 6 | Soạn thảo | **Thanh công cụ định dạng**: prototype có B / I / U, tiêu đề H, danh sách, đánh số, checklist, trích dẫn ngay trên bàn phím; app chỉ có thanh theo khối (H, tài liệu, checklist, T, lưới, +, lên, xuống), **không có in đậm/nghiêng/gạch chân** (đã biết: trình soạn thảo chưa có định dạng chữ trong dòng, nên phím tắt ⌘B/I/U của Q85 chưa làm được) | **Must** | `screens/04-editor-collab/edit-note.html` | `features/editor/editor_page.dart`, `features/editor/text_style_sheet.dart` |
| 7 | Soạn thảo | **Bố cục đầu trang**: app đặt một khối ~12 nút tắt (Tệp đính kèm, Ảnh, Lịch sử, Việc có hạn, Bình luận, Liên kết, Xuất, Khóa, Tìm trong ghi chú, Chữ thành sự kiện, Gập/mở mục) chiếm khoảng 40% chiều cao màn trước khi tới nội dung; prototype đưa nội dung lên ngay và gom thao tác vào menu "⋮" | **Should** (nặng ở màn nhỏ) | cùng trên | `features/editor/editor_page.dart` |
| 8 | Soạn thảo | Prototype có cụm người đang xem (hai avatar), nút bình luận kèm số (5) và chip tiến độ việc "1/4 xong" cạnh trạng thái đồng bộ; app có chip "1/3 việc" nhưng **không có avatar hiện diện và không có nút bình luận ở thanh tiêu đề** (bình luận chỉ ở khối nút tắt) | Should | cùng trên | `features/editor/editor_page.dart` |
| 9 | Soạn thảo | Prototype tô vàng đoạn có bình luận (gạch dưới); app không tô | Should | cùng trên | `features/editor/editor_page.dart` |
| 10 | Soạn thảo | Tiêu đề app lớn trong thẻ nội dung và có đầu mục màu xanh ("Mục tiêu"); prototype dùng tiêu đề đen và đầu mục đen; app có nút chia sẻ ở thanh tiêu đề, prototype không | Could | cùng trên | `features/editor/editor_page.dart` |
| 11 | Lịch tháng | **Ô ngày**: prototype tô nền cho ngày có sự kiện, chấm màu nhiều ô, nhãn "+N" khi quá nhiều và dấu vuông cho sự kiện cả ngày; app chỉ có chấm màu (tối đa vài chấm), **không có "+N" và không có dấu cả ngày** | Should | `screens/05-calendar/cal-month.html` | `features/calendar/calendar_page.dart` |
| 12 | Lịch tháng | Dòng ngày ở bảng dưới: app để nút "Mở ngày" sát nút "+ Thêm" (không có khoảng thở ở khung 402), prototype cho tiêu đề ngắt hai dòng để chừa chỗ | Should | cùng trên | `features/calendar/calendar_page.dart` |
| 13 | Lịch tháng | Prototype có hai mũi tên đổi tháng nhỏ cạnh dòng gợi ý và cả cặp mũi tên lớn; app chỉ có cặp lớn (dòng gợi ý không có mũi tên) | Could | cùng trên | `features/calendar/calendar_page.dart` |
| 15 | Lịch tuần | Prototype có hàng "Cả ngày" với ba khối và cảnh báo "kéo trên lưới để tạo sự kiện" ở lần đầu; app có hàng "Cả ngày" nhưng **không có gợi ý kéo-thả lần đầu** | Should | `screens/05-calendar/cal-week.html` | `features/calendar/calendar_week_page.dart` |
| 16 | Lịch tuần | Cột hôm nay: prototype tô vàng nhạt cả cột, app tô be nhạt (cùng ý, khác sắc nhẹ); đường "bây giờ" và khối sự kiện đa cột (chữ Nhật, cột hẹp) cùng cách cắt chữ "…" | khớp | cùng trên | cùng trên |
| 17 | Thanh trên của lịch tuần: app có thêm nút "⋮" (menu) cạnh nút tìm; prototype chỉ có nút tìm | Could | cùng trên | `features/calendar/calendar_week_page.dart` |
| 18 | Cài đặt | **Thẻ hồ sơ** ở đầu (avatar, tên, email, nhãn "Chủ sở hữu", hàng không gian làm việc có nút chuyển, hàng Gói "Miễn phí", hàng Đồng bộ): app không có thẻ hồ sơ; hồ sơ nằm trong nhóm "Tài khoản", không gian/gói nằm ở nhóm khác | **Should** | `screens/09-settings-plans/set-home.html` | `features/settings/settings_page.dart` |
| 19 | Cài đặt | Thẻ "Sức khỏe cài đặt 1/5" (việc thiết lập còn lại, nút làm tiếp): prototype tự ghi "đề xuất sau 1.0" nên app không có là đúng hiện trạng | Could (sau 1.0) | cùng trên | chưa có |
| 20 | Cài đặt | Chip nhanh: prototype có "Chữ lớn, Tối, Gói, Xuất dữ liệu"; app có "Tối, Chữ lớn, Gói" (**thiếu "Xuất dữ liệu"**) và thứ tự khác | Could | cùng trên | `features/settings/settings_page.dart` |
| 21 | Cài đặt | Danh sách: prototype giản lược dưới thẻ hồ sơ; app dùng các nhóm gập (Tài khoản mở sẵn, Không gian làm việc, Thông báo…) với mô tả từng dòng; có ô tìm cài đặt ở cả hai | Could | cùng trên | `features/settings/settings_page.dart` |
| 22 | Tìm kiếm | **Tab "Sự kiện"**: app hiện tab nhưng nội dung là "sắp có" (`searchEventsSoonTitle`); prototype có tìm sự kiện | **Must** (tab có mà không dùng được) | `screens/03-notes/srch-home.html` | `features/search/search_page.dart` (`_eventsTab`) |
| 23 | Tìm kiếm | Khi chưa gõ: prototype hiện "Gần đây" (có nút xóa từng mục), "Thử ngay" (4 thẻ mẫu cú pháp) và dòng "Chỉ tìm trong ghi chú bạn có quyền xem ở …"; app hiện luôn "Tất cả ghi chú" (danh sách dài), có "gần đây" trong mã nhưng chỉ khi đã có lịch sử, **không có thẻ "Thử ngay" và dòng quyền riêng tư** | Should | cùng trên | `features/search/search_page.dart` (`_Recents`) |
| 24 | Tìm kiếm | Chip lọc: prototype "Chỉ lịch / Tất cả / thư mục…"; app chỉ có thư mục (không "Tất cả", không "Chỉ lịch") | Could | cùng trên | `features/search/search_page.dart` (`_Filters`) |
| 25 | Tìm kiếm | Prototype không có nút quay lại trên thanh (màn gốc trong thanh điều hướng); app có mũi tên quay lại | Could | cùng trên | `features/search/search_page.dart` |

## Ảnh (cặp prototype / app)
Tên tệp trong `screenshots/`: `proto-<màn>-<light|dark>.jpg` và `app-<màn>-<light|dark>.png`, với màn thuộc `notelist`, `editor`, `month`, `week`, `settings`, `search`.

| Màn | Prototype sáng | App sáng | Prototype tối | App tối |
|---|---|---|---|---|
| Danh sách ghi chú | ![](screenshots/proto-notelist-light.jpg) | ![](screenshots/app-notelist-light.png) | ![](screenshots/proto-notelist-dark.jpg) | ![](screenshots/app-notelist-dark.png) |
| Soạn thảo | ![](screenshots/proto-editor-light.jpg) | ![](screenshots/app-editor-light.png) | ![](screenshots/proto-editor-dark.jpg) | ![](screenshots/app-editor-dark.png) |
| Lịch tháng | ![](screenshots/proto-month-light.jpg) | ![](screenshots/app-month-light.png) | ![](screenshots/proto-month-dark.jpg) | ![](screenshots/app-month-dark.png) |
| Lịch tuần | ![](screenshots/proto-week-light.jpg) | ![](screenshots/app-week-light.png) | ![](screenshots/proto-week-dark.jpg) | ![](screenshots/app-week-dark.png) |
| Cài đặt | ![](screenshots/proto-settings-light.jpg) | ![](screenshots/app-settings-light.png) | ![](screenshots/proto-settings-dark.jpg) | ![](screenshots/app-settings-dark.png) |
| Tìm kiếm | ![](screenshots/proto-search-light.jpg) | ![](screenshots/app-search-light.png) | ![](screenshots/proto-search-dark.jpg) | ![](screenshots/app-search-dark.png) |

## Đề xuất cho Tech Lead (chỉ gợi ý, không tự chuyển thành task)
- **Must**: (6) định dạng chữ trong dòng cho trình soạn thảo (B/I/U trên thanh công cụ; kéo theo ⌘B/I/U của Q85); (22) làm tab "Sự kiện" của tìm kiếm hoặc ẩn tab cho tới khi làm được.
- **Should** đáng làm sớm: (7) gom khối nút tắt của soạn thảo vào menu/cuộn ngang để nội dung lên đầu; (11) "+N" và dấu cả ngày ở ô tháng; (18) thẻ hồ sơ ở đầu Cài đặt; (23) màn tìm kiếm trống có "Gần đây", "Thử ngay", dòng quyền riêng tư; (8)(9) hiện diện và tô bình luận (phụ thuộc đồng sửa thời gian thực).

## Kiểm thử
Chỉ thêm tài liệu và ảnh; không đổi `app/lib` (`git diff origin/staging -- app/lib` rỗng). Ảnh app dựng lại được bằng cách chạy `BestNoteApp` ở 402×874 với `currentRoleProvider` là chủ sở hữu và đường dẫn `/notes`, `/notes/edit/n1`, `/calendar`, `/calendar/week`, `/settings`, `/notes/search`.

## Ghi chú / việc còn lại
Chưa đối chiếu các trạng thái rỗng, tải, lỗi, ngoại tuyến, vai trò thấp và tiếng Anh/Nhật; có thể làm ở đợt 2 cho các màn còn lại.

# Ngân sách hiệu năng và danh sách ghi chú dựng lười (Q50)

> Nhánh: `chore/perf-startup` · Ngày: 2026-12-07 · PR: xem PR của nhánh này

Hàng đợi Q50, WP-19 lát 4: đo và giữ ngân sách hiệu năng cho ba tình huống nặng nhất, và sửa chỗ vượt ngân sách duy nhất tìm được. Không đổi giao diện.

## Số đo (đồng hồ thật, `flutter test` trên máy phát triển; CI chậm hơn nên ngưỡng rộng)
| Tình huống | Trước | Sau | Ngưỡng giữ (CI) |
|---|---|---|---|
| Khởi động nguội tới khung đầu tiên (dựng `BestNoteApp`) | 455 ms | 455–520 ms (không đổi, nhiễu đo) | < 3 giây |
| Mở danh sách 5.000 ghi chú | **9.978 ms**, dựng **5.000** dòng | **272–693 ms**, dựng **5** dòng | < 3 giây và < 40 dòng được dựng |
| Cuộn tới ghi chú thứ 5.000 | không đo được (cả danh sách đã dựng) | tới được, vẫn < 40 dòng được dựng | — |
| Gõ trong ghi chú 20.000 ký tự (một khối) | 23 ms/phím | 25 ms/phím (không đổi) | < 250 ms/phím |

Trình soạn thảo đã dựng lười từ trước (ghi chú 5.000 khối có test riêng `editor_long_doc_test`), nên chỉ danh sách ghi chú cần sửa.

## Nguyên nhân và cách sửa
`NotesPage` đặt toàn bộ các dòng vào một `Column` trong `ListView`, nên mở 5.000 ghi chú là dựng 5.000 `NoteRow`. Nay trang dùng `CustomScrollView` với `SliverList.builder` (`NoteListSliver`): chỉ dựng các dòng gần màn hình.

Giao diện giữ nguyên: thẻ bo 16, viền trong 1px, ngăn dòng 1px. Vì thẻ liền không bọc được một danh sách lười, mỗi dòng tự vẽ phần nền và viền của mình (dòng đầu bo hai góc trên, dòng cuối bo hai góc dưới, dòng giữa chỉ hai cạnh dọc) bằng `_CardSegment`/`_SegmentBorderPainter`, dùng token `rLg` và `stroke`. Các golden của màn Ghi chú (sáng/tối) vẫn qua; ảnh chụp trên iPhone 17 Pro (`screenshots/notes-list-light.png`) cho thấy thẻ liền, bo góc và ngăn dòng như cũ. `NoteList` (Column) vẫn dùng cho danh sách ngắn ở màn thư mục thông minh.

## Kiểm thử
- `test/perf/perf_budget_test.dart`: bốn bài đo ở trên; in `PERF ...` để ghi số đo; chạy được trên CI (dữ liệu giả 5.000 ghi chú dựng trong bộ nhớ, không cần mạng).
- Cập nhật `note_actions_sheet_test`, `note_style_entry_test`, `tags_page_test`: dòng ngoài màn hình nay chỉ có trong cây sau khi cuộn tới (`scrollUntilVisible` thay cho `ensureVisible`/kiểm tra tồn tại).

## Việc còn lại
Cuộn danh sách bằng máy thật chưa đo FPS (chỉ đo dựng); khởi động nguội thật (Firebase, Drift) chưa nối nên số đo hiện là của khung đầu tiên với dữ liệu giả. Nên đo lại khi Q-nối Firebase xong.

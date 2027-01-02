# WP-19 lát 6: danh sách dài còn lại dựng lười (Q58, phần 1)

> Nhánh: `chore/perf-lazy-lists-rest` · Ngày: 2026-12-10 · PR: xem PR của nhánh này

Nối #209 (danh sách ghi chú). **Q58 làm theo hai lát**; đây là lát 1.

## Màn nào đã lười từ trước, màn nào sửa ở lát này
| Màn | Trước | Lát này |
|---|---|---|
| Ghi chú (kể cả lọc theo Thư mục/Thẻ) | lười từ #209 (`NoteListSliver`) | không đổi |
| Lịch dạng danh sách (agenda) | lười từ trước (`SliverList.builder` theo ngày) | không đổi, thêm bài đo |
| **Tìm kiếm** (kết quả) | `Column` trong `SingleChildScrollView`: dựng cả 5.000 dòng | lười |
| **Thùng rác** | `Column` trong `SingleChildScrollView` | lười |
| **Thư mục thông minh** (ghi chú theo luật thẻ/thư mục) | `NoteList` (`Column`) | lười (`NoteListSliver`) |
| Danh sách công việc (`meeting_tasks_page`) | mỗi nhóm một thẻ `Column` | **chưa làm, lát 2** |

Lát 2 (danh sách công việc) bị hoãn: tách mỗi việc thành một đoạn thẻ làm nhãn trợ năng của ô tích gộp vào nút cha ở bài test `trợ năng: ô tích có nhãn…`, cần xử lý riêng để không đổi khẳng định.

## Cách làm
- `CardSegment` (thẻ liền ghép từ các đoạn, viền vẽ trên nội dung) đưa từ `note_row.dart` ra `core/widgets/card_segment.dart` để Tìm kiếm dùng chung; `NoteList` và `NoteListSliver` giữ nguyên giao diện.
- Tìm kiếm và Thùng rác đổi `SingleChildScrollView` thành `CustomScrollView` với `SliverList.builder`; phần đầu (bộ lọc, banner) và chân (nút xóa hết) là `SliverToBoxAdapter`.
- `SubpageScaffold` có thêm tham số `slivers` cho trang con có danh sách dài (thư mục thông minh); không truyền thì vẫn là `ListView(children)` như cũ.
- Giao diện sáng/tối không đổi: golden hiện có vẫn qua, không phải sửa test cũ.

## Số đo (5.000 mục, máy dev, đồng hồ thật)
| Màn | Trước: mở / dòng dựng | Sau: mở / dòng dựng |
|---|---|---|
| Tìm kiếm | 4.625 ms / 5.000 | ~600 ms / 7 |
| Thùng rác | 8.095 ms / 5.000 | ~100 ms / 5 |
| Thư mục thông minh | 8.797 ms / 5.000 | ~55 ms / 9 |
| Lịch dạng danh sách (đã lười) | | ~120 ms / 113 chữ |

Ngưỡng trong test (rộng 5-10 lần số đo): dòng dựng < 40 (agenda: chữ dựng < 400), mở < 3 giây, cuộn tới mục cuối vẫn tới được và vẫn lười.

## Ảnh chụp
Giao diện không đổi; ảnh sáng/tối của Tìm kiếm, Thùng rác và Thư mục thông minh (trạng thái trống: dữ liệu mẫu chưa có ghi chú khớp).
![Tìm kiếm (sáng)](screenshots/search-light.png)
![Tìm kiếm (tối)](screenshots/search-dark.png)
![Thùng rác (sáng)](screenshots/trash-light.png)
![Thùng rác (tối)](screenshots/trash-dark.png)
![Thư mục thông minh (sáng)](screenshots/smart-light.png)
![Thư mục thông minh (tối)](screenshots/smart-dark.png)

## Kiểm thử
`app/test/perf/lazy_lists_test.dart`: bốn bài đo (Tìm kiếm, Thùng rác, Thư mục thông minh, agenda), mỗi bài khẳng định số dòng dựng, thời gian mở và cuộn tới mục cuối. Commit `test:` đi trước và đỏ trên mã cũ.

## Phát hiện ngoài phạm vi
Ở tiếng Việt, chữ 200%, `SyncRow` của màn Ghi chú (`notes_header.dart:151`) tràn 10 px bên phải; Q57 chỉ duyệt ja/en nên chưa bắt được. Sẽ báo để Tech Lead xếp việc.

# WP-19 lát 6 phần 2: danh sách công việc dựng lười (Q58)

> Nhánh: `chore/perf-lazy-lists-tasks` · Ngày: 2026-12-11 · PR: xem PR của nhánh này

Hoàn tất Q58 sau #243 (phần 1: Tìm kiếm, Thùng rác, Thư mục thông minh).

## Màn: Việc từ cuộc họp (`SCR-MEET-TODO`, `meeting_tasks_page.dart`)
Trước: mỗi nhóm là một thẻ `Column` chứa mọi dòng việc trong một `ListView`, nên 5.000 việc của một cuộc họp dựng đủ 5.000 dòng.
Sau: mỗi nhóm là một `SliverList.builder` gồm đoạn tiêu đề nhóm và các đoạn dòng việc; thẻ liền ghép bằng `CardSegment` (lề ngang 0 vì danh sách đã có lề). Phần đầu (chuyển nhóm, bộ lọc, tiến độ) là một sliver; khóa `mt-g-*` đặt trên đoạn tiêu đề nhóm.

## Nhãn trợ năng (theo yêu cầu của Tech Lead: sửa cấu trúc, không sửa khẳng định)
Khi mỗi việc là một phần tử của danh sách, ô tích (`Semantics(button, checked, label)` không phải ranh giới) bị gộp cùng chữ của dòng vào một nút (nhãn dài ~53 ký tự thay vì "Đánh dấu xong việc …"). Sửa: ô tích đặt `container: true` để thành nút riêng, chữ dòng việc vẫn gộp ở nút dòng. Test `trợ năng: ô tích có nhãn…` giữ nguyên, không đổi khẳng định, không cần `scrollUntilVisible`.

## Số đo (5.000 việc trong một cuộc họp, máy dev)
| | Trước | Sau |
|---|---|---|
| Mở màn | 79.610 ms, 5.000 dòng dựng | 130–580 ms, 11 dòng dựng |

Ngưỡng trong test: dòng việc dựng < 40, mở < 3 giây, cuộn tới việc thứ 4.999 vẫn tới được và vẫn lười (bước cuộn 800 px, nhỏ hơn chiều cao màn hình để không nhảy qua dòng; mục này không nằm cuối danh sách).

## Ảnh chụp
Giao diện không đổi (thẻ liền, viền, nền tiêu đề nhóm); sáng và tối.
![Việc từ cuộc họp (sáng)](screenshots/tasks-light.png)
![Việc từ cuộc họp (tối)](screenshots/tasks-dark.png)

## Kiểm thử
`app/test/perf/lazy_lists_test.dart` thêm bài `Việc từ cuộc họp` (commit `test:` đi trước, đỏ trên mã cũ). Toàn bộ test cũ của màn (`meeting_tasks_page_test.dart`, 12 bài) xanh không sửa.

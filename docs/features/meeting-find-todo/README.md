# Tìm trong ghi chú họp + Việc từ cuộc họp

> Nhánh: `feat/meeting-find-todo` · Ngày: 2026-12-04 · PR: xem PR

## Mục tiêu
Từ màn "Họp và ghi chú", người dùng tìm nhanh nội dung ghi chú các cuộc họp (SCR-MEET-FIND) và xem/tick các việc phát sinh từ cuộc họp (SCR-MEET-TODO). Gói WP-10 lát 2.

## Cách hoạt động
- Lối vào: hai nút trên đầu màn Họp và ghi chú (`mk-find`, `mk-tasks`); route `/calendar/meetings/find` và `/calendar/meetings/tasks`.
- Tìm: mọi từ phải khớp (bỏ dấu, không phân biệt hoa/thường) trong tiêu đề hoặc nội dung; mới nhất lên trước; tô sáng từng từ; đoạn trích quanh chỗ khớp. Phạm vi 180 ngày trước, 30 ngày sau.
- Bộ lọc: ngày (7 ngày, 30 ngày, tuần trước), người dự (phải có đủ), thẻ (khớp bất kỳ), chỉ họp lặp. Chip bỏ lọc nhanh; "Tìm gần đây" lưu trong bộ nhớ (tối đa 5, xóa khi đăng xuất).
- Chạm kết quả mở ghi chú `/notes/edit/:id`.
- Việc: nhóm theo cuộc họp hoặc theo hạn (quá hạn, hôm nay, tuần này, sau đó, đã xong); lọc Tất cả/Của tôi; ẩn/hiện việc đã xong; thanh tiến độ. Tick đi qua `tasksProvider.toggleDone` (đẩy trạng thái vào ghi chú qua `applyLinkedTasks`), có snackbar hoàn tác; vai chỉ xem thì báo không được sửa.
- Trạng thái: mặc định, kết quả, rỗng, lọc; việc rỗng và chỉ xem phủ bằng test.
- Dữ liệu: chỉ đọc từ ghi chú/sự kiện cục bộ; không thêm bảng, không đi qua outbox riêng.

## Ảnh chụp
Sáng/tối trong `screenshots/`: `find-default`, `find-results`, `find-empty`, `find-filters`, `find-filtered`, `tasks-by-meeting`, `tasks-by-due`, `tasks-done`.

| Mặc định | Kết quả | Đã lọc |
|---|---|---|
| ![](screenshots/find-default-light.png) | ![](screenshots/find-results-light.png) | ![](screenshots/find-filtered-light.png) |
| ![](screenshots/find-default-dark.png) | ![](screenshots/find-results-dark.png) | ![](screenshots/find-filtered-dark.png) |

| Việc theo cuộc họp | Việc theo hạn | Sheet bộ lọc |
|---|---|---|
| ![](screenshots/tasks-by-meeting-light.png) | ![](screenshots/tasks-by-due-light.png) | ![](screenshots/find-filters-light.png) |
| ![](screenshots/tasks-by-meeting-dark.png) | ![](screenshots/tasks-by-due-dark.png) | ![](screenshots/find-filters-dark.png) |

## Kiểm thử
- `test/data/meeting/meeting_search_test.dart`, `meeting_tasks_test.dart`, `test/data/providers/meeting_find_todo_providers_test.dart`, `test/calendar/meeting_find_page_test.dart`, `meeting_tasks_page_test.dart`, `meeting_find_tasks_entry_test.dart`.
- Ca biên: nhiều từ, bỏ dấu, tiếng Nhật, người dự thiếu, thẻ bất kỳ, tuần trước, nhóm theo hạn, tiến độ, chỉ xem, hoàn tác.

## Ghi chú / việc còn lại
- Chưa chụp trạng thái ngoại tuyến (không có giao diện riêng ở hai màn này).
- "Tìm gần đây" chưa lưu bền.

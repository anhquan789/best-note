# Ghi chú của người khác ở không gian chung không hiện "Thành viên cũ"

> Nhánh `fix/shared-note-author` · 2026-12-28 · Tìm ra khi viết bài kiểm Q382 (`docs/qa/SHARED-WORKSPACE-JOURNEY.md`). Nối tiếp `docs/features/own-note-author` (ghi chú của chính mình). Chữ mới: không có (dùng lại "Chưa đặt tên" của màn Thành viên). Chưa kèm ảnh chụp màn: chỉ đổi dòng tác giả ở mỗi hàng của danh sách ghi chú.

## Lỗi
Ở không gian chung, ghi chú do **một thành viên khác** viết hiện ảnh "?" và chữ **"Thành viên cũ"** trên máy mọi người, dù người đó vẫn đang là thành viên. Nguyên nhân: tác giả được tra ở bảng thành viên **trên máy**, mà thành viên của không gian chung nằm trên máy chủ nên bảng đó không có họ.

## Sửa
- `DriftNotesRepository` nhận thêm `peers`: danh sách thành viên của không gian chung (cùng nguồn với màn Thành viên). Có tên thì hiện tên; thành viên chưa đặt tên hiện "Chưa đặt tên" như màn Thành viên (trước đây hàng này trống); chỉ người không còn trong danh sách mới là "Thành viên cũ".
- Tên được hỏi máy chủ **ngầm** (`workspacePeersProvider`), chỉ khi gặp người viết chưa biết: danh sách ghi chú mở ngay, không chờ mạng; ghi hay kéo về không đọc lại danh sách thành viên. Có tên thì danh sách tự cập nhật.
- Chưa hỏi được (đang tải, mất mạng) thì hàng không hiện tác giả, thay vì đoán là "Thành viên cũ".
- Không gian cá nhân không đổi (không đọc thêm gì).

## Bài kiểm
`app/test/notes/shared_note_author_test.dart` (đỏ trước): thành viên có tên, chưa đặt tên, người đã rời; chữ theo vi/en/ja; mất mạng. Bài đi trọn hành trình hai người (`test/release/shared_workspace_journey_test.dart`, PR riêng) kiểm cả trên màn.

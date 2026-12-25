# Bình luận thật ở không gian chung

> Nhánh: `feat/r4-comments` · Ngày: 2026-12-25 · Q202 (lát L7 của `docs/R4-DESIGN.md`)

## Mục tiêu
Thành viên không gian chung bình luận vào từng đoạn của ghi chú và thấy bình luận của nhau. Dùng lại các màn bình luận đã có.

## Cách hoạt động
- Mỗi bình luận là một tài liệu `workspaces/{wid}/notes/{nid}/comments/{cid}`; bình luận gốc có mã bằng mã luồng.
- Ghi: mỗi việc (tạo, sửa lời, xóa mềm, đã xử lý, gắn lại) là một thao tác `comment` trong outbox, **không gộp** (Rules từ chối một lần ghi trộn hai việc). Ngoại tuyến thì xếp hàng, có mạng thì gửi.
- Đọc: tải khi mở màn bình luận; mất mạng thì dùng bản đã tải gần nhất cộng lời đang chờ gửi.
- Bị máy chủ từ chối (bị hạ xuống người xem, bị đuổi): thao tác nằm ở Trung tâm đồng bộ, hiện nguyên lời đã viết.
- Người xem chỉ đọc. Đoạn bị xóa thì luồng thành "mất neo".
- **Chưa hỗ trợ:** không gian cá nhân và ghi chú đang khóa (màn nói rõ; trích đoạn của ghi chú khóa không rời máy).

## Ảnh chụp
![Danh sách bình luận (sáng)](screenshots/comments-shared-light.png)
![Danh sách bình luận (tối)](screenshots/comments-shared-dark.png)

## Cần chủ dự án
Rules của Q201 phải được deploy trước (`firebase deploy --only firestore:rules --project best-note-cfce7`); chưa deploy thì máy chủ từ chối bình luận sửa.

## Kiểm thử
- `app/test/data/comments/cloud_comments_repository_test.dart`: hai người, ngoại tuyến, bị từ chối, gửi lại, ghi chú khóa, mồ côi.
- `app/test/data/comments/cloud_comments_emulator_test.dart`: hai người với Rules thật trên Emulator.
- `app/test/data/comments/comments_provider_selection_test.dart`, `app/test/comments/comments_cloud_page_test.dart`.

## Việc còn lại
- Không cập nhật trực tiếp khi màn đang mở: thấy lời mới ở lần mở sau.
- Bản đã tải chỉ giữ trong bộ nhớ: mở app lúc mất mạng chỉ thấy lời của mình còn chờ gửi.

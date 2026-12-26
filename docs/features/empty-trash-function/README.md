# Q265: máy chủ dọn thùng rác quá 30 ngày ở không gian chung

Hàm lịch `emptyTrash` (`functions/src/emptyTrash.ts`), chạy 04:30 hằng ngày. App không tự xóa ở không gian chung; không đổi giao diện.

- Xóa hẳn = ghi tombstone giống app (`purged`, bỏ tiêu đề, nội dung, thẻ; tăng revision). Máy khách kéo về và gỡ bản cục bộ; `purgeNoteChildren` dọn bình luận, phiên bản.
- Gỡ liên kết sự kiện của ghi chú đó trong cùng transaction.
- Kiểm lại trong transaction nên ghi chú vừa khôi phục được giữ.
- Đòi cả `trashedAt` và `updatedAt` quá 30 ngày: `trashedAt` có thể do máy khách ghi theo giờ máy, `updatedAt` là giờ máy chủ.
- Bỏ qua không gian cá nhân và không gian đang chờ xóa. Lỗi một ghi chú hoặc một không gian không chặn phần còn lại.

## Giới hạn

Tombstone do app ghi vẫn còn `trashedAt`, nên mỗi lượt đọc lại chúng rồi bỏ qua (tốn lượt đọc, tăng theo số ghi chú đã xóa).

## Chủ dự án triển khai (agent không chạy)

```
firebase deploy --only functions:emptyTrash
```

Cần Blaze và Cloud Scheduler.

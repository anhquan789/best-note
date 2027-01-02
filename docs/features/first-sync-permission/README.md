# Lượt đồng bộ đầu tiên bị Rules từ chối (`DocPermissionDenied`)

> Nhánh: `fix/first-sync-permission` · Ngày: 2026-12-19 · Việc gấp 2 từ chủ dự án

## Hiện tượng
Chạy staging trên iOS Simulator với Firebase thật (`teamnotes-dev`, Rules đã deploy), đăng nhập, tạo ghi chú, bật đồng bộ: console in `[sync] sync error: DocPermissionDenied: DocPermissionDenied`.

## Nguyên nhân (đã chứng minh bằng Emulator, ĐỎ trước khi sửa)
`ensurePersonalWorkspace` gọi `store.get('workspaces/p_<uid>')` để biết đã có không gian chưa. Với người dùng mới tài liệu **chưa tồn tại** nên `isMember(wid)` (`exists(members/<uid>)`) là false và `accountDeleting` là false: Rules từ chối cả GET này (`allow read: isMember || accountDeleting`), hàm chỉ bắt `DocUnavailable`, nên `DocPermissionDenied` làm hỏng cả lượt đồng bộ. **Mọi người dùng mới đều rơi vào ca này ở lần đồng bộ đầu.**

Vì sao test cũ không bắt được: các test Emulator phía Dart dùng `Bearer owner` (Emulator **bỏ qua Rules**), còn test Rules bằng Node chỉ thử "tạo", không thử "đọc không gian chưa có". Giờ `EmulatorDocStore(asUid: ...)` gửi thẻ đăng nhập của người dùng nên Emulator áp dụng Rules như máy thật.

## Sửa (ít nới nhất)
`firebase/firestore.rules`, trong `match /workspaces/{wid}`:
```
allow get: if signedIn() && wid == personalWid(request.auth.uid);
```
Chỉ `get` (không `list`) và chỉ mã `p_<uid>` của chính người đang đăng nhập: không lộ gì (đó là tài liệu của mình, trả "không có"); không gian của người khác, kể cả chưa tồn tại, vẫn bị từ chối.
Đã cân nhắc phương án thay thế: bỏ lần `get` và tạo thẳng rồi coi lỗi là "đã tồn tại". Không chọn vì khi tài liệu đã có, `set` trở thành `update` bị từ chối vì `createdAt` đổi, nên **không phân biệt được** "đã tồn tại" với "bị từ chối thật", che mất lỗi quyền thật. Cho đọc tài liệu của chính mình là an toàn hơn.

## Rà các đường khác của lượt đầu (với Rules thật)
Test Emulator với `asUid` đi hết: chuẩn bị không gian (lần hai không làm gì), đọc `users/<uid>` chưa có, đẩy ghi chú, việc, thẻ, mẫu, sự kiện cả ngày và có giờ, liên kết sự kiện–ghi chú, thư mục, thùng rác, khôi phục, xóa thư mục kèm ghi chú; máy thứ hai kéo về đủ; kéo về trên dữ liệu rỗng. **Sau sửa không còn thao tác nào bị từ chối.** Thao tác bị từ chối thật ở bản lỗi: duy nhất `get workspaces/p_<uid>` (chưa tồn tại).

## Chi tiết kỹ thuật
`DocPermissionDenied` giờ mang `op` và `path` (ví dụ `DocPermissionDenied(get workspaces/p_<uid>)`), hiện ở khung "Chi tiết kỹ thuật" của Trung tâm đồng bộ và console, để lần sau biết đúng thao tác/tài liệu bị từ chối.

## Ảnh
`screenshots/sync-permission-detail-*.png`: Trung tâm đồng bộ với chi tiết lỗi quyền (sáng/tối).

## SAU KHI MERGE: chủ dự án phải deploy lại Rules
Agent không deploy. Lệnh:
```
cd firebase && firebase deploy --only firestore:rules --project teamnotes-dev
```
Cho tới khi deploy, app trên `teamnotes-dev` vẫn lỗi như cũ.

## Đã / chưa kiểm
- **Đã kiểm** trên Emulator (Rules thật): Node 678 ca, Dart Emulator 92+ ca, đều xanh sau sửa; đỏ trước sửa.
- **Chưa kiểm** trên Firestore thật (cần deploy Rules) và trên iOS Simulator.

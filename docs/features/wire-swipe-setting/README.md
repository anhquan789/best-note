# Q77: vuốt dòng ghi chú theo cài đặt cử chỉ

> Nhánh: `feat/wire-swipe-setting` · Ngày: 2026-12-11 · Gói: WP-15 · Màn: `SCR-NOTE-LIST` (danh sách ghi chú), cài đặt ở `SCR-SET-GESTURES`

## Thay đổi
- Dòng ghi chú ở danh sách giờ **vuốt được** theo hai cài đặt "Vuốt trái / Vuốt phải trên ghi chú" của `SCR-SET-GESTURES` (Xóa, Ghim / bỏ ghim, Chuyển thư mục, Giữ nguyên). Mặc định: trái = Xóa, phải = Ghim.
- Hành động thật đi qua `effectiveSwipe(cài đặt, vai trò)` (nối hàm này, gỡ dòng allowlist): người xem/bình luận không có quyền sửa thì Xóa và Chuyển thư mục thành "Giữ nguyên", Ghim vẫn dùng được; cài đặt đã lưu không bị đổi.
- Vuốt dùng đúng logic của bảng thao tác (`note_actions_sheet.dart` tách `_perform`, thêm `runSwipeAction`): cùng thông báo, Xóa có **Hoàn tác**, Chuyển thư mục mở bảng chọn thư mục, Ghim giới hạn 5 như cũ. Dòng không bị gỡ khỏi cây khi vuốt (`Dismissible` với `confirmDismiss` trả `false`), danh sách tự cập nhật.
- Nền khi vuốt dùng token: `danger` (Xóa), `accent` (Ghim), `info` (Chuyển thư mục), chữ/biểu tượng `onColor`.
- Trình đọc màn hình: mỗi dòng có hành động tùy chỉnh trùng tên hành động vuốt (không cần cử chỉ).
- **Sửa lỗi phát hiện khi viết test**: nút Hoàn tác của thông báo xóa dùng `context` của dòng đã bị gỡ nên có thể không chạy; nay dùng `l10n` lấy sẵn trước khi await (sửa luôn cho bảng thao tác).
- Không thêm chuỗi ARB mới (dùng lại `settingsPrefsSwipe*`).

## Kiểm thử (`test/notes/swipe_setting_test.dart`, viết trước)
Mặc định vuốt trái xóa + Hoàn tác khôi phục đúng ghi chú, vuốt phải ghim; đổi cài đặt (trái = ghim, phải = xóa) thì hành động đổi theo; "Giữ nguyên" không làm gì; Chuyển thư mục hỏi thư mục rồi báo tên; commenter/viewer bị khóa Xóa nhưng vẫn Ghim; hành động Semantics đúng tên; 200% + nền tối kéo dở không tràn.

## Ảnh chụp
Màn Ghi chú ngay sau khi vuốt trái (Xóa, thông báo có Hoàn tác), iPhone 17 Pro:
| | Sáng | Tối |
|---|---|---|
| vi | ![vi sáng](screenshots/swipe-vi-light.png) | ![vi tối](screenshots/swipe-vi-dark.png) |
| ja | ![ja sáng](screenshots/swipe-ja-light.png) | ![ja tối](screenshots/swipe-ja-dark.png) |

## Giới hạn
Dữ liệu giả khi chạy debug không lưu việc xóa nên dòng vẫn hiện sau khi vuốt (bản thật dùng Drift thì dòng biến mất; test xác nhận). Ảnh chụp tĩnh không bắt được nền màu giữa lúc đang kéo. Chưa có rung/âm thanh khi vuốt (cài đặt phản hồi chưa nối). Chỉ hỗ trợ bố cục trái-sang-phải.

# Bấm "Chia sẻ" hai lần chỉ mở một hộp chia sẻ (Q392)

> Nhánh `fix/export-share-once` · 2026-12-28 · Tìm ra khi viết bài kiểm Q392 (bấm hai lần). Chữ mới: không có. Không có ảnh chụp màn: không đổi giao diện.

## Lỗi
Ở màn "Xuất dữ liệu", khi tệp đã tạo xong, bấm **Chia sẻ** hai lần liền (máy chậm, hộp chia sẻ của hệ điều hành chưa kịp hiện) gọi chia sẻ hai lần: hai hộp chia sẻ nối nhau (hoặc lần hai lỗi ở hệ điều hành không cho mở hộp thứ hai). Cùng lỗi ở màn xuất một ghi chú và nút **Gửi** liên kết (mời, ghi chú, sự kiện).

## Sửa
`_share` có cờ `_sharing`: đang chờ hộp chia sẻ đóng thì lần bấm thêm bị bỏ qua. Cờ hạ trong `finally` nên lỗi cũng không làm nút kẹt.

`NoteExportPage._share` và `SendButton` chắn cùng cách. Nút hỏi xin vào không gian đã có chắn sẵn.

## Chưa làm
Nút **Tạo tệp xuất** đã có chắn riêng (đổi sang trạng thái "đang chạy" ngay lần bấm đầu); không đổi. Các nút khác kiểm trong bài Q392 (`test/release/double_tap_test.dart`, PR riêng).

## Bài kiểm
`app/test/settings_prefs/export_page_test.dart`: bấm Chia sẻ hai lần khi hộp chia sẻ còn mở thì chỉ mở một hộp, chia sẻ một lần (đỏ trước). `real_share_port_test.dart` và `note_export_lock_pages_test.dart`: cùng tình huống ở nút Gửi và màn xuất ghi chú, và đóng bảng rồi thì gửi lại được (đỏ trước).

# Danh sách ghi chú: giữ nút "+" để chọn mẫu, kèm chú thích lần đầu

> Nhánh: `feat/notes-fab-hold-hint` · Ngày: 2026-12-13 · PR: Q130 · Gói: WP-19 · Màn: `SCR-NOTE-LIST` (prototype `screens/03-notes/note-list.html`), mục #4 của `docs/features/parity-audit-1/README.md`

## Mục tiêu
Prototype: giữ nút "+" mở chọn mẫu và có chú thích nổi "Giữ để chọn mẫu". App chưa có thao tác giữ (Tech Lead đã kiểm ở BACKLOG), nên task gồm cả chức năng lẫn chú thích.

## Thay đổi
- **Giữ nút "+"** (`_Fab`, khóa `notes-fab`) mở `SCR-NOTE-TEMPLATES` (`/notes/templates`, màn mẫu sẵn có). **Chạm vẫn như cũ** (mở `/notes/new`), không đổi hành vi chạm. Semantics: hành động giữ với gợi ý "Chọn mẫu" (`onLongPressHint`).
- **Chú thích nổi** "Giữ để chọn mẫu" (`fab-hint`) ngay trên nút, cùng bên với nút theo tay thuận, kèm nút đóng 44dp (`fab-hint-close`, nhãn "Đóng gợi ý"). Chỉ hiện khi người dùng sửa được và đã có dữ liệu; tắt khi bấm đóng hoặc khi giữ nút.
- Cờ `notes_fab_hint_seen` (`defNotesFabHintSeen`, phạm vi thiết bị, lưu trên máy, như gợi ý kéo-để-tạo ở lịch tuần) và nhãn nhật ký `settingsMoreLabelNotesFabHint`.
- ARB vi/en/ja: `notesFabHint`, `notesFabHintClose`, `notesFabPickTemplate`. Dùng token sẵn có.
- Quyết định: prototype dùng "chạm = tạo ghi chú trống ngay", app giữ "chạm = màn bắt đầu" (có ô "Trống" và mẫu); đổi hành vi chạm là việc khác, không làm ở đây. Prototype chú thích tự ẩn sau 3,2 giây; app giữ cho tới khi đóng hoặc giữ nút (lần đầu thôi) để người dùng chậm vẫn đọc được.

## Ảnh chụp
Dựng bằng widget test ở 402×874 (chưa dùng simulator iPhone 17 Pro).

| Ảnh | Sáng | Tối |
|---|---|---|
| Lần đầu: có chú thích | ![](screenshots/notes-fab-hint-light.png) | ![](screenshots/notes-fab-hint-dark.png) |
| Sau khi đóng | ![](screenshots/notes-fab-after-close-light.png) | |

## Kiểm thử
`app/test/notes/notes_fab_hold_hint_test.dart` (8 ca): lần đầu hiện; đóng thì tắt, nhớ và không hiện lại khi dựng lại; giữ nút mở màn mẫu và tắt chú thích; chạm vẫn mở màn bắt đầu; đã xem hoặc là người xem thì không hiện (và không bị đánh dấu); tay trái; Semantics có hành động giữ, nhãn đóng, vi/en/ja; vùng chạm ≥ 44 và chữ 200% không tràn. Các test ghi chú, cài đặt xanh.

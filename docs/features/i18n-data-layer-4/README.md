# Q61 lát 4: nhãn vai trò, "Khóa lại sau" và xung đột vai trò chuyển sang ARB

> Nhánh: `feat/i18n-data-layer-4` · Ngày: 2026-12-11 · PR: xem PR của nhánh này

Lát 4 của Q61 (sau #251, #253, #255): đưa chữ hiển thị còn nằm trong mô hình/tầng dữ liệu ra ARB vi/en/ja.

## Vấn đề trước đó
Ba chỗ vẫn hiện tiếng Việt ở en/ja:
- Màn **Khóa ghi chú**: các lựa chọn "Khóa lại sau" (`Ngay`, `1 phút`, `5 phút`) là `label` trong `enum NoteRelock` ở `data/security/note_lock.dart`.
- **Nhãn vai trò** (`Chủ sở hữu`, `Quản trị viên`, …) là `label`/`description`/`abilities` trong extension của `WorkspaceRole` ở `core/models`; thông báo, huy hiệu ở Thành viên, Thao tác ngoại tuyến và Chi tiết thành viên dùng thẳng các chuỗi này.
- `MemberException.conflict` ghép tên vai trò tiếng Việt vào thông báo.

## Thay đổi
- `NoteRelock` chỉ giữ `duration`; nhãn qua `noteRelockLabel(r)` (khóa `lockRelockImmediately/OneMinute/FiveMinutes`).
- `WorkspaceRole` chỉ còn `enum`; nhãn dùng `context.l10n.roleName(...)` đã có.
- `MemberException.conflict` dựng câu từ ARB `vi`; `errMsg` nhận ra tên vai trò trong câu và dịch lại theo ngôn ngữ hiện hành.
- Bảo vệ: quét chuỗi cứng mở rộng sang `workspace_role.dart`, `note_lock.dart`, `members_repository.dart`.

## Kiểm thử (`test/l10n/roles_relock_l10n_test.dart`)
- Nhãn khóa lại vi/en/ja đủ cho mọi lựa chọn.
- Thông báo xung đột vai trò: vi giữ nguyên, en/ja dịch cả tên vai trò.
- Màn Khóa ghi chú ở ja và en không còn `Ngay`, `1 phút`.

## Ảnh chụp
Tiếng Nhật, iPhone 17 Pro, màn Khóa ghi chú khi đã bật khóa:
![Khóa ghi chú (ja, sáng)](screenshots/note-lock-ja-light.png)
![Khóa ghi chú (ja, tối)](screenshots/note-lock-ja-dark.png)

## Còn lại của Q61
`calendar_labels`, `workspace_rules`, `tasks_providers`, `json_export` (lỗi nhập cho người dùng), `noteTimeText` sang giá trị có kiểu, nhãn `PermRow` ở `workspace_policy.dart`; mở rộng quét sang `lib/data/**`, `lib/core/**`.

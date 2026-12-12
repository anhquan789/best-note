# Q61 lát 8: lý do xác thực có kiểu, bỏ chuỗi Việt chết ở khóa, đính kèm, ma trận quyền

> Nhánh: `feat/i18n-data-layer-8` · Ngày: 2026-12-10 · PR: xem PR của nhánh này

Lát 8 của Q61 (sau #251, #253, #255, #257, #259, #261, #263).

## Vấn đề trước đó
- `AppLockService.authenticate(String reason)` nhận câu Việt cứng ("Mở khóa Ghi chú Team", "Bật khóa ứng dụng"…) từ `app_lock.dart` và `note_lock_providers.dart`. Khi nối `local_auth` thật, hộp thoại sinh trắc học của hệ điều hành sẽ hiện tiếng Việt ở en/ja.
- Còn các chuỗi Việt không dùng nữa nhưng nằm ở tầng dữ liệu: `LockTimeout.label`, `attachmentMessage` (giao diện đã dùng `attachmentProblemText`), `PermRow.label/note` (giao diện đã dùng `permLabel/permNote`).

## Thay đổi
- `enum AuthReason { unlockApp, enableLock, disableLock, openNote }`; dịch vụ xác thực nhận giá trị có kiểu, chữ lấy bằng `AppLocalizations.authReasonText` (4 khóa `authReason*`, vi/en/ja). Dịch vụ giả ghi lại `reasons` để test.
- Bỏ `LockTimeout.label`, `attachmentMessage`, `PermRow.label`; `PermRow.note` thành `hasNote`, chữ ở ARB.
- Giao diện không đổi; ảnh chụp xác nhận ma trận quyền không bị hồi quy.

## Kiểm thử
`test/l10n/auth_reason_l10n_test.dart`: lý do gửi đúng cho khóa ứng dụng và khóa ghi chú; chữ vi/en/ja; quét chuỗi có dấu ở `app_lock.dart`, `note_lock_providers.dart`, `workspace_policy.dart`. Hai test chỉ khẳng định nhãn tiếng Việt của dữ liệu đã bỏ (`LockTimeout.label`, `attachmentMessage`) được sửa/bỏ.

## Ảnh chụp
Tiếng Nhật, iPhone 17 Pro, màn Vai trò và quyền (Quản trị viên, dòng có điều kiện mở ra):
![Ma trận quyền (ja, sáng)](screenshots/roles-matrix-ja-light.png)
![Ma trận quyền (ja, tối)](screenshots/roles-matrix-ja-dark.png)

## Còn lại của Q61
`calendar_labels`, `json_export`, mở rộng quét sang `lib/data/**` và `lib/core/**` (phần còn lại là bộ phân tích câu và định dạng xuất, thuộc Q62/Q64 hoặc ngoại lệ có lý do).

# Lỗi đồng bộ ở bản release không lộ uid (Q166)

> Nhánh: `fix/sync-error-log-release` · Ngày: 2026-12-21 · Ghi chú review #489

## Vấn đề
`debugPrint('[sync] sync error: …')` và `[initFirebase] …` vẫn in ở bản release (`debugPrint` không tắt ở release), còn thông điệp lỗi Firestore có thể chứa đường dẫn tài liệu có uid (ví dụ `workspaces/p_<uid>`). Khung "Chi tiết kỹ thuật" cũng hiện chuỗi đó.

## Sửa
- `describeSyncError(e, {redact})`: `redact` mặc định bằng `kReleaseMode`. Khi bật, mã dài ≥ 20 ký tự có chữ số (uid, UUID, mã tài liệu) và email thành `…` (giữ `p_`); giữ kiểu lỗi, thao tác và tên bộ sưu tập, ví dụ `DocPermissionDenied: DocPermissionDenied(get workspaces/p_…)`. Tên kiểu lỗi dài không có chữ số nên không bị cắt.
- `syncErrorLogLine(e)`: trả `null` ở release (không in console); debug/profile in nguyên văn để người chạy `flutter run` thấy nguyên nhân.
- `bootstrap.dart`: log `[initFirebase]` chỉ ở không-release, in nguyên văn; chuỗi hiện lên giao diện đi qua `describeSyncError` nên cũng bị cắt ở release.
- `docs/SYNC-DESIGN.md` §4: thêm dòng về dữ liệu kỹ thuật hiển thị cho chủ dự án để dùng khi chốt chính sách riêng tư.

## Giao diện
Không đổi, chỉ nội dung chuỗi trong khung chi tiết ở release. Không ảnh (nhánh `fix/`).

## Kiểm thử
`test/data/sync/sync_error_privacy_test.dart` (đỏ trước khi sửa): release không còn uid/đường dẫn đầy đủ/email, debug giữ nguyên, release không in. Chưa kiểm trên bản release thật.

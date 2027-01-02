# Rules và độ dài chuỗi Unicode (Q167)

> Nhánh: `test/rules-unicode-size` · Ngày: 2026-12-21 · Điểm chưa kiểm ghi ở SYNC-DESIGN

## Câu hỏi
`validName` trong `firestore.rules` dùng `n.size() <= 80`. Dart cắt tên bằng `clean.runes.take(80)` (code point). Hai cách đếm có khớp với tiếng Việt có dấu, kana, emoji và chữ Hán ngoài BMP không?

## Đo trên Emulator
`size()` của Rules đếm theo **đơn vị UTF-16**: ký tự BMP (chữ Việt dựng sẵn, kana) = 1; emoji và chữ Hán ngoài BMP (cặp thay thế) = 2. Đo: 80 ký tự `ệ`/`あ` qua, 81 bị chặn; 40 emoji (80 đơn vị) qua, 41 bị chặn; **80 emoji (160 đơn vị) bị chặn**.

## Kết luận: lệch, đã sửa phía Dart
Dart cắt theo code point nên tên dài toàn emoji hoặc chữ Hán ngoài BMP (41–80 ký tự) được cắt còn tới 160 đơn vị rồi bị Rules từ chối: `ensurePersonalWorkspace` ném `DocPermissionDenied` và lượt đồng bộ đầu của người dùng đó lỗi. Rules không đếm được code point, nên **Rules giữ nguyên, sửa Dart**: `truncateUtf16(s, max)` cắt còn tối đa 80 đơn vị UTF-16 và không để nửa cặp thay thế ở cuối (chuỗi lẻ đơn vị cho ra 79). `permissions.json` ghi thêm `nameLengthUnit: "utf16"`.
**Không đổi Rules, không cần deploy lại Rules.**

## Phạm vi khác
Rules không giới hạn độ dài tiêu đề ghi chú/sự kiện/việc (chỉ `is string`); giới hạn 1 MiB của tài liệu do Firestore ép ở máy chủ. Không có điểm lệch Dart/Rules ở đó nên không thêm kiểm tra.

## Kiểm thử
- `firebase/rules-tests/personal-workspace-unicode.test.mjs`: biên 80/81 đơn vị UTF-16 cho bốn loại chuỗi, và ca 80 emoji bị chặn.
- `emulator_rules_first_sync_test.dart`: tên 120 emoji/chữ Hán/kana/chữ Việt qua Rules thật (đỏ trước khi sửa).
- `personal_workspace_matrix_test.dart` (`test(fix)`): cắt theo đơn vị UTF-16, không chẻ cặp thay thế.
- Không đổi giao diện, không ảnh (nhánh `test/`).

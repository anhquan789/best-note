# Q85: màn tạo ghi chú mới đọc cài đặt Ghi chú

> Nhánh: `feat/wire-notes-prefs` · Ngày: 2026-12-11 · Gói: WP-15 · Màn: `SCR-SET-NOTES` (cài đặt), `SCR-NOTE-NEW` (nơi áp dụng; prototype `03-notes/note-new.html`)

## Quyết định về phạm vi (backlog ghi "kiểu hiển thị, sắp xếp mặc định")
`SCR-SET-NOTES` thật sự có các tùy chọn của **trình soạn thảo** (cỡ chữ, giãn dòng, tự thành checklist, chính tả, mở lại ghi chú sửa dở) và **thư mục mặc định cho ghi chú mới**; không có "kiểu hiển thị" hay "sắp xếp mặc định" (hai thứ này chưa tồn tại ở cài đặt nào). Theo playbook, chọn phương án an toàn theo tài liệu: nối `notesPrefsProvider` vào nơi **luồng Ghi chú thật sự dùng được ngay**: màn tạo ghi chú mới (mở từ nút + ở danh sách) chọn sẵn thư mục mặc định. Các tùy chọn của trình soạn thảo để nối riêng khi làm editor (xem Giới hạn).

## Thay đổi
- `NewNotePage` đọc `notesPrefsProvider`: thư mục mặc định được chọn sẵn ở "Lưu vào", và truyền sang trình soạn thảo cho cả ghi chú trống, checklist và mẫu. Gỡ dòng allowlist `notesPrefsProvider`.
- Người dùng chọn lại (kể cả "Không thư mục") thì lựa chọn của họ thắng. Thư mục mặc định đã bị xóa thì coi như không có. Đổi cài đặt (hoặc "Đặt lại") khi màn đang mở và người dùng chưa tự chọn thì áp dụng ngay.
- Không thêm chuỗi ARB mới.

## Kiểm thử (`test/note_new/new_note_default_folder_test.dart`, viết trước)
Chưa đặt: "Không thư mục" được chọn, không có tham số folder; đặt: được chọn sẵn (Semantics `selected`) và truyền `folder=f3`; tự chọn thư mục khác hoặc "Không thư mục" thì thắng mặc định; mặc định đã xóa thì không dùng; đổi và đặt lại cài đặt khi màn đang mở; checklist cũng mang thư mục; 200% nền tối không tràn.

## Ảnh chụp
Màn Ghi chú mới với thư mục mặc định "Khách hàng" đặt ở Cài đặt › Ghi chú, iPhone 17 Pro:
| | Sáng | Tối |
|---|---|---|
| vi | ![vi sáng](screenshots/newnote-vi-light.png) | ![vi tối](screenshots/newnote-vi-dark.png) |
| ja | ![ja sáng](screenshots/newnote-ja-light.png) | ![ja tối](screenshots/newnote-ja-dark.png) |

## Giới hạn
- Cỡ chữ, giãn dòng, tự thành checklist, chính tả, mở lại ghi chú sửa dở vẫn chỉ có ở màn Cài đặt (xem trước); trình soạn thảo chưa đọc chúng.
- Cài đặt này thuộc phạm vi tài khoản nhưng kho cài đặt hiện chưa phân biệt từng tài khoản/không gian (chưa có Firebase Auth), nên chưa có kiểm thử "không gian riêng không ảnh hưởng nhau".

# Q90: mở lại ghi chú đang sửa dở khi mở app

> Nhánh: `feat/editor-open-last` · Ngày: 2026-12-11 · Gói: WP-15/WP-02 · Màn: `SCR-SET-NOTES` (công tắc "Mở lại ghi chú đang sửa dở") → trình soạn thảo (nơi mở thẳng tới)

## Thay đổi
- **Ghi nhớ**: trình soạn thảo ghi lại mã ghi chú người dùng sửa gần nhất (`lastEditedNoteProvider`, khóa `pref.lastEditedNote` trong kho tùy chọn trên máy; chỉ lưu mã, không lưu nội dung, không vào nhật ký cài đặt). Ghi ngay lần sửa đầu của mỗi lần mở màn (gõ chữ hoặc đổi tiêu đề); chỉ mở xem thì không ghi.
- **Mở lại**: mới `OpenLastHost` (`core/widgets/open_last.dart`) bọc khung điều hướng chính (nên chỉ có sau khi đã đăng nhập và chọn không gian). Đúng **một lần mỗi lần mở app**: khi `NotesPrefs.openLast` đang bật và ghi chú sửa gần nhất **còn trong danh sách** (chưa xóa, chưa vào thùng rác) thì mở thẳng ghi chú đó; không thì ở yên danh sách. Bật công tắc sau khi đã vào app thì không nhảy. Không đọc được danh sách thì ở yên.
- Không thêm chuỗi ARB.

## Kiểm thử (`test/notes/open_last_test.dart`, viết trước)
Ghi nhớ/đọc lại/xóa mã ghi chú sửa gần nhất; bật + ghi chú còn tồn tại thì mở thẳng; tắt thì không nhảy; ghi chú không còn trong danh sách (đã xóa/vào thùng rác) hoặc chưa từng sửa ghi chú nào thì về danh sách; chỉ một lần mỗi lần mở app; chưa đăng nhập thì ứng dụng thật dừng ở màn chào; đã đăng nhập thì vào Ghi chú là mở thẳng `/notes/edit/<mã>`; trình soạn thảo chỉ ghi nhớ sau khi sửa chữ.

## Ảnh chụp
Mở app (đã mở khóa) với công tắc bật và ghi chú "顧客インタビューまとめ" sửa dở, iPhone 17 Pro, vào thẳng trình soạn thảo:
| | Sáng | Tối |
|---|---|---|
| vi | ![vi sáng](screenshots/open-last-vi-light.png) | ![vi tối](screenshots/open-last-vi-dark.png) |
| ja | ![ja sáng](screenshots/open-last-ja-light.png) | ![ja tối](screenshots/open-last-ja-dark.png) |

## Giới hạn
- Chưa có phục hồi phiên đăng nhập (chờ Firebase Auth) nên "mở app" hiện là lần vào khung điều hướng đầu tiên sau đăng nhập trong một lần chạy.
- Ghi chú khóa vẫn đi qua màn khóa của trình soạn thảo như thường (không bỏ qua khóa).
- Trình soạn thảo mở bằng `push` nên nút Quay lại về danh sách Ghi chú.

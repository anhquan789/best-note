# DB cục bộ tách theo người dùng

> Nhánh: `feat/db-per-user` · Ngày: 2026-12-16 · PR: (xem PR) · Lát 0 của `docs/SYNC-DESIGN.md` §6 (quyết định 8 đã chốt)

## Mục tiêu
Hai người dùng đăng nhập lần lượt trên cùng một máy **không bao giờ thấy dữ liệu của nhau**. Đây là điều kiện bắt buộc trước khi bật đồng bộ.

## Cách hoạt động
- `appDatabaseProvider` theo dõi `currentUserIdProvider`: chưa đăng nhập = `local`, đã đăng nhập = `uid` Firebase. Đổi người dùng thì mở DB khác (mọi repository dựng lại theo) và **đóng DB cũ**.
- Tên tệp SQLite: `databaseFileNameFor(uid)`. Phiên cục bộ giữ `best_note.sqlite` (không mất dữ liệu đang có). Mỗi uid một tệp `best_note_<uid>.sqlite`; ký tự ngoài `a-z0-9` mã hóa `_xxxx` nên uid lạ không thoát được thư mục dữ liệu và không bao giờ trùng tên (kể cả hoa/thường).
- `appDatabaseOpenerProvider` là điểm thay thế để test kiểm việc mở theo uid mà không chạm đĩa; debug/test vẫn dùng DB trong bộ nhớ.
- Không có giao diện mới. Ảnh dưới là màn Ghi chú của tài khoản mới đăng ký: trống, không kế thừa dữ liệu của phiên trước.
- Dữ liệu/đồng bộ: không đổi outbox; mỗi người có outbox riêng trong DB riêng.

## Ảnh chụp
![Tài khoản mới, ghi chú trống (sáng)](screenshots/new-account-notes-light.png)
![Tài khoản mới, ghi chú trống (tối)](screenshots/new-account-notes-dark.png)

## Kiểm thử
- File test chính: `app/test/data/providers/db_per_user_test.dart`
- Ca biên đã phủ: tên tệp cho `local`/rỗng/uid thường/uid chứa `../`/`/`/`_`/chỉ khác hoa-thường; A rồi B (và đăng xuất về local) không thấy dữ liệu nhau; DB cũ bị đóng khi đổi người dùng; cùng uid không mở lại; debug/test dùng bộ nhớ.

## Ghi chú / việc còn lại
- **Chưa kiểm:** mở tệp SQLite thật theo uid trên thiết bị (`openAppDatabase` bị loại khỏi độ phủ vì chỉ chạy ở release); chưa có bản di cư dữ liệu `local` sang tài khoản khi đăng nhập lần đầu (dữ liệu cục bộ giữ nguyên ở tệp `local`, hiển thị lại khi đăng xuất). Quyết định hành vi này thuộc lát đồng bộ sau.
- Tệp DB của người đã đăng xuất vẫn nằm trên máy (cần cho đăng nhập lại ngoại tuyến); xóa khi xóa tài khoản thuộc R7.

# Chữ đang gõ có còn sau khi app bị ngắt (Q403)

## Khoảng thời gian có thể mất chữ
- Trình soạn thảo và ghi chú nhanh tự lưu 600 ms sau phím cuối. Khi bàn phím đang ghép chữ thì hoãn tối đa 3 giây
  (`autosaveDelay`, `composeMaxDefer` trong `editor_providers.dart`; mốc 3 giây đọc từ mã, chưa đo trên máy).
- App xuống nền (màn chính, app khác, đa nhiệm) thì ghi ngay.
- Vì vậy chỉ mất khi app bị giết **khi đang ở trước mặt** (force-stop, tắt máy, sập) trong khoảng đó sau phím cuối.

## Android Emulator (Pixel 7a), bản release `main_prod`, chế độ chỉ máy này
Chạy ngày 2027-01-02. APK build từ nhánh Q409 (`fix/new-note-title-focus`; khác staging ở con trỏ tiêu đề, không ở việc lưu).
"Ngay" nghĩa là lệnh ngắt chạy liền sau lệnh gõ trong cùng một `adb shell`.

| Ghi chú | Cách ngắt | Kết quả |
|---|---|---|
| Mới, chưa có tên (gõ vào thân) | Về màn chính ngay | Còn, 1 bản |
| nt | Về màn chính ngay rồi `am kill` | Còn, 1 bản |
| nt | Mở app khác ngay | Còn, 1 bản |
| nt | Xoay ngang ngay, xoay lại, về màn chính, `am kill` | Còn, 1 bản |
| nt | Vào đa nhiệm ngay rồi vuốt bỏ | Còn, 1 bản |
| nt | `force-stop` sau 1 giây | Còn, 1 bản |
| nt | Khởi động lại máy ảo sau 1 giây | Còn, 1 bản |
| nt | `force-stop` ngay | **Mất** (trong khoảng 600 ms) |
| nt | Khởi động lại máy ảo ngay | **Mất** (trong khoảng 600 ms) |
| Có bảng (gõ vào ô) | Về màn chính ngay rồi `am kill` | Còn |
| Ghi chú nhanh (chưa bấm Lưu) | Về màn chính ngay rồi `am kill` | Còn trong ô ghi chú nhanh |

Không gặp bản trùng hay hộp báo xung đột.

Chưa kiểm: chữ trên màn hình ngay sau khi xoay mà không tắt app; gõ bằng bàn phím có ghép chữ (`adb input text` không ghép).

## iOS Simulator
Chưa chạy. Lưu ý khi chạy: bản debug `main_prod` dùng dữ liệu giả (`realDataFor`), tắt app là mất, còn `dev`/`staging`
bắt đăng nhập thật; cần bản build thử có dữ liệu thật mà không đăng nhập.

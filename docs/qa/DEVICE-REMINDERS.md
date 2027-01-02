# Lời nhắc trên máy ảo iOS và Android (Q374)

Ngày 2026-12-28. iOS Simulator (iPhone 17 Pro, máy ảo tạo riêng rồi xóa) và Android Emulator (Pixel 7a, Android 13, `-read-only`). Bản `staging` build debug, dữ liệu giả, không đăng nhập, không nối Firebase.
Bài thử: `app/integration_test/reminders_test.dart`; script: `app/scripts/device_reminders.sh`.

## Kết quả

| Việc kiểm | iOS | Android | Ghi chú |
|---|---|---|---|
| Đặt nhắc cho việc và sự kiện → thông báo hiện, đúng tiêu đề | Đạt | Đạt, **muộn khoảng 1,5 đến 2,5 phút** | Thông báo chỉ có tiêu đề (chủ ý). Độ muộn xem mục dưới. |
| Đánh dấu xong, xóa, dời sang ngày khác → nhắc cũ không hiện | Đạt | Đạt | Cả việc và sự kiện; danh sách đang chờ của hệ điều hành cập nhật ngay. |
| Bấm thông báo (app đã tắt) mở đúng mục | Đạt (sự kiện; việc → màn "Ngày" của ngày hạn) | Đạt (sự kiện → chi tiết; việc → màn "Ngày") | Q404: việc đã dời 5 ngày sau khi thông báo hiện; màn mở ngày mới (2027-01-04) và thấy tên việc. |
| Bấm thông báo của việc khi app chạy nền | Đạt | Đạt | Mở màn "Ngày", thấy tên việc (Q404). |
| Tắt app rồi vẫn nhắc | Đạt | Đạt | Android tắt bằng `am kill` (như bị hệ điều hành dọn). |
| Khởi động lại máy ảo Android | — | Đạt | Nhắc hiện mà không mở app. |
| Đổi múi giờ (Asia/Ho_Chi_Minh → Asia/Tokyo), việc chỉ có ngày | Đạt | Đạt | Giờ nhắc dời về 9:00 múi giờ mới khi mở app. |
| Từ chối quyền → app nói rõ | Đạt | Đạt | Cài đặt > Thông báo hiện "tắt trên máy này" và lối mở lại. |

## Giờ yên lặng (Q407, 31/12/2026)

Giờ yên lặng mặc định 22:00–07:00, thử đúng trong khoảng đó.

| Việc kiểm | iOS | Android | Ghi chú |
|---|---|---|---|
| Nhắc trong giờ yên lặng đến đúng giờ đã đặt, app đã đóng | Đạt (đặt 6:28, hiện 6:28) | Đạt (đặt 1:42, hiện 1:45 vì báo thức không chính xác) | iOS: bản debug, `integration_test` bước `later`. Android: bản release. |
| Không tiếng, không rung | **Chưa kiểm được** trên Simulator; bài test giữ `presentSound: false` | Đạt: kênh `reminders_silent`, `sound=null`, `vibrate=null` | |

## Lỗi tìm ra

- Android: biểu tượng nhỏ của thông báo hiện thành vòng tròn rỗng vì dùng biểu tượng launcher. Sửa ở PR riêng ([#827](https://github.com/anhquan789/best-note/pull/827)).

## Nên biết

- **Android nhắc muộn**: app dùng báo thức không chính xác (`inexactAllowWhileIdle`, để khỏi xin quyền riêng). Đo được thông báo đã có sau giờ đích 96, 118 và 138 giây. Máy thật ở chế độ tiết kiệm pin có thể muộn hơn. Nếu cần đúng phút thì phải xin quyền báo thức chính xác: quyết định sản phẩm.
- **Đổi múi giờ khi app đang tắt** (suy từ mã, chưa thử): lịch đã đặt giữ nguyên thời điểm UTC cho tới khi mở lại app.
- **Buộc dừng trong Cài đặt Android** (chưa thử): theo cách Android hoạt động thì báo thức bị hủy cho tới khi mở lại app.

## Chỉ máy thật mới kiểm được (chưa kiểm)

- Âm báo, rung, chế độ Tập trung / Không làm phiền.
- Doze và trình tiết kiệm pin của từng hãng (Xiaomi, Oppo, Samsung…): tắt app và khởi động lại có còn nhắc không.
- Độ muộn thực tế khi máy nằm yên lâu, tắt màn hình.
- Hiển thị trên đồng hồ và màn hình khóa có ẩn nội dung.

## Cách chạy lại

Trong `app/`, với máy ảo đã bật:

```sh
scripts/device_reminders.sh android emulator-5554 build
scripts/device_reminders.sh android emulator-5554 install
scripts/device_reminders.sh android emulator-5554 grant      # iOS: chạy bước `ask` rồi bấm Allow
scripts/device_reminders.sh android emulator-5554 fire       # đặt, xong/xóa/dời, chờ thông báo
scripts/device_reminders.sh android emulator-5554 tapped     # rồi tự bấm thông báo, sau đó `report tapped`
```

- Việc dời ngày (Q402): `later`, `kill`, chờ thông báo hiện, `move`, `tapped`, bấm thông báo, `report tapped`.
- App chạy nền: `later`, chạy `wait` ở một cửa sổ khác, về màn chính, bấm thông báo khi nó hiện.

- Bị từ chối quyền: `install`, `ask` (bấm "Don't allow"), rồi `denied`.
- Tắt app / khởi động lại: `later`, `kill`, (Android: `adb reboot`), chờ tới giờ in ở dòng `GIỜ` (giây Unix).
- Đổi múi giờ: `tz`; Android `adb shell cmd alarm set-timezone Asia/Tokyo` rồi `tz` lần nữa; iOS mở app với `SIMCTL_CHILD_TZ=Asia/Tokyo`.

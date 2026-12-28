# Luồng tệp trên máy ảo (Q369)

Chạy ngày 2026-12-28, bản `staging` debug, dữ liệu giả, không nối Firebase, không đăng nhập.
iOS 26.5 Simulator (iPhone 17 Pro); Android 13 Emulator (arm64, ảnh Pixel 7a).

## Cách chạy lại

Dùng máy ảo **dành riêng** để thử: script gỡ app nhiều lần nên dữ liệu bản staging trên máy đó mất. Từ thư mục `app/`:

```bash
scripts/device_file_flows.sh ios <UDID simulator đã boot>
scripts/device_file_flows.sh android emulator-5554
```

Bài thử: `app/integration_test/file_flows_test.dart` (mỗi lần mở app chạy một bước). Bài này không chạy trong CI.

## Kết quả

| Luồng | iOS | Android |
|---|---|---|
| Đính kèm: chép tệp vào kho của app | đạt | đạt |
| Xuất (có cả JSON) rồi đưa tệp cho app nhận | đạt | đạt |
| Nhập tệp vừa xuất vào bản cài sạch: ghi chú, thư mục, thẻ, sự kiện, việc khớp | đạt | đạt |
| Cài đè: đường dẫn thư mục app | **đổi** | không đổi |
| Cài đè: dữ liệu còn đủ, tệp đính kèm mở được | đạt (đường dẫn đã lưu cũ đi, tìm lại theo tên tệp) | đạt |
| Dọn tệp tạm: thư mục xuất sót bị xóa, bản chép chia sẻ mới dưới 1 giờ được giữ | đạt | đạt |
| Tệp DB hỏng (3 trang giữa): vào màn cứu dữ liệu, không mở màn trống | đạt | đạt |
| Lưu phần còn đọc được, đọc lại bằng bộ nhập (302/302 ghi chú) | đạt | đạt |
| Bắt đầu lại: giữ bản sao, DB mới ghi và đọc được | đạt | đạt |

Không tìm ra lỗi phải sửa trong các luồng trên.

Đúng như màn Xuất đã nói: tệp xuất **không** chứa bình luận và tệp đính kèm, nên nhập lại vào bản cài sạch không có tệp đính kèm.

Lần cứu dữ liệu này đọc lại được đủ 302 ghi chú; chỗ bị làm hỏng khác đi thì có thể mất một phần.

## Chỉ máy thật mới kiểm được

- Cửa sổ chọn tệp/ảnh và bảng chia sẻ của hệ điều hành: ở đây thay bằng tệp thật do bài thử đưa vào và một "app nhận" giả, vì không bấm được bằng máy. Chưa kiểm: chọn tệp từ iCloud Drive hay Google Drive, quyền truy cập ảnh, app nhận đọc tệp chậm.
- Cập nhật qua TestFlight/Play (ở đây là cài đè bản debug cùng mã).
- Hết chỗ thật của thiết bị, hệ điều hành tự dọn thư mục tạm khi thiếu chỗ, sao lưu/khôi phục iCloud hay Google.
- Android đời khác 13, máy của các hãng.

## Ghi nhận thêm

Tên tệp xuất từng lấy ngày theo giờ UTC, nên ở Việt Nam xuất trước 7 giờ sáng thì tên mang ngày hôm trước. Đã sửa: lấy ngày theo múi giờ của người dùng (`export_local_date_test.dart`).

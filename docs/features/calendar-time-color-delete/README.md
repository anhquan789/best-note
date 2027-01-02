# Lịch: chọn giờ 15 phút, chọn màu, xóa theo phạm vi, lịch khi ngoại tuyến

> Nhánh: `feat/calendar-time-color-delete` · Ngày: 2026-12-04 · PR: xem PR trên GitHub · Gói: WP-08
> Mã màn hình: `SCR-CAL-TIME`, `SCR-CAL-COLOR`, `SCR-CAL-DELETE`, `SCR-CAL-OFFLINE`

## Mục tiêu
Người dùng đặt giờ sự kiện theo bước 15 phút, chọn màu có tên và hình riêng, xóa sự kiện (kể cả lặp theo phạm vi) và hoàn tác được, và xem các thay đổi lịch đang chờ đồng bộ khi ngoại tuyến.

## Cách hoạt động
- **SCR-CAL-TIME** (bảng chọn giờ, mở từ dòng Bắt đầu/Kết thúc ở màn Sửa): chọn giờ và phút (00/15/30/45), tab Bắt đầu/Kết thúc, độ dài nhanh khi đặt giờ kết thúc. Đổi giờ bắt đầu giữ nguyên độ dài. Kết thúc không sau bắt đầu thì báo lỗi và khóa Xong. Giờ rơi vào khoảng nhảy giờ mùa hè được báo "sẽ lưu thành …" (đẩy tới sau khoảng nhảy, dùng `resolveWall`). Giảm chuyển động: cuộn nhảy thẳng.
- **SCR-CAL-COLOR** (dòng Màu ở màn Sửa mở bảng chọn): tám màu, mỗi màu kèm tên và hình riêng (không chỉ dựa vào màu), thẻ xem trước. Chỉ xem: thấy màu nhưng không đổi được.
- **SCR-CAL-DELETE**: hộp thoại xóa đã có (phạm vi chỉ lần này / từ đây / tất cả + dải lần xảy ra) nay nói rõ hệ quả (n người tham gia nhận thông báo hủy; ghi chú của sự kiện được giữ) và **hoàn tác được cả khi xóa lặp theo phạm vi** (`restoreScoped`).
- **SCR-CAL-OFFLINE** (`/calendar/offline`, mở từ "Chi tiết" ở biểu ngữ ngoại tuyến của tháng/tuần/ngày và menu ⋮ của tháng): pill trạng thái (ngoại tuyến · n thay đổi chờ / đang đồng bộ / đã đồng bộ xong), phạm vi dữ liệu đã tải, danh sách thay đổi **sự kiện** trong hàng đợi gửi thật (chờ / cần gộp / bị từ chối kèm lý do), Tạo sự kiện (ngoại tuyến) cho editor+, nút Đồng bộ ngay / Chờ có mạng, lối sang hàng đợi đồng bộ.
- Dữ liệu: dùng outbox/`syncQueueProvider`/`syncStatusProvider` có sẵn; không thêm bảng.

## Ảnh chụp
Sáng/tối, iPhone 17 Pro (simulator, build dev, dữ liệu giả; máy đang có mạng nên màn ngoại tuyến hiện trạng thái "đã đồng bộ xong").

| Chọn giờ | Chọn màu | Xóa sự kiện | Lịch khi ngoại tuyến |
|---|---|---|---|
| ![](screenshots/time-light.png) | ![](screenshots/color-light.png) | ![](screenshots/delete-light.png) | ![](screenshots/offline-light.png) |
| ![](screenshots/time-dark.png) | ![](screenshots/color-dark.png) | ![](screenshots/delete-dark.png) | ![](screenshots/offline-dark.png) |

Các trạng thái ngoại tuyến có hàng đợi, bị từ chối, giờ mùa hè, lỗi giờ, chỉ xem, xóa lặp theo phạm vi và 200% chữ được phủ bằng test (chưa chụp riêng vì simulator không giả lập mất mạng).

## Kiểm thử
- `app/test/calendar_logic/time_steps_test.dart` (bước 15 phút, giữ độ dài, khoảng nhảy giờ New York/Berlin, giờ lùi), `offline_queue_test.dart`.
- `app/test/calendar/time_sheet_test.dart`, `color_sheet_test.dart`, `calendar_offline_page_test.dart`, `calendar_offline_entry_test.dart`, `delete_scoped_undo_test.dart`; tích hợp ở `calendar_event_pages_test.dart`, `event_scope_test.dart`.

## Ghi chú / việc còn lại
- (Đã xong ở `fix/undo-delete-restore-links`) Hoàn tác xóa khôi phục liên kết sự kiện ⇄ ghi chú đã gỡ, cùng giao dịch ở tầng data.
- Sự kiện qua nửa đêm được hiện với giờ kết thúc 24:00 trong bảng giờ (chỉ áp dụng khi người dùng đổi); bảng giờ chưa chọn ngày kết thúc khác.
- `FakeCalendarRepository.applyScoped` (debug) chưa dọn liên kết theo `linkOps` (ghi TODO, theo góp ý PR #114).
- Màn ngoại tuyến chưa có nút xử lý thay đổi bị từ chối/xung đột (đi qua màn đồng bộ có sẵn).

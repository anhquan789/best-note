# Lịch tuần: gợi ý lần đầu "kéo để tạo, giữ rồi kéo để dời"

> Nhánh: `feat/week-drag-hint` · Ngày: 2026-12-13 · PR: Q124 · Màn: `SCR-CAL-WEEK` (prototype `screens/05-calendar/cal-week.html`), mục parity-audit-1

## Mục tiêu
Prototype có dòng gợi ý trên lưới tuần; app chưa có nên người mới không biết lưới tuần kéo được. Thêm một thẻ gợi ý hiện **đúng một lần** cho người sửa được.

## Cách hoạt động
- Thẻ `WeekDragHintCard` (khóa `week-drag-hint`) nằm giữa dòng tiêu đề tuần và lưới: biểu tượng `drag`, câu "Kéo trên lưới để tạo sự kiện. Giữ rồi kéo một sự kiện để dời giờ." và nút đóng `week-drag-hint-close` (vùng chạm 44dp, nhãn "Đóng gợi ý").
- Hiện khi: vai trò sửa được **và** tuần đã tải **và** chưa từng thấy. Người xem/bình luận không thấy (và không bị đánh dấu đã xem).
- Đánh dấu đã thấy khi bấm đóng, hoặc khi người dùng tạo sự kiện từ lưới (chạm hay kéo): lúc đó đã biết cách.
- Cờ `week_drag_hint_seen` là cài đặt phạm vi thiết bị (`defWeekDragHintSeen` trong `setup_flow.dart`, đăng ký ở `settingDefs`; thêm nhãn nhật ký `settingsMoreLabelWeekDragHint`), lưu trên máy, không đồng bộ.
- Chuỗi ARB vi/en/ja: `calWeekDragHint`, `calWeekDragHintClose`. Chỉ dùng token sẵn có (không thêm token mới).

## Ảnh chụp
Dựng bằng widget test ở 402×874 (chưa dùng simulator iPhone 17 Pro).

| Ảnh | Sáng | Tối |
|---|---|---|
| Lần đầu: có thẻ | ![](screenshots/week-hint-light.png) | ![](screenshots/week-hint-dark.png) |
| Sau khi đã đóng: không còn thẻ | ![](screenshots/week-after-dismiss-light.png) | |

## Kiểm thử
`app/test/calendar/week_drag_hint_test.dart` (10 ca): hiện lần đầu; đóng và nhớ qua lần mở lại; đã thấy thì ẩn; chạm lưới tắt thẻ; người xem/bình luận không thấy; tuần chưa tải không thấy; nút đóng ≥ 44dp và có nhãn Semantics; en/ja; tối và chữ 200%.

## Ghi chú / việc còn lại
Prototype không có nút đóng, app thêm vì thẻ cố định sẽ choán chỗ lưới mãi. Các golden của lịch tuần hiện có không đổi (comparator có dung sai); ảnh golden mới không cần.

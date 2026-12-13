# Tab "Sự kiện" của tìm kiếm tìm thật trong lịch

> Nhánh: `feat/search-events-tab` · Ngày: 2026-12-13 · PR: Q118 · Gói: WP-19 · Màn: `SCR-SRCH-HOME` (prototype `screens/03-notes/srch-home.html`), mục Must #22 của `docs/features/parity-audit-1/README.md`

## Mục tiêu
Tab "Sự kiện" trước đây hiện nhưng chỉ ghi "sắp có". Nay tìm trong sự kiện lịch của không gian đang chọn và bấm một kết quả thì mở sự kiện.

## Cách hoạt động
- **Tìm**: `searchEvents` (`features/search/search_logic.dart`) tìm trong **tiêu đề, địa điểm và tiêu đề ghi chú liên kết** của sự kiện; mọi từ khóa phải khớp; bỏ dấu và không phân biệt hoa thường như tìm ghi chú (dùng lại `foldText`, `findRanges`, kể cả đ → d và tiếng Nhật khớp một phần chuỗi). Điểm: tiêu đề x3, địa điểm x1, ghi chú liên kết +1; cùng điểm thì sự kiện sớm hơn trước. Chuỗi đã bỏ dấu được nhớ theo từng sự kiện (như Q112) nên lọc từng phím nhanh.
- **Màn**: chưa gõ → "Tìm sự kiện" kèm hướng dẫn; có kết quả → "N KẾT QUẢ" và danh sách dựng lười, mỗi dòng gồm tiêu đề (tô sáng chỗ khớp), ngày giờ (hoặc "Cả ngày"), địa điểm (tô sáng), nhắc "đã bỏ dấu" khi gõ không dấu; bấm mở `/calendar/event/<id>` (`SCR-CAL-EVENT`); không khớp → "Không có kết quả cho “…”" kèm gợi ý; đang tải → khung xương; lỗi tải lịch → nút "Thử lại".
- **Dữ liệu**: lấy từ `calendarProvider` (kho sự kiện cục bộ có sẵn), không thêm cổng mới. Chỉ tìm trong các sự kiện **đã tải về máy** (cửa sổ lịch hiện có); sự kiện lặp hiện một dòng cho cả chuỗi.
- **Không đổi tab Ghi chú**; từ khóa đã gõ được giữ khi đổi tab.
- Chuỗi ARB mới (vi/en/ja): `searchEventsEmptyTitle`, `searchEventsEmptyText`, `searchEventsNoResultText`; hai chuỗi `searchEventsSoonTitle/Text` (sắp có) đã xóa.
- Thay đổi test cũ: ca `tab Sự kiện báo chưa có (chờ tab Lịch)` ở `search_page_test.dart` đổi sang hành vi mới (đây chính là hành vi bị thay thế).

## Ảnh chụp
Dựng bằng widget test ở 402×874 (chưa dùng simulator iPhone 17 Pro).

| Trạng thái | Sáng | Tối |
|---|---|---|
| Chưa gõ | ![](screenshots/trong-light.png) | ![](screenshots/trong-dark.png) |
| Có kết quả (gõ "ho") | ![](screenshots/ket-qua-light.png) | ![](screenshots/ket-qua-dark.png) |
| Không có kết quả (gõ "xyz") | ![](screenshots/khong-co-light.png) | ![](screenshots/khong-co-dark.png) |

## Kiểm thử
- `app/test/search/search_events_logic_test.dart` (9 ca): có dấu/không dấu, địa điểm, đ → d, tiếng Nhật, nhiều từ khóa, ký tự đặc biệt, ghi chú liên kết, thứ tự, khoảng tô sáng.
- `app/test/search/search_events_page_test.dart` (14 ca): trạng thái chưa gõ, gõ có và không dấu theo tiêu đề và địa điểm, bấm mở đúng `/calendar/event/e3`, không kết quả, không có sự kiện, lỗi tải, tab Ghi chú không đổi, giữ từ khóa khi đổi tab, chuỗi en/ja, sáng/tối và chữ 200% không tràn.
- `app/test/perf/search_events_5000_test.dart`: lọc 5.000 sự kiện trung vị 7 lần sau 1 làm nóng, ngân sách **100 ms** một lần lọc (lý do như Q112); đo trên máy dev: 1 đến 4 ms mỗi phím.

## Ghi chú / việc còn lại
Chưa tìm sự kiện ngoài cửa sổ lịch đã tải và chưa mở rộng sự kiện lặp thành từng lần; hai việc này cần kho lịch phía máy chủ/phân trang.

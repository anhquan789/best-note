# Ghi chú dài (5000+ khối)

> Nhánh: `feat/note-long-doc` · Ngày: 2026-12-04 · PR: xem PR

## Mục tiêu
Mở và cuộn mượt ghi chú rất dài (WP-03 lát 3, `SCR-EDIT-LONG`), nhảy bằng Mục lục tới đúng khối mà không dựng cả ghi chú.

## Cách hoạt động
- Từ 200 khối (`longDocMinBlocks`) trình soạn thảo chuyển sang chế độ dài; dưới ngưỡng giữ nguyên cách dựng cũ.
- Chế độ dài dùng `SliverVariedExtentList` với **chiều cao cố định mỗi khối** (như `--rowh` trong prototype): mỗi khối tối đa 2 dòng, phần dư cuộn trong ô; bảng cao 4 hàng, phần dư cuộn trong bảng. Nhờ vậy vị trí mọi khối là tổng cộng dồn chính xác (`LongDocLayout`), không phải ước lượng.
- Mục lục (từ 3 tiêu đề) nhảy thẳng tới khối (`jumpTo`), khối nằm ngay dưới thanh mục. Mọi vai trò (kể cả chỉ xem) đều nhảy được.
- Thanh "mục đang đọc" hiện tiêu đề của mục chứa khối ở đầu màn hình khi đã cuộn qua phần đầu; hai nút nổi "Lên đầu" / "Xuống cuối".
- Số từ/thời gian đọc, tệp đính kèm, tìm trong ghi chú, gập mục vẫn ở phần đầu như cũ.
- Không đổi dữ liệu, không thêm bảng, không đi qua outbox riêng.

## Quyết định
- Thử `SliverList` thường trước: nhảy xa buộc dựng tuần tự từ khối đầu (5000 khối mất ~20 giây) nên bỏ; đổi sang hàng cao cố định (commit `test(fix)` nêu lý do).
- Ghi chú dài chấp nhận cắt hiển thị 2 dòng/khối trong lúc cuộn; gõ vào khối vẫn sửa được và cuộn trong ô.

## Ngân sách hiệu năng
- Test dựng ghi chú 5000 khối: ngân sách **4 giây** (đồng hồ thật); đo thực tế ~0,6 giây. Chỉ ~12–15 ô nhập được dựng (test chặn < 60).

## Ảnh chụp
Sáng/tối trong `screenshots/` (`long-top`, `long-outline`, `long-section`, `long-bottom`).

| Đầu ghi chú | Mục lục | Nhảy tới mục | Cuối ghi chú |
|---|---|---|---|
| ![](screenshots/long-top-light.png) | ![](screenshots/long-outline-light.png) | ![](screenshots/long-section-light.png) | ![](screenshots/long-bottom-light.png) |
| ![](screenshots/long-top-dark.png) | ![](screenshots/long-outline-dark.png) | ![](screenshots/long-section-dark.png) | ![](screenshots/long-bottom-dark.png) |

## Kiểm thử
- `test/core/long_doc_test.dart` (ngưỡng, `longRowExtent`, `LongDocLayout`, `sectionAt`), `test/editor/editor_long_doc_test.dart` (5000 khối, nhảy mục lục, thanh mục, lên đầu/xuống cuối, người chỉ xem, ghi chú ngắn).

## Ghi chú / việc còn lại
- Chưa có thanh trượt kéo nhanh có bong bóng như prototype; đã có Mục lục và hai nút nhảy.
- Ghi chú dài không còn thu gọn mục (trang gập mục riêng giữ nguyên).

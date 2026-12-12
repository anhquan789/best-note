# Đo tìm kiếm với 5.000 ghi chú và quyết định về `NoteSearchIndex`

> Nhánh: `perf/search-5000-notes` · Ngày: 2026-12-13 · PR: Q112 · Gói: WP-19 (nối Q67, Q94, Q106) · Màn: `SCR-SEARCH` · Không đổi kết quả tìm kiếm.

## Mục tiêu
Quyết định có cần chỉ mục thay cho quét tuần tự khi tìm trên 5.000 ghi chú không, bằng số đo chứ không đoán.

## Cách đo (`app/test/perf/search_5000_test.dart`)
Dữ liệu: 5.000 `NoteItem` (tiêu đề, xem trước ~90 ký tự, 1/4 có thẻ, 1/3 trong một thư mục). Mẫu của Q106: **1 lần làm nóng + 7 lần đo, lấy trung vị** (dùng `test/support/perf_stats.dart`).
- **Lọc từng phím** của chuỗi gõ "ngan sach" và các truy vấn khác (`searchNotes`): ngân sách **100 ms**. Lý do: gõ phím là tương tác liên tục, chậm hơn khoảng 100 ms thì người dùng thấy giật; đây cũng là đề xuất của Tech Lead.
- **Lần lọc đầu sau khi nạp danh sách** (chưa có gì được nhớ): trung vị 5 lần trên danh sách mới, ngân sách **250 ms** vì chỉ xảy ra một lần mỗi lần nạp.
- **Màn thật** (`SearchPage`): từ lúc gõ tới lúc có dòng kết quả đầu, trung vị 7 lần, ngân sách **400 ms** (gồm lọc, sắp xếp, dựng lười và hai khung hình).

## Số đo (máy dev, `flutter test`; CI xem mục Ghi chú)
| | Trước khi sửa | Sau khi sửa |
|---|---|---|
| Lọc một phím, trung vị (ms) | 60 đến **91** (`ngan sach` 88 đến 91) | 1 đến **27** (`ngan sach` 26 đến 27) |
| Lần lọc đầu sau khi nạp (ms) | 91 | 91 (92 đến 98 từng lần) |
| Gõ tới dòng kết quả đầu, màn thật (ms) | 88 đến 111 | 31 đến 32 |

## Quyết định
Quét tuần tự **sát ngân sách** trước khi sửa (91 so với 100 ms ở máy dev, sẽ chập chờn ở CI chậm hơn). Nguyên nhân chính không phải thuật toán quét mà là `searchNotes` **bỏ dấu lại tiêu đề và xem trước của cả 5.000 ghi chú ở mỗi phím gõ**. Cách sửa nhỏ nhất, **không đổi kết quả**: nhớ chuỗi đã bỏ dấu theo từng đối tượng `NoteItem` (`Expando` trong `search_logic.dart`, tự nhả khi ghi chú bị bỏ) và bỏ dấu tên thẻ một lần mỗi lần gọi thay vì mỗi ghi chú. Mọi test tìm kiếm hiện có giữ nguyên và xanh.
- **Chưa nối `NoteSearchIndex`**: chỉ mục này tìm trên **toàn bộ nội dung mọi khối**, còn màn hiện tìm trên tiêu đề + xem trước + thẻ; nối vào sẽ đổi kết quả (task cấm). Mục trong `tool/dead_code_allow.txt` đổi lý do thành "chưa cần: đo 91 ms lần đầu và 9 đến 27 ms các phím sau với 5.000 ghi chú" (vẫn kèm WP-19, và điều kiện mở khóa: cần tìm toàn văn hoặc quá 20.000 ghi chú).
- Lần lọc **đầu** sau mỗi lần nạp danh sách vẫn mất khoảng 91 ms (phải bỏ dấu 5.000 ghi chú một lần); phím sau đó 9 đến 27 ms. Nếu muốn lần đầu cũng nhanh, bước tiếp theo là bỏ dấu sẵn lúc nạp hoặc chỉ mục.

## Ảnh chụp
Chỉ đổi test và logic lọc, không đổi giao diện nên không có ảnh.

## Kiểm thử
- `app/test/perf/search_5000_test.dart` (3 ca); chạy 10 lần liên tiếp trên máy dev: 10/10 xanh.
- Test tìm kiếm hiện có (`test/search`, `search_logic_test.dart`) không sửa và xanh.

## Ghi chú / việc còn lại
Số đo trên máy dev; số ở CI sẽ ghi vào mô tả PR khi CI chạy. Ngân sách lọc 100 ms còn dư khoảng 3,5 lần ở các phím sau.

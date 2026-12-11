# Q91: golden cho các màn đổi giao diện ở Q76–Q89

> Nhánh: `test/golden-new-screens` · Ngày: 2026-12-11 · Gói: WP-19 (nối Q70, bộ golden 8 màn chính)

## Thay đổi
Thêm `app/test/golden/new_screens_golden_test.dart` và 36 ảnh `app/test/golden/new_*.png` (6 màn × vi/en/ja × sáng/tối, chữ 100%), chạy qua `BestNoteApp` thật với dữ liệu giả, đồng hồ cố định 10/12/2026 và bộ so sánh dung sai 0,5% có sẵn (`useTolerantGoldenComparator`):

| Mã | Màn | Nguồn |
|---|---|---|
| `newnote` | Ghi chú mới, thư mục mặc định "Khách hàng" được chọn sẵn | Q85 |
| `deletews` | Xóa không gian, nút giữ để xóa (đang tắt vì chưa gõ tên) | Q84 |
| `setupoffer` | Bảng gợi ý thiết lập lần đầu sau đăng nhập | Q81 |
| `nodata` | Ghi chú: "chưa có dữ liệu trên máy, cần mạng" (ngoại tuyến, rỗng, chưa đồng bộ) | Q80 |
| `actionsowner` | Bảng thao tác ghi chú của chủ sở hữu (đủ 6 mục) | Q86 |
| `actionsviewer` | Bảng thao tác ghi chú của người xem (chỉ Ghim + giải thích) | Q86 |

Khung 300×440 như bộ Q70; riêng `deletews` cao 900 (nút giữ nằm cuối trang) và `actionsowner` cao 560 (6 mục). **Tổng dung lượng ảnh thêm ≈ 1,2 MiB** (≤ 2 MiB), nên giữ đủ mọi tổ hợp. Thư mục `failures/` đã nằm trong `.gitignore`, không commit.

## Cập nhật golden
Khi cố ý đổi giao diện một trong các màn trên:
```bash
cd app && flutter test --update-goldens test/golden/new_screens_golden_test.dart
```
rồi xem lại từng ảnh đổi (`git diff --stat app/test/golden`) trước khi commit; ghi lý do đổi vào PR. Golden sinh trên macOS còn CI chạy Linux nên bộ so sánh cho lệch tới 0,5% điểm ảnh.

## Giới hạn
- Chữ Nhật hiển thị thành ô vuông trong golden (test chỉ nạp font Roboto, như bộ Q70): ảnh vẫn khóa được bố cục, độ dài dòng và màu theo ngôn ngữ nhưng không khóa nét chữ Nhật.
- Chưa chụp các trạng thái đang giữ nút (thanh tiến độ), bảng xác nhận thay thế hay thanh trượt: đã có widget test riêng ở các PR tương ứng.

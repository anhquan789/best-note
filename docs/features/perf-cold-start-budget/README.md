# Q67: ngân sách khởi động nguội theo pha (dữ liệu thật)

> Nhánh: `test/perf-cold-start-budget` · Ngày: 2026-12-11 · Gói: WP-19 (mở rộng `perf_budget_test.dart`)

## Cái gì được đo
`app/test/perf/cold_start_phases_test.dart`: Drift trong bộ nhớ với **5.000 ghi chú (mỗi ghi chú 2 khối) và 500 sự kiện**, đo bằng đồng hồ thật. Mỗi pha lấy **trung vị của 3 lần chạy** (mỗi lần DB và app mới); chuẩn bị dữ liệu không tính vào ngân sách.

| Pha | Đo gì | Ngân sách (trung vị) | Số đo trung vị (máy dev) |
|---|---|---|---|
| Mở DB | tạo schema + truy vấn đầu tiên | 1.000 ms | ~1 ms |
| Nạp dữ liệu | `DriftNotesRepository.loadNotes()` 5.000 ghi chú | 1.500 ms | ~80-90 ms |
| Khung đầu | `runApp` tới khung hình đầu tiên (`BestNoteApp`) | 1.500 ms | ~110-115 ms |
| Tương tác được | `runApp` tới khi danh sách Ghi chú có dòng đầu tiên | 2.500 ms | ~165-170 ms |
| Tổng | mở DB + nạp + tương tác | 4.000 ms | ~250 ms |

Ngưỡng bằng 10-15 lần số đo thường gặp (biên cho CI chậm); nếu vượt, lý do in rõ pha, số đo và ngân sách, kèm dòng `PERF cold-start phases ...` với số từng lần. Ba lần chạy liên tiếp cho kết quả ổn định (252-253 ms tổng).

## Chỗ nghẽn lớn nhất
- Không có khởi tạo đồng bộ nặng hay đọc cấu hình trùng ở các pha: nạp 5.000 ghi chú chỉ ~80 ms, khung đầu ~110 ms.
- Chênh lệch lớn duy nhất là **lần chạy đầu tiên trong tiến trình** (mở DB 284 ms, nạp 173 ms, khung đầu ~610 ms, tương tác ~720 ms so với 1/80/110/160 ms các lần sau): chi phí khởi động một lần (nạp thư viện, JIT của bản thử, font, theme). Trung vị làm mất nó có chủ đích để test không chập chờn; số từng lần vẫn được in. Không thấy chỗ nào đáng sửa trong mã ứng dụng nên PR này chỉ thêm test, không đổi mã.
- Giới hạn: đo trong `flutter test` (JIT, không có bộ dựng thật của GPU), nên là ngân sách hồi quy chứ không phải số đo trên iPhone; số trên máy thật cần đo bằng profile mode.

## Cách chạy
```bash
cd app && flutter test test/perf/cold_start_phases_test.dart
```

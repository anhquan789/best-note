# Test đo thời gian bớt chập chờn (`app/test/perf/`)

> Nhánh: `test/perf-flake-hardening` · Ngày: 2026-12-12 · PR: Q106 · Gói: WP-15 (nối Q94 #333, Q67) · Không đổi hành vi app và **không đổi ngân sách sản phẩm**.

## Vì sao
CI của #348 đỏ một lần ở pha "mở lại ghi chú" (ngân sách 100 ms) trên PR chỉ sửa tài liệu, chạy lại thì xanh. Pha này là **hiệu của hai số đo** (bật trừ tắt công tắc, cộng khoảng chờ tới trình soạn thảo) nên nhiễu gấp đôi; số đo thật khoảng 0 đến 25 ms nên chỉ một lần chậm bất thường (GC, máy CI bận, lần chạy đầu nạp phông/SQLite) cũng làm vượt 100 ms.

## Cách tính mới
- Dùng chung `app/test/support/perf_stats.dart`: `median` (số chẵn phần tử lấy phần tử trên giữa, không che một nửa số lần chậm), có test `perf_stats_test.dart`.
- `cold_start_phases_test.dart`:
  - khởi động nguội theo pha: **1 lần chạy làm nóng không tính + 5 lần đo, lấy trung vị** (trước: 3 lần, không làm nóng);
  - pha "mở lại ghi chú": **1 lần làm nóng + 7 lần đo, lấy trung vị** (trước: 3 lần); mỗi lần đo vẫn có thêm một lần khởi động làm nóng riêng như Q94.
- `perf_budget_test.dart`, bài gõ trong ghi chú 20.000 ký tự: một phím làm nóng, rồi **4 đợt x 5 phím, lấy trung vị trung bình mỗi đợt** (trước: trung bình 20 phím một lần).
- Khi đỏ vẫn in số đo từng lần (dòng `PERF ...` và `reason` của `expect`), nay ghi thêm số lần và số lần làm nóng.
- Không đổi: `budgetOpenDb`, `budgetLoadData`, `budgetFirstFrame`, `budgetInteractive`, `budgetTotal`, `budgetReopen` (100 ms), `coldStartBudget`, `listOpenBudget`, `keystrokeBudget`.
- Không đổi `lazy_lists_test.dart` và hai bài còn lại của `perf_budget_test.dart`: ngân sách 3 s so với số đo vài chục đến vài trăm ms, biên lớn hơn 10 lần.

## Kết quả chạy lặp
Chạy `flutter test test/perf/cold_start_phases_test.dart test/perf/perf_budget_test.dart` 10 lần liên tiếp trên máy dev: **10/10 lần xanh**. Pha thêm của "mở lại ghi chú" từng lần: 7, 1, 0, 10, 6, 6, 4, 0, 0, 12 ms (ngân sách 100 ms), tổng khởi động khoảng 260 đến 275 ms (ngân sách 4 s).

## Ảnh chụp
Chỉ đổi test, không có giao diện nên không có ảnh.

## Kiểm thử
- `app/test/support/perf_stats_test.dart` (3 test).
- Các test perf ở trên.

## Ghi chú / việc còn lại
Nếu CI vẫn chập chờn thì lần tới tăng số lần đo hoặc đo A/B xen kẽ trong cùng một lần chạy, chứ không nới ngân sách.

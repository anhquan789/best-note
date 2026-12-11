# Q94: đo khởi động khi bật "Mở lại ghi chú đang sửa dở"

> Nhánh: `test/perf-open-last-startup` · Ngày: 2026-12-12 · Gói: WP-19 (nối Q90 và Q67, `test/perf/cold_start_phases_test.dart`)

## Thay đổi
- Thêm vào `cold_start_phases_test.dart` một bài đo **pha "mở lại ghi chú"** với dữ liệu thật như Q67 (Drift trong bộ nhớ, 5.000 ghi chú, 500 sự kiện). Đo **A/B trên cùng DB**: (A) công tắc `openLast` tắt, (B) bật và có ghi chú sửa dở `n2500`; mỗi lần có một lần khởi động làm nóng không tính; trung vị 3 lần. **Pha thêm** = (dòng đầu của danh sách khi bật − khi tắt) + (khoảng chờ tới khi trình soạn thảo hiện sau khi danh sách có dòng đầu). Ngân sách mới `budgetReopen` = **100 ms**; trình soạn thảo phải hiện trước `budgetInteractive` (2,5 s) như bộ đo cũ.
- **Số đo trước khi sửa** (cách cũ: `OpenLastHost` gọi `notesRepositoryProvider.loadNotes()` riêng): pha thêm **106 ms** (từng lần 120 / 99 / 106) → **vượt ngân sách**, vì danh sách và `OpenLastHost` cùng đọc 5.000 ghi chú hai lần, tranh nhau bộ nhớ và luồng.
- **Sửa theo yêu cầu của task**: `OpenLastHost` (`core/widgets/open_last.dart`) không đọc kho nữa mà **dùng chung lần tải của danh sách** (`ref.listenManual(notesProvider)`, hủy đăng ký khi có dữ liệu hoặc lỗi), nên chỉ còn một lần đọc. Hành vi giữ nguyên: bật + ghi chú còn trong danh sách thì mở thẳng, ngược lại ở yên; chỉ một lần mỗi lần mở app (test Q90 `open_last_test.dart` vẫn xanh).
- **Số đo sau khi sửa** (máy dev, trung vị 3 lần): dòng đầu khi tắt 138 ms, khi bật 173 ms, trình soạn thảo hiện 173 ms, **pha thêm 25 ms** (từng lần 65 / 18 / 25) ≤ 100 ms. Các pha khởi động cũ không đổi: mở DB 1, nạp 89, khung đầu 114, tới dòng đầu tương tác 165, tổng **255 ms** so với ngân sách 3–4 s hiện có.

## Giới hạn
- Đồng hồ thật nên số đo dao động theo máy; ngân sách 100 ms để dư nhiều lần số đo sau khi sửa (khoảng 4 lần), nhưng sát số đo trước khi sửa nên bắt được việc quay lại đọc hai lần.
- Đo trong `flutter test` (không phải máy thật); cùng giới hạn như Q67.

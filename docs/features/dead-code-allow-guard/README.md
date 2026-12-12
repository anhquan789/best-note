# Q100: bảo vệ danh sách ngoại lệ mã chết

> Nhánh: `test/dead-code-allow-guard` · Ngày: 2026-12-12 · Gói: WP-19 (nối Q69, `tool/dead_code_scan.py`) · Không đụng `app/`.

## Thay đổi
- `tool/dead_code_scan.py` có thêm loại **`needless_allow`**: mục trong `tool/dead_code_allow.txt` mà ký hiệu (hoặc khóa ARB) đã được **mã lib ở tệp khác** dùng, tức không còn cần ngoại lệ. `--check` nay thoát 1 cũng khi có `needless_allow` (đã có sẵn: `stale_allow` là mục không còn tồn tại, thiếu lý do là lỗi đọc tệp, `--require-wp` bắt mục thiếu `WP-nn`).
- Thêm `tool/tests/dead_code_allow_guard_test.py` (10 test), nối vào `run_all.sh`:
  - cây mẫu: mục đã được tệp khác dùng bị bắt, mục khóa ARB đã dùng bị bắt, mục hợp lệ (không dùng / chỉ test dùng / dùng nội bộ tệp) không bị bắt, mục không còn tồn tại bị bắt; `--check` thoát 1 cho cả hai loại sai, `--require-wp` thoát 1 khi thiếu gói, thiếu lý do thì thoát 2;
  - danh sách thật: mỗi mục có lý do (≥ 12 ký tự) và `WP-nn`, không trùng tên, không `stale_allow` và không `needless_allow`.
- **Dọn danh sách thật:** quét hiện tại không có mục nào vi phạm (25 mục đều còn tồn tại, chưa mục nào đã được mã lib khác dùng, đều có WP), nên không phải xóa mục nào.

## Thử cố ý trên danh sách thật
Thêm tạm ba dòng giả vào `dead_code_allow.txt`: `appVersion  # WP-19 …` (đã được dùng ở nhiều nơi), `TenKhongTonTai  # WP-19 …` (không tồn tại) và `foo  # thiếu gói`: test đỏ cho từng loại; đã hoàn tác, không commit.

## Giới hạn
"Được dùng" tính theo tên (như cả công cụ): hai ký hiệu trùng tên ở hai tệp coi như dùng lẫn nhau; mục ngoại lệ chỉ được dùng trong chính tệp định nghĩa vẫn được coi là hợp lệ (chỉ thông tin `file_internal`).

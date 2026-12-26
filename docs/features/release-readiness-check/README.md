# Q102: `tool/release_readiness.py` liệt kê blocker của PR release

> Nhánh: `chore/release-readiness-check` · Ngày: 2026-12-12 · Gói: WP-19 (PR release #96) · Không đụng `app/`; không đổi `release_notes.dart` hay tên miền; không nối vào CI chặn PR.

## Thay đổi
Thêm `tool/release_readiness.py` (không cần Flutter), thoát mã 1 khi còn blocker, 0 khi sạch:
- **(a) `domain`**: đếm `teamnotes.example` trong `app/lib` và các tệp cấu hình của `app/` (bỏ `test/`, `build/`, `coverage/`, `.dart_tool/`…), kèm `tệp:dòng` (chú thích cũng tính).
- **(b) `version`**: số phiên bản `app/pubspec.yaml` (phần trước dấu `+`) so với mục mới nhất của `release_notes.dart`.
- **(c) `notes`**: số mục của mục mới nhất ở `release_notes.dart` so với số chức năng ngoài phần "Nội bộ" trong `docs/release-notes-draft.md`; ít hơn thì "Có gì mới" đang cũ hơn các chức năng đã merge.

Thêm `tool/tests/release_readiness_test.py` (9 test, nối `run_all.sh`): cây mẫu sạch (mã 0), từng blocker riêng (tên miền kèm `tệp:dòng`, chỉ tính lib và cấu hình chứ không tính test, lệch phiên bản, ít mục hơn bản nháp, mục "Nội bộ" không được đếm, đủ mục thì sạch), thiếu tệp thì báo blocker thay vì sập, cả ba cùng lúc (mã 1).

## Kết quả trên repo thật (2026-12-12, `staging`)
```
release-readiness: còn 2 blocker
BLOCKER [domain] tên miền giả còn trong app: `teamnotes.example` còn 2 lần: app/lib/core/env/app_env.dart:24, app/lib/core/env/app_env.dart:25
BLOCKER [notes] Có gì mới cũ hơn các chức năng đã merge: mục mới nhất có 4 mục, bản nháp có 69 chức năng kể từ lần phát hành
```
Phiên bản (b) đang khớp (pubspec = release_notes = 0.1.0) nên không phải blocker. Hai dòng `teamnotes.example` là `shareHost` của hai flavor dev và staging (prod đã là `null`).

## Lưu ý
Công cụ đọc `docs/release-notes-draft.md` **đã commit**, hiện lệch: sinh lại bằng `python3 tool/release_notes_draft.py` cho 84 chức năng (so với 69 đã commit). Trước khi quyết định phát hành nên sinh lại bản nháp (việc này không thuộc PR này) rồi chạy lại công cụ.

## Giới hạn
Đếm mục của `release_notes.dart` bằng số tham chiếu `l.<khóa>` ở mục đầu tiên; đổi cách khai báo (ví dụ chuyển sang bản đồ) thì cần chỉnh công cụ. Số chức năng của bản nháp là số dòng "nguồn" ngoài phần Nội bộ (mỗi dòng một thư mục chức năng), chưa quy đổi thành "mục" mà người dùng đọc (một mục có thể gộp nhiều chức năng).

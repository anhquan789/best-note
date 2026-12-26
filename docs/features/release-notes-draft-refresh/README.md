# Bản nháp "Có gì mới" luôn khớp docs/features

> Nhánh: `chore/release-notes-draft-refresh` · Ngày: 2026-12-12 · PR: Q105 · Gói: WP-19 · Không đụng `app/`; không sửa `release_notes.dart`.

## Mục tiêu
`tool/release_readiness.py` báo `docs/release-notes-draft.md` đã commit lệch (69 chức năng so với 84 khi sinh lại). Sinh lại bản nháp và thêm test để lần sau lệch thì CI đỏ.

## Thay đổi
- Sinh lại bằng `python3 tool/release_notes_draft.py --head HEAD`: số chức năng người dùng thấy **69 → 84**.
- `tool/tests/release_notes_draft_fresh_test.py` (nối `run_all.sh`): so nguyên văn bản đã commit với đầu ra hiện tại, theo mẫu `i18n_review_sheet_fresh_test.py`. Bản nháp không có ngày sinh nên không cần bỏ phần nào khi so. Ca lệch cố ý: sinh chỉ từ một thư mục chức năng thì phải khác bản đã commit. Cần `origin/main` (CI checkout đầy đủ); không có thì test bỏ qua và nói rõ.

## Ảnh chụp
Công cụ dòng lệnh, không có giao diện nên không có ảnh.

## Kiểm thử
- `python3 tool/tests/release_notes_draft_fresh_test.py`; `bash tool/tests/run_all.sh`.

## Ghi chú / việc còn lại
Mỗi PR thêm `docs/features/<tên>/README.md` phải sinh lại bản nháp **sau khi README đã được commit** (công cụ đọc danh sách thư mục từ git nên README chưa commit không được tính): README → commit → `python3 tool/release_notes_draft.py --head HEAD` → commit bản nháp (kèm `python3 tool/features_index.py`). Chủ dự án vẫn duyệt bản nháp trước khi đưa vào `release_notes.dart`.

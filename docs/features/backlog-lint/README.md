# Lint khuôn docs/BACKLOG.md

> Nhánh: `chore/backlog-lint` · Ngày: 2026-12-12 · PR: Q103

## Mục tiêu
`docs/BACKLOG.md` do Tech Lead sửa tay mỗi vòng nên dễ lệch khuôn (mã trùng, thiếu cột, nhánh sai tiền tố). `tool/backlog_lint.py` bắt các lỗi đó và chạy trong `tool/tests/run_all.sh`.

## Cách hoạt động
- `python3 tool/backlog_lint.py [--file đường/dẫn.md]` — in từng lỗi kèm số dòng, thoát 1 nếu có lỗi.
- Mục 3 (hàng đợi): mã `Qnn` đúng dạng, không trùng, tăng dần; đủ 4 cột không trống (dấu `|` trong backtick không tách cột); nhánh bắt đầu `feat/ fix/ chore/ test/ perf/ docs/`.
- Mục 4: mã còn trong hàng đợi mà ghi `xong Qnn` là lỗi.
- Thiếu mục 3 là lỗi; hàng đợi rỗng được phép.
- Không đụng `app/`; không đổi `docs/BACKLOG.md` (lint trên tệp thật sạch).

## Ảnh chụp
Chức năng chỉ là công cụ dòng lệnh, không có giao diện nên không có ảnh.

## Kiểm thử
- `tool/tests/backlog_lint_test.py`: mẫu đúng, từng ca sai (trùng, không tăng, sai số cột, ô trống, mã sai, nhánh sai, xong còn trong hàng đợi, thiếu mục 3), `split_row`, CLI `--file`, và `docs/BACKLOG.md` thật.

## Ghi chú / việc còn lại
Chưa kiểm thứ tự mục hay nội dung mô tả.

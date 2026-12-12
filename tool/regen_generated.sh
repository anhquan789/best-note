#!/usr/bin/env bash
# Sinh lại MỌI tệp sinh tự động có test chống lệch, đúng thứ tự. Chạy một lần từ bất kỳ thư mục nào trước khi mở PR:
#   bash tool/regen_generated.sh
# Thứ tự bắt buộc: (1) viết README chức năng, (2) COMMIT README, (3) chạy script này, (4) commit các tệp sinh ra.
# Lý do: bản nháp "Có gì mới" đọc danh sách thư mục docs/features từ git (HEAD), nên README chưa commit không được tính và
# bản nháp sẽ lệch trên merge-ref của PR (bài học #355). Script từ chối chạy khi còn README chức năng chưa commit.
set -u
cd "$(dirname "$0")/.." || exit 2

dirty=$(git status --porcelain -- 'docs/features/*/README.md' 'docs/features/*/screenshots' | grep -v '^$' || true)
if [ -n "$dirty" ]; then
  echo "regen_generated: còn README/ảnh chức năng chưa commit, hãy commit trước rồi chạy lại:" >&2
  echo "$dirty" >&2
  exit 1
fi

python3 tool/features_index.py || exit 1                 # docs/features/README.md
python3 tool/release_notes_draft.py --head HEAD || exit 1 # docs/release-notes-draft.md
python3 tool/i18n_review_sheet.py || exit 1               # docs/i18n/review-sheet.md

echo "regen_generated: xong. Xem 'git status': nếu có thay đổi ở ba tệp sinh ra thì commit chúng."
exit 0

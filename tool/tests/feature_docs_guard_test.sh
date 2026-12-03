#!/usr/bin/env bash
# Test cho tool/feature_docs_guard.sh: nhánh feat/* sửa app/lib phải có README + ảnh trong docs/features/<slug>/.
source "$(dirname "$0")/lib.sh"
GUARD="$TOOL_DIR/feature_docs_guard.sh"

img() { mkdir -p "$(dirname "$1")"; head -c "${2:-100}" /dev/zero > "$1"; git add "$1"; }

new_repo
expect_exit 0 "nhánh feature (không phải feat/*) sửa lib mà thiếu docs: bỏ qua" bash -c "cd '$REPO' && git checkout -q -b task/x && echo x > app/lib/a.dart && git add -A && git commit -q -m c && bash '$GUARD' main task/x"

new_repo; git checkout -q -b feat/note-pin; commit_files "feat" app/lib/a.dart
expect_exit 1 "feat/* sửa lib, không docs, không ảnh: fail" bash "$GUARD" main feat/note-pin

new_repo; git checkout -q -b feat/note-pin; commit_files "feat" app/lib/a.dart; commit_files "docs" docs/features/note-pin/README.md
expect_exit 1 "có README nhưng thiếu ảnh: fail" bash "$GUARD" main feat/note-pin

new_repo; git checkout -q -b feat/note-pin; commit_files "feat" app/lib/a.dart; img docs/features/note-pin/screenshots/a.png; git commit -q -m img
expect_exit 1 "có ảnh nhưng thiếu README: fail" bash "$GUARD" main feat/note-pin

new_repo; git checkout -q -b feat/note-pin; commit_files "feat" app/lib/a.dart docs/features/note-pin/README.md; img docs/features/note-pin/screenshots/a.png; git commit -q -m img
expect_exit 0 "đủ README và ảnh: qua" bash "$GUARD" main feat/note-pin

new_repo; git checkout -q -b feat/note-pin; commit_files "feat" app/lib/a.dart docs/features/note-pin/README.md; img docs/features/note-pin/screenshots/a.png 900000; git commit -q -m img
expect_exit 1 "ảnh > 800 KB: fail" bash "$GUARD" main feat/note-pin

new_repo; git checkout -q -b feat/note-pin; commit_files "feat" app/lib/a.dart docs/features/khac/README.md; img docs/features/khac/screenshots/a.png; git commit -q -m img
expect_exit 1 "docs của chức năng khác không tính: fail" bash "$GUARD" main feat/note-pin

new_repo; git checkout -q -b feat/note-pin; commit_files "docs" docs/guide.md
expect_exit 0 "chỉ sửa tài liệu: qua" bash "$GUARD" main feat/note-pin

new_repo; git checkout -q -b feat/note-pin; commit_files "gen" app/lib/data/db.g.dart
expect_exit 0 "chỉ file sinh tự động: qua" bash "$GUARD" main feat/note-pin

new_repo; git checkout -q -b feat/note-pin; commit_files "feat" app/lib/a.dart
expect_exit 2 "base không tồn tại: exit 2" bash "$GUARD" khong-co feat/note-pin

finish

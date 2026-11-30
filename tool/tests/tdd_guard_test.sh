#!/usr/bin/env bash
# Test cho tool/tdd_guard.sh: PR sửa app/lib phải có commit chạm app/test TRƯỚC commit đầu tiên chạm app/lib.
source "$(dirname "$0")/lib.sh"
GUARD="$TOOL_DIR/tdd_guard.sh"

new_repo; commit_files "test red" app/test/a_test.dart; commit_files "feat" app/lib/a.dart
expect_exit 0 "test trước, code sau: qua" bash "$GUARD" main

new_repo; commit_files "feat" app/lib/a.dart; commit_files "test" app/test/a_test.dart
expect_exit 1 "code trước, test sau: fail" bash "$GUARD" main

new_repo; commit_files "feat + test cùng commit" app/lib/a.dart app/test/a_test.dart
expect_exit 1 "test và code cùng một commit: fail (test phải đi trước một commit riêng)" bash "$GUARD" main

new_repo; commit_files "docs" docs/guide.md
expect_exit 0 "chỉ sửa tài liệu: qua" bash "$GUARD" main

new_repo; commit_files "test only" app/test/a_test.dart
expect_exit 0 "chỉ sửa test: qua" bash "$GUARD" main

new_repo; commit_files "gen" app/lib/data/db.g.dart app/lib/gen/x.freezed.dart app/lib/l10n/app_vi.arb app/lib/l10n/app_localizations.dart
expect_exit 0 "chỉ file sinh tự động trong app/lib: qua" bash "$GUARD" main

new_repo; commit_files "feat" app/lib/a.dart
expect_exit 1 "chỉ có code, không có test: fail" bash "$GUARD" main

new_repo; commit_files "steps" app/lib/data/db/app_database.steps.dart
expect_exit 0 "file steps do drift_dev sinh: qua" bash "$GUARD" main

new_repo; commit_files "test red" app/test/a_test.dart; commit_files "docs" docs/x.md; commit_files "gen" app/lib/data/db.g.dart; commit_files "feat" app/lib/a.dart
expect_exit 0 "xen tài liệu và file sinh giữa test và code: qua" bash "$GUARD" main

new_repo; commit_files "gen first" app/lib/data/db.g.dart; commit_files "feat" app/lib/a.dart; commit_files "test" app/test/a_test.dart
expect_exit 1 "file sinh trước không làm test 'đến trước': fail" bash "$GUARD" main

new_repo; commit_files "test red" app/test/a_test.dart
git checkout -q -b side; commit_files "side" docs/side.md; git checkout -q feature
git merge -q --no-ff -m "merge side" side
commit_files "feat" app/lib/a.dart
expect_exit 0 "commit merge không làm hỏng thứ tự: qua" bash "$GUARD" main

new_repo
expect_exit 0 "không có commit nào so với base: qua" bash "$GUARD" main

new_repo; commit_files "test" app/test/a_test.dart
expect_exit 2 "base không tồn tại: lỗi cấu hình (exit 2)" bash "$GUARD" khong-co-nhanh-nay

# Commit đỏ theo docs/TASKS-TDD.md: "test: ... (red)" được kèm khai báo kiểu/chữ ký hàm tối thiểu trong app/lib để test biên dịch được.
new_repo; commit_files "test: việc X (red)" app/test/a_test.dart app/lib/a.dart; commit_files "feat: việc X" app/lib/a.dart
expect_exit 0 "commit 'test:' kèm khung khai báo trong app/lib (bước đỏ): qua" bash "$GUARD" main

new_repo; commit_files "feat: làm luôn" app/test/a_test.dart app/lib/a.dart
expect_exit 1 "commit 'feat:' chạm cả test lẫn lib vẫn không tính là test trước: fail" bash "$GUARD" main

new_repo; commit_files "test: chỉ lib giả danh" app/lib/a.dart
expect_exit 1 "commit 'test:' chỉ sửa lib, không có test nào: fail" bash "$GUARD" main

finish

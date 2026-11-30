#!/usr/bin/env bash
# Cổng quy trình test trước, code sau (docs/TASKS-TDD.md mục 1, bước Z0).
#
# Dùng: tool/tdd_guard.sh [base-ref]   (mặc định origin/main)
#
# PR có sửa app/lib/** (không tính tài liệu và file sinh tự động) thì phải có một commit chạm app/test/**
# đứng TRƯỚC commit đầu tiên chạm app/lib/**. Test và code trong cùng một commit không tính là "test trước".
# Commit merge bị bỏ qua. Exit: 0 qua, 1 vi phạm, 2 cấu hình sai (base không tồn tại).
#
# Hạn chế đã biết: chỉ kiểm thứ tự commit nên rebase/gộp commit có thể lách; người review vẫn kiểm tay (bước 5).
set -u

base="${1:-origin/main}"
if ! git rev-parse --verify -q "${base}^{commit}" >/dev/null; then
  echo "tdd-guard: không tìm thấy base '$base'" >&2
  exit 2
fi

# File sinh tự động: không tính là "code" cần test trước.
is_generated() {
  case "$1" in
    *.g.dart | *.freezed.dart | *.drift.dart | *.steps.dart | *.gr.dart | *.mocks.dart | *.arb) return 0 ;;
    */generated/* | */gen/*) return 0 ;;
    */app_localizations*.dart | */firebase_options*.dart) return 0 ;;
  esac
  return 1
}

seen_test=0
for c in $(git rev-list --no-merges --reverse "${base}..HEAD"); do
  touches_lib=0
  touches_test=0
  while IFS= read -r f; do
    case "$f" in
      app/test/*) touches_test=1 ;;
      app/lib/*) is_generated "$f" || touches_lib=1 ;;
    esac
  done < <(git diff-tree --no-commit-id --name-only -r "$c")

  if [ "$touches_lib" -eq 1 ]; then
    if [ "$seen_test" -eq 1 ]; then
      echo "tdd-guard: ok — có commit test trước commit code đầu tiên ($(git rev-parse --short "$c"))."
      exit 0
    fi
    echo "tdd-guard: FAIL — commit $(git rev-parse --short "$c") ('$(git log -1 --format=%s "$c")') sửa app/lib" >&2
    echo "  nhưng chưa có commit nào chạm app/test đứng trước nó (test và code cùng commit cũng không tính)." >&2
    echo "  Làm theo docs/TASKS-TDD.md mục 1: commit 'test: ... (red)' trước, rồi mới 'feat: ...'." >&2
    exit 1
  fi
  [ "$touches_test" -eq 1 ] && seen_test=1
done

echo "tdd-guard: ok — PR không sửa app/lib."
exit 0

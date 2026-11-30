#!/usr/bin/env bash
# Tiện ích dùng chung cho test của tool/*.sh: kho git tạm, commit nhanh, so sánh kết quả.
set -u
TOOL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FAILS=0
PASSES=0

new_repo() {
  REPO="$(mktemp -d)"
  cd "$REPO" || exit 2
  git init -q -b main
  git config user.email t@example.com
  git config user.name tester
  mkdir -p app/lib app/test docs
  echo seed > docs/seed.md
  git add -A && git commit -q -m "seed"
  git checkout -q -b feature
}

# commit_files "thông điệp" path1 path2 ...  (ghi nội dung mới cho mỗi file rồi commit)
commit_files() {
  local msg="$1"; shift
  local f
  for f in "$@"; do
    mkdir -p "$(dirname "$f")"
    echo "// $msg $RANDOM" >> "$f"
    git add "$f"
  done
  git commit -q -m "$msg"
}

# expect_exit <mã mong đợi> <tên ca> <lệnh...>
expect_exit() {
  local want="$1" name="$2"; shift 2
  local out got
  out="$("$@" 2>&1)"; got=$?
  if [ "$got" -eq "$want" ]; then
    PASSES=$((PASSES + 1)); echo "ok   - $name"
  else
    FAILS=$((FAILS + 1)); echo "FAIL - $name (mong đợi exit $want, nhận $got)"; echo "$out" | sed 's/^/       /'
  fi
}

finish() {
  echo "---- $PASSES qua, $FAILS lỗi"
  [ "$FAILS" -eq 0 ]
}

#!/usr/bin/env bash
# Chạy mọi test của tool/*.sh. Dùng trong CI (job tdd-guard) và khi làm việc cục bộ.
cd "$(dirname "$0")" || exit 2
rc=0
for t in tdd_guard_test.sh coverage_gate_test.sh feature_docs_guard_test.sh prototype_radius_test.sh; do
  echo "== $t"
  bash "$t" || rc=1
done
echo "== i18n_review_sheet_test.py"
python3 i18n_review_sheet_test.py || rc=1
exit $rc

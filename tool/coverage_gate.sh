#!/usr/bin/env bash
# Cổng độ phủ cho mã MỚI (docs/TASKS-TDD.md, Z0): dòng thêm vào app/lib/data/** và app/lib/core/utils/**
# phải được phủ >= 90% (chỉ tính dòng thực thi có trong lcov; file sinh tự động bị bỏ qua).
#
# Dùng: tool/coverage_gate.sh <lcov.info> [base-ref]   (mặc định base origin/main)
# Exit: 0 qua, 1 dưới ngưỡng, 2 cấu hình sai (không có lcov hoặc base).
set -u

lcov="${1:-}"
base="${2:-origin/main}"
threshold="${COVERAGE_THRESHOLD:-90}"

if [ -z "$lcov" ] || [ ! -f "$lcov" ]; then
  echo "coverage-gate: không thấy file lcov '$lcov'" >&2
  exit 2
fi
if ! git rev-parse --verify -q "${base}^{commit}" >/dev/null; then
  echo "coverage-gate: không tìm thấy base '$base'" >&2
  exit 2
fi

# Diff có thể rất lớn (file sinh tự động): đưa qua file tạm, không qua biến môi trường/đối số (giới hạn ~128KB mỗi chuỗi).
diff_file="$(mktemp)"
trap 'rm -f "$diff_file"' EXIT
git diff -U0 --no-color "${base}...HEAD" \
  -- app/lib/data app/lib/core/utils \
  ':(exclude)*.g.dart' ':(exclude)*.freezed.dart' ':(exclude)*.drift.dart' ':(exclude)*.steps.dart' ':(exclude)*.gr.dart' ':(exclude)*.mocks.dart' \
  > "$diff_file"

python3 - "$lcov" "$threshold" "$diff_file" <<'PY'
import os, re, sys

lcov_path, threshold, diff_path = sys.argv[1], float(sys.argv[2]), sys.argv[3]
GENERATED = re.compile(r'(\.g\.dart|\.freezed\.dart|\.drift\.dart|\.steps\.dart|\.gr\.dart|\.mocks\.dart)$|/generated/|/gen/')

# Dòng mới thêm theo từng file (từ diff -U0).
added, cur = {}, None
for line in open(diff_path, encoding='utf-8').read().splitlines():
    if line.startswith('+++ '):
        p = line[4:]
        cur = p[2:] if p.startswith('b/') else None
        if cur and (not cur.endswith('.dart') or GENERATED.search(cur)):
            cur = None
        if cur:
            added.setdefault(cur, set())
    elif line.startswith('@@') and cur:
        m = re.match(r'@@ -\d+(?:,\d+)? \+(\d+)(?:,(\d+))? @@', line)
        start, count = int(m.group(1)), int(m.group(2) if m.group(2) is not None else 1)
        added[cur].update(range(start, start + count))

if not added:
    print('coverage-gate: ok — không có mã mới trong app/lib/data hoặc app/lib/core/utils.')
    sys.exit(0)

# lcov: SF -> {dòng: số lần chạy}
cov, sf = {}, None
for line in open(lcov_path, encoding='utf-8'):
    line = line.strip()
    if line.startswith('SF:'):
        sf = line[3:]
        cov.setdefault(sf, {})
    elif line.startswith('DA:') and sf is not None:
        n, hits = line[3:].split(',')[:2]
        cov[sf][int(n)] = int(hits)

def lookup(path):
    # lcov của Flutter ghi đường dẫn tương đối với app/ (lib/...); fixture/CI khác có thể ghi đủ app/lib/...
    for key in (path, path[4:] if path.startswith('app/') else path):
        if key in cov:
            return cov[key]
    return None

def is_code(text):
    t = text.strip()
    return bool(t) and not t.startswith('//')

total = covered = 0
report = []
for path, lines in sorted(added.items()):
    data = lookup(path)
    src_text = open(path, encoding='utf-8').read() if os.path.exists(path) else ''
    # `// coverage:ignore-file` (một dòng riêng) làm Flutter loại file khỏi lcov: không tính, không coi là "chưa nạp".
    if data is None and re.search(r'^\s*//\s*coverage:ignore-file\s*$', src_text, re.M):
        report.append((path, 0, 0, 'bỏ qua (coverage:ignore-file)'))
        continue
    if data is None:
        # Chưa test nào nạp file này: mọi dòng mã mới đều chưa phủ.
        src = open(path, encoding='utf-8').read().splitlines() if os.path.exists(path) else []
        n = sum(1 for i in lines if i <= len(src) and is_code(src[i - 1]))
        total += n
        report.append((path, 0, n, 'không có trong lcov'))
        continue
    inst = [i for i in lines if i in data]
    hit = sum(1 for i in inst if data[i] > 0)
    total += len(inst)
    covered += hit
    report.append((path, hit, len(inst), ''))

for path, hit, n, note in report:
    print(f'  {path}: {hit}/{n} dòng mới được phủ {note}'.rstrip())

if total == 0:
    print('coverage-gate: ok — không có dòng thực thi mới.')
    sys.exit(0)
pct = 100.0 * covered / total
print(f'coverage-gate: {covered}/{total} = {pct:.1f}% (ngưỡng {threshold:g}%)')
sys.exit(0 if pct + 1e-9 >= threshold else 1)
PY

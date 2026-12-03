#!/usr/bin/env bash
# Cổng tài liệu + ảnh chụp cho nhánh chức năng (docs/GIT-FLOW.md mục 5).
#
# Dùng: tool/feature_docs_guard.sh <base-ref> [tên-nhánh]   (tên nhánh mặc định: nhánh hiện tại)
#
# Chỉ áp cho nhánh `feat/<slug>`. Nếu PR sửa app/lib/** (trừ file sinh tự động) thì phải có:
#   - docs/features/<slug>/README.md
#   - ít nhất một ảnh docs/features/<slug>/screenshots/*.{png,jpg,jpeg,webp}, mỗi ảnh <= 800 KB.
# Nhánh khác (fix/, hotfix/, task/ cũ, chore/, staging -> main) bỏ qua. Exit: 0 qua, 1 vi phạm, 2 cấu hình sai.
set -u

base="${1:-origin/staging}"
branch="${2:-$(git rev-parse --abbrev-ref HEAD)}"
MAX_BYTES=$((800 * 1024))

if ! git rev-parse --verify -q "${base}^{commit}" >/dev/null; then
  echo "feature-docs: không tìm thấy base '$base'" >&2
  exit 2
fi

case "$branch" in
  feat/*) slug="${branch#feat/}" ;;
  *) echo "feature-docs: bỏ qua — '$branch' không phải nhánh feat/*."; exit 0 ;;
esac

is_generated() {
  case "$1" in
    *.g.dart | *.freezed.dart | *.drift.dart | *.steps.dart | *.gr.dart | *.mocks.dart | *.arb) return 0 ;;
    */generated/* | */gen/*) return 0 ;;
    */app_localizations*.dart | */firebase_options*.dart) return 0 ;;
  esac
  return 1
}

touches_lib=0
has_readme=0
images=0
big=""
while IFS= read -r f; do
  case "$f" in
    app/lib/*) is_generated "$f" || touches_lib=1 ;;
    "docs/features/$slug/README.md") has_readme=1 ;;
    "docs/features/$slug/screenshots/"*.png | "docs/features/$slug/screenshots/"*.jpg | \
    "docs/features/$slug/screenshots/"*.jpeg | "docs/features/$slug/screenshots/"*.webp)
      images=$((images + 1))
      size="$(git cat-file -s "HEAD:$f" 2>/dev/null || echo 0)"
      [ "$size" -gt "$MAX_BYTES" ] && big="$big $f"
      ;;
  esac
done < <(git diff --name-only --diff-filter=AM "${base}...HEAD")

if [ "$touches_lib" -eq 0 ]; then
  echo "feature-docs: ok — PR không sửa app/lib."
  exit 0
fi

rc=0
if [ "$has_readme" -eq 0 ]; then
  echo "feature-docs: FAIL — thiếu docs/features/$slug/README.md (mẫu: docs/features/_TEMPLATE.md)." >&2
  rc=1
fi
if [ "$images" -eq 0 ]; then
  echo "feature-docs: FAIL — thiếu ảnh chụp màn hình trong docs/features/$slug/screenshots/ (png/jpg/webp)." >&2
  rc=1
fi
if [ -n "$big" ]; then
  echo "feature-docs: FAIL — ảnh quá 800 KB, hãy nén:$big" >&2
  rc=1
fi
[ "$rc" -eq 0 ] && echo "feature-docs: ok — có tài liệu và $images ảnh cho '$slug'."
exit $rc

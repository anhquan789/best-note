#!/usr/bin/env bash
# Sinh PNG icon từ assets/icon/svg bằng rsvg-convert (librsvg: brew install librsvg).
# Chọn librsvg vì cài một lệnh, không cần Python/Cairo, và hỗ trợ fill-rule evenodd như README yêu cầu.
set -euo pipefail
cd "$(dirname "$0")/../.."
command -v rsvg-convert >/dev/null || { echo "Thiếu rsvg-convert: brew install librsvg"; exit 1; }
S=assets/icon/svg; O=assets/icon/png
mkdir -p "$O/store"
r() { rsvg-convert -w "$3" -h "$3" "$S/$1.svg" -o "$O/$2.png"; }
r bestmemo-icon        bestmemo-icon-1024        1024
r bestmemo-icon-dev    bestmemo-icon-dev-1024    1024
r ios-dark             ios-dark-1024             1024
r ios-tinted           ios-tinted-1024           1024
r android-foreground   android-foreground-432    432
r android-background   android-background-432    432
r android-background-dev android-background-dev-432 432
r android-monochrome   android-monochrome-432    432
r bestmemo-icon        store/app-store-1024      1024
r bestmemo-icon        store/google-play-512     512
# Icon đầy đủ và ảnh cửa hàng không được có kênh alpha.
for f in bestmemo-icon-1024 bestmemo-icon-dev-1024 store/app-store-1024 store/google-play-512; do
  python3 -I - "$O/$f.png" <<'PY'
import struct, sys
d = open(sys.argv[1], 'rb').read()
ct = d[25]  # colour type: 4 và 6 có alpha
if ct in (4, 6) or b'tRNS' in d:
    sys.exit(f"{sys.argv[1]} có kênh alpha")
PY
done
echo "OK: PNG ở $O"

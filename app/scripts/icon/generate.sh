#!/usr/bin/env bash
# Sinh lại toàn bộ icon: SVG -> PNG -> bộ icon iOS/Android cho dev, staging, prod.
set -euo pipefail
cd "$(dirname "$0")/../.."
./scripts/icon/render_icons.sh
dart run flutter_launcher_icons   # đọc mọi flutter_launcher_icons-<flavor>.yaml

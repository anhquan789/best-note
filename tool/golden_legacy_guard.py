#!/usr/bin/env python3
"""Bánh cóc cho app/test/support/golden_legacy.json (Q184, #528).

So bản trong HEAD với bản ở nhánh gốc: cấm thêm ảnh mới vào danh sách, cấm nới ngưỡng của ảnh đang có.
Chỉ được xóa ảnh (khi đã sinh lại trên CI) hoặc siết ngưỡng.
Dùng: python3 tool/golden_legacy_guard.py <base-ref> [--file đường/dẫn]
"""
import json
import subprocess
import sys

PATH = "app/test/support/golden_legacy.json"


def check(old, new):
    errors = []
    for key, limit in new.items():
        if key not in old:
            errors.append(f"không được thêm ảnh mới vào danh sách cũ: {key} (sinh golden mới trên CI, ngưỡng chặt)")
        elif limit > old[key]:
            errors.append(f"không được nới ngưỡng: {key} {old[key]} -> {limit}")
    return errors


def base_json(ref, path):
    p = subprocess.run(["git", "show", f"{ref}:{path}"], capture_output=True, text=True)
    return json.loads(p.stdout) if p.returncode == 0 else None


def main(argv):
    if len(argv) < 2:
        print(__doc__)
        return 2
    path = argv[argv.index("--file") + 1] if "--file" in argv else PATH
    old = base_json(argv[1], path)
    if old is None:
        print("Nhánh gốc chưa có danh sách: bỏ qua.")
        return 0
    new = json.load(open(path))
    errors = check(old, new)
    for e in errors:
        print("LỖI:", e)
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))

#!/usr/bin/env python3
"""Đổi project Firebase của dự án bằng MỘT lệnh (repo công khai: chỉ ghi tên project, không bao giờ ghi khóa/bí mật).

  python3 tool/set_firebase_project.py <project-id> [--dry-run] [--root <thư mục>]

Đổi tên project cũ (đọc từ `.firebaserc` mục `default`) sang <project-id> ở: `.firebaserc` (default/dev/staging), lệnh `--project ...`
và tên project trong tài liệu, chú thích, test needle (md, py, sh, ts, yml; không đụng app/lib: chú thích trong đó sửa cùng PR đổi firebase_options).
KHÔNG đụng: `app/lib/firebase_options_*.dart` (FlutterFire sinh cho project mới: appId, khóa API công khai, client ID), `app/test`
(kiểm giá trị trong firebase_options), lịch sử (`docs/features`, `docs/tickets`, `docs/BACKLOG.md`). Chạy lại thì không đổi gì thêm."""
import argparse
import json
import os
import pathlib
import re
import sys

SKIP_DIRS = {".git", "node_modules", "build", ".dart_tool", "coverage", "lib/ios", "Pods"}
SKIP_PREFIXES = ("docs/features/", "docs/tickets/", "app/lib/firebase_options_", "app/test/", "docs/BACKLOG.md", "tool/tests/set_firebase_project_test.py", "tool/set_firebase_project.py")
EXTS = {".md", ".py", ".sh", ".ts", ".yml", ".yaml"}
ID_RE = re.compile(r"^[a-z][a-z0-9-]{4,28}[a-z0-9]$")  # quy tắc project ID của Google: 6-30 ký tự, chữ thường/số/gạch, bắt đầu bằng chữ


def files(root: pathlib.Path):
    for dirpath, dirs, names in os.walk(root):
        dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
        for n in names:
            p = pathlib.Path(dirpath) / n
            rel = p.relative_to(root).as_posix()
            if rel.startswith(SKIP_PREFIXES) or p.suffix not in EXTS:
                continue
            yield rel, p


def main(argv):
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("project_id")
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("--root", default=str(pathlib.Path(__file__).resolve().parents[1]))
    a = ap.parse_args(argv)
    if not ID_RE.match(a.project_id) or a.project_id.startswith("aiza"):
        print(f"project-id không hợp lệ: {a.project_id!r} (6-30 ký tự, chữ thường/số/gạch ngang, bắt đầu bằng chữ)", file=sys.stderr)
        return 2
    root = pathlib.Path(a.root)
    rc_path = root / ".firebaserc"
    rc = json.loads(rc_path.read_text())
    old = rc["projects"]["default"]
    changed = []
    if old != a.project_id or set(rc["projects"].values()) != {a.project_id}:
        rc["projects"] = {k: a.project_id for k in rc["projects"]}
        changed.append((".firebaserc", lambda: rc_path.write_text(json.dumps(rc, indent=2) + "\n")))
    pat = re.compile(r"(?<![\w-])" + re.escape(old) + r"(?![\w-])")
    if old != a.project_id:
        for rel, p in files(root):
            text = p.read_text()
            if pat.search(text):
                changed.append((rel, (lambda p=p, text=text: p.write_text(pat.sub(a.project_id, text)))))
    if not changed:
        print("không có gì để đổi")
        return 0
    for rel, _ in changed:
        print(("sẽ đổi: " if a.dry_run else "đã đổi: ") + rel)
    if not a.dry_run:
        for _, fn in changed:
            fn()
        print(f"Xong: {old} → {a.project_id}. Còn lại (làm tay): `flutterfire configure` để sinh lại app/lib/firebase_options_*.dart cho project mới.")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

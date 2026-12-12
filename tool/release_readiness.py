#!/usr/bin/env python3
"""Liệt kê các BLOCKER còn lại của PR release (`staging -> main`), thay cho việc kiểm tay mỗi vòng (không cần Flutter).

(a) `teamnotes.example` (tên miền giả) còn trong `app/lib` và các tệp cấu hình của `app/` (bỏ test, build, coverage): số lần và `tệp:dòng`.
(b) số phiên bản ở `app/pubspec.yaml` (phần trước dấu `+`) so với mục mới nhất của `app/lib/features/settings/release_notes.dart`.
(c) số mục của mục mới nhất ở `release_notes.dart` so với số chức năng trong `docs/release-notes-draft.md` (do `tool/release_notes_draft.py` sinh,
    chỉ đếm các mục ngoài phần "Nội bộ"): "Có gì mới" ít mục hơn số chức năng đã merge kể từ lần phát hành là blocker.
Thoát mã 1 khi còn blocker, 0 khi sạch. Công cụ chỉ báo cáo: KHÔNG sửa `release_notes.dart`, KHÔNG đổi tên miền và KHÔNG nối vào CI chặn PR.

Chạy (từ gốc kho): python3 tool/release_readiness.py
"""
import argparse
import os
import re
import sys
from dataclasses import dataclass

FAKE_DOMAIN = "teamnotes.example"
SKIP_DIRS = {"test", "build", ".dart_tool", "coverage", "Pods", ".gradle", "tool_shots", ".idea", "node_modules"}
CONFIG_EXT = {".yaml", ".yml", ".json", ".xml", ".plist", ".gradle", ".kts", ".properties", ".xcconfig", ".entitlements", ".dart", ".arb", ".md", ".txt"}


@dataclass
class Blocker:
    code: str
    title: str
    detail: str


def _read(path):
    try:
        with open(path, encoding="utf-8") as f:
            return f.read()
    except (OSError, UnicodeDecodeError):
        return None


def fake_domain_hits(root):
    """[(tệp tương đối, dòng)] mọi chỗ còn `teamnotes.example` trong app/ (bỏ test và thư mục sinh ra)."""
    app = os.path.join(root, "app")
    hits = []
    for base, dirs, files in os.walk(app):
        dirs[:] = sorted(d for d in dirs if d not in SKIP_DIRS)
        for name in sorted(files):
            if os.path.splitext(name)[1] not in CONFIG_EXT:
                continue
            p = os.path.join(base, name)
            text = _read(p)
            if text is None:
                continue
            rel = os.path.relpath(p, root)
            for n, line in enumerate(text.split("\n"), 1):
                if FAKE_DOMAIN in line:
                    hits.append((rel, n))
    return hits


def pubspec_version(root):
    text = _read(os.path.join(root, "app", "pubspec.yaml"))
    if text is None:
        return None
    m = re.search(r"^version:\s*([^\s+#]+)", text, re.M)
    return m.group(1) if m else None


def latest_release_note(root):
    """(phiên bản, số mục) của ReleaseNote đầu tiên (mới nhất) trong release_notes.dart, hoặc None."""
    text = _read(os.path.join(root, "app", "lib", "features", "settings", "release_notes.dart"))
    if text is None:
        return None
    m = re.search(r"ReleaseNote\(\s*version:\s*'([^']+)'(.*?)\)\s*,\s*\n", text, re.S)
    if not m:
        return None
    return m.group(1), len(re.findall(r"\bl\.\w+", m.group(2)))


def draft_feature_count(root):
    text = _read(os.path.join(root, "docs", "release-notes-draft.md"))
    if text is None:
        return None
    body = re.split(r"^## Nội bộ", text, flags=re.M)[0]
    return len(re.findall(r"_\(nguồn:", body))


def check(root):
    out = []
    hits = fake_domain_hits(root)
    if hits:
        shown = ", ".join(f"{f}:{n}" for f, n in hits[:12]) + (f", … (+{len(hits) - 12})" if len(hits) > 12 else "")
        out.append(Blocker("domain", "tên miền giả còn trong app", f"`{FAKE_DOMAIN}` còn {len(hits)} lần: {shown}"))

    pv, note = pubspec_version(root), latest_release_note(root)
    if pv is None:
        out.append(Blocker("version", "không đọc được phiên bản", "thiếu `version:` ở app/pubspec.yaml"))
    elif note is None:
        out.append(Blocker("version", "không đọc được mục mới nhất của Có gì mới", "thiếu ReleaseNote ở release_notes.dart"))
    elif note[0] != pv:
        out.append(Blocker("version", "phiên bản lệch", f"pubspec = {pv}, mục mới nhất của release_notes.dart = {note[0]}"))

    drafts = draft_feature_count(root)
    if drafts is None:
        out.append(Blocker("notes", "không đọc được bản nháp Có gì mới", "thiếu docs/release-notes-draft.md (chạy tool/release_notes_draft.py)"))
    elif note is not None and note[1] < drafts:
        out.append(Blocker("notes", "Có gì mới cũ hơn các chức năng đã merge", f"mục mới nhất có {note[1]} mục, bản nháp có {drafts} chức năng kể từ lần phát hành"))
    return out


def main(argv=None):
    here = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--root", default=here)
    args = ap.parse_args(argv)
    blockers = check(args.root)
    if not blockers:
        print("release-readiness: sạch, không còn blocker.")
        return 0
    print(f"release-readiness: còn {len(blockers)} blocker")
    for b in blockers:
        print(f"BLOCKER [{b.code}] {b.title}: {b.detail}")
    return 1


if __name__ == "__main__":
    sys.exit(main())

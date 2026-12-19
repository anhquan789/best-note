#!/usr/bin/env python3
"""Đối chiếu màn hình prototype (manifest.js) với app: màn nào có mã SCR-* xuất hiện trong app/lib, app/test hoặc docs/features.

Dùng: python3 tool/screen_coverage.py [--todo]   (--todo: chỉ liệt kê màn chưa thấy trong app)
Heuristic: một màn "có" khi mã SCR-* được nhắc trong chú thích/test/tài liệu của app. Khi làm màn nào, ghi mã SCR-* của nó
vào chú thích đầu widget và vào docs/features/<tên>/README.md để công cụ này nhận ra. Có thể sai (báo thiếu hoặc thừa): xác minh bằng mắt.
"""
import collections, json, pathlib, re, subprocess, sys

root = pathlib.Path(__file__).resolve().parent.parent
src = (root / 'design/prototype/assets/js/manifest.js').read_text(encoding='utf-8')
manifest = json.loads(src[src.index('{'):src.rindex('}') + 1])
found = set()
for d in ('app/lib', 'app/test', 'docs/features'):
    p = root / d
    if p.exists():
        for f in p.rglob('*'):
            if f.is_file() and f.suffix in ('.dart', '.md'):
                found.update(re.findall(r'SCR-[A-Z0-9-]+', f.read_text(encoding='utf-8', errors='ignore')))
todo_only = '--todo' in sys.argv
areas = collections.defaultdict(list)
for k, v in sorted(manifest.items()):
    areas[v['area']].append((k, v))
total = done = 0
for area, items in sorted(areas.items()):
    d = sum(1 for k, _ in items if k in found)
    total += len(items); done += d
    print(f'## {area}: {d}/{len(items)}')
    for k, v in items:
        if todo_only and k in found:
            continue
        print(f"  [{'x' if k in found else ' '}] {k} ({v['priority']}) {v['title']}")
print(f'\nTổng: {done}/{total} màn có dấu vết trong app')

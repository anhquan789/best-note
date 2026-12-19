#!/usr/bin/env python3
"""Sinh mục lục `docs/features/README.md` từ phần đầu của `docs/features/*/README.md` (không cần Flutter).

Mỗi dòng: thư mục, tiêu đề (dòng `# ` đầu tiên), gói WP (`Gói: WP-..` trong khối trích dẫn `> ` ngay dưới tiêu đề) và các màn `SCR-*`
trong cùng khối trích dẫn đó. Thiếu chỗ nào thì để trống, KHÔNG suy diễn từ thân bài. Sắp theo tên thư mục; chỉ thư mục có README.md.

Chạy (từ gốc kho): python3 tool/features_index.py        # ghi docs/features/README.md
Tệp xuất là sản phẩm sinh ra: đừng sửa tay, hãy sửa README của feature rồi chạy lại. Có test giữ cho mục lục luôn khớp (tool/tests/features_index_test.py).
"""
import argparse
import os
import re
from dataclasses import dataclass, field

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
DEFAULT_DIR = os.path.join(ROOT, "docs", "features")

_WP = re.compile(r"Gói:\s*(WP-\d+(?:/WP-\d+)*)")
_SCR = re.compile(r"SCR-[A-Z0-9]+(?:-[A-Z0-9]+)*")


@dataclass
class Entry:
    name: str
    title: str
    wp: str
    screens: list = field(default_factory=list)


def parse_readme(name, text):
    lines = text.splitlines()
    title = ""
    i = 0
    for i, l in enumerate(lines):
        if l.startswith("# "):
            title = l[2:].strip()
            break
    else:
        return Entry(name, "", "", [])
    # Khối trích dẫn đầu tiên ngay sau tiêu đề (bỏ dòng trống), dừng ở dòng không bắt đầu bằng `>`.
    j = i + 1
    while j < len(lines) and not lines[j].strip():
        j += 1
    quote = []
    while j < len(lines) and lines[j].startswith(">"):
        quote.append(lines[j])
        j += 1
    block = "\n".join(quote)
    m = _WP.search(block)
    screens = []
    for s in _SCR.findall(block):
        if s not in screens:
            screens.append(s)
    return Entry(name, title, m.group(1) if m else "", screens)


def _cell(s):
    return s.replace("|", "\\|")


def render_row(e):
    scr = ", ".join(f"`{s}`" for s in e.screens)
    return f"| [{e.name}]({e.name}/README.md) | {_cell(e.title)} | {e.wp} | {scr} |"


def generate(features_dir=DEFAULT_DIR):
    entries = []
    for name in sorted(os.listdir(features_dir)):
        p = os.path.join(features_dir, name, "README.md")
        if os.path.isfile(p):
            with open(p, encoding="utf-8") as f:
                entries.append(parse_readme(name, f.read()))
    out = [
        "# Mục lục tài liệu chức năng",
        "",
        "> Tệp này SINH RA từ phần đầu của `docs/features/*/README.md` bằng `python3 tool/features_index.py`; đừng sửa tay ở đây.",
        "> Mỗi dòng đọc từ chính README (tiêu đề, `Gói:`, `SCR-*` trong khối trích dẫn đầu); chỗ nào README không ghi thì để trống. Mẫu viết README: [`_TEMPLATE.md`](_TEMPLATE.md).",
        "",
        f"Tổng: {len(entries)} thư mục chức năng.",
        "",
        "| Thư mục | Tiêu đề | Gói | Màn |",
        "|---|---|---|---|",
    ]
    out += [render_row(e) for e in entries]
    return "\n".join(out) + "\n"


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--features-dir", default=DEFAULT_DIR)
    ap.add_argument("--out", default=os.path.join(DEFAULT_DIR, "README.md"))
    a = ap.parse_args(argv)
    text = generate(a.features_dir)
    with open(a.out, "w", encoding="utf-8") as f:
        f.write(text)
    print(f"đã ghi {a.out}")


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Kiểm khuôn của `docs/BACKLOG.md` (không cần Flutter): BACKLOG do Tech Lead sửa tay mỗi vòng nên dễ lệch.

Mục 3 (hàng đợi, bảng markdown `| # | Nhánh | Nội dung | Nghiệm thu |`):
  - mã `Qnn` không trùng và tăng dần theo thứ tự hàng;
  - mỗi hàng có đủ 4 cột (mã, nhánh, mô tả, nghiệm thu) và không cột nào trống (dấu `|` trong cặp backtick không tách cột);
  - tên nhánh (trong backtick) bắt đầu bằng `feat/`, `fix/`, `chore/`, `test/`, `perf/` hoặc `docs/`.
Mục 4 (gói công việc): mã `Qnn` đang nằm ở mục 3 không được ghi là `xong Qnn` (đã xong thì phải ra khỏi hàng đợi, và ngược lại).

Chạy (từ gốc kho): python3 tool/backlog_lint.py        # exit 1 nếu có lỗi, in từng lỗi theo dòng
                    python3 tool/backlog_lint.py --file đường/dẫn.md
"""
import argparse
import os
import re
import sys

PREFIXES = ("feat/", "fix/", "chore/", "test/", "perf/", "docs/")
CODE = re.compile(r"^Q(\d+)$")
DONE = re.compile(r"\bxong\s+(Q\d+)\b")


def split_row(line):
    """Tách một hàng bảng thành các ô; dấu `|` nằm trong cặp backtick hoặc đã thoát `\\|` không tách."""
    s = line.strip()
    if s.startswith("|"):
        s = s[1:]
    if s.endswith("|") and not s.endswith("\\|"):
        s = s[:-1]
    cells, cur, tick = [], [], False
    i = 0
    while i < len(s):
        c = s[i]
        if c == "\\" and s[i + 1:i + 2] == "|":
            cur.append("|")
            i += 2
            continue
        if c == "`":
            tick = not tick
        if c == "|" and not tick:
            cells.append("".join(cur).strip())
            cur = []
        else:
            cur.append(c)
        i += 1
    cells.append("".join(cur).strip())
    return cells


def _section(text, number):
    """(dòng đầu, nội dung) của mục `## <number>.`; None nếu không có."""
    lines = text.split("\n")
    start = next((i for i, l in enumerate(lines) if re.match(rf"^##\s+{number}\.", l)), None)
    if start is None:
        return None
    end = next((i for i in range(start + 1, len(lines)) if lines[i].startswith("## ")), len(lines))
    return start + 1, lines[start + 1:end]


def lint(text):
    errors = []
    sec3 = _section(text, 3)
    if sec3 is None:
        return ["không thấy mục `## 3.` (hàng đợi hiện tại)"]
    first, body = sec3
    queued, last = [], 0
    for off, line in enumerate(body):
        n = first + off + 1
        if not line.lstrip().startswith("|"):
            continue
        cells = split_row(line)
        if cells and cells[0] == "#":
            continue
        if cells and set("".join(cells)) <= set("-: "):
            continue
        code = cells[0] if cells else ""
        label = code or "?"
        if len(cells) != 4:
            errors.append(f"dòng {n}: hàng {label} phải có đủ 4 cột (mã, nhánh, nội dung, nghiệm thu), đang có {len(cells)}")
            continue
        m = CODE.match(code)
        if not m:
            errors.append(f"dòng {n}: mã `{code}` không phải dạng Qnn")
            continue
        num = int(m.group(1))
        if code in queued:
            errors.append(f"dòng {n}: mã {code} bị trùng trong hàng đợi")
        elif num <= last:
            errors.append(f"dòng {n}: mã {code} phải tăng dần (đứng sau Q{last})")
        queued.append(code)
        last = max(last, num)
        for i, name in enumerate(("mã", "nhánh", "nội dung", "nghiệm thu")):
            if not cells[i]:
                errors.append(f"dòng {n}: hàng {code} có cột {name} trống")
        branch = cells[1].strip("`").strip()
        if not branch.startswith(PREFIXES):
            errors.append(f"dòng {n}: nhánh `{branch}` của {code} phải bắt đầu bằng {', '.join(PREFIXES)}")
    sec4 = _section(text, 4)
    if sec4:
        f4, b4 = sec4
        for off, line in enumerate(b4):
            for m in DONE.finditer(line):
                if m.group(1) in queued:
                    errors.append(f"dòng {f4 + off + 1}: {m.group(1)} còn trong hàng đợi (mục 3) nhưng mục 4 ghi `xong {m.group(1)}`")
    return errors


def main(argv=None):
    here = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--file", default=os.path.join(here, "docs", "BACKLOG.md"))
    args = ap.parse_args(argv)
    with open(args.file, encoding="utf-8") as f:
        errors = lint(f.read())
    if not errors:
        print("backlog-lint: sạch.")
        return 0
    print(f"backlog-lint: {len(errors)} lỗi")
    for e in errors:
        print("  " + e)
    return 1


if __name__ == "__main__":
    sys.exit(main())

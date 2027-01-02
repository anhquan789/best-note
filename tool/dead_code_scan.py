#!/usr/bin/env python3
"""Tìm mã chết trong app/lib (không cần Flutter): biểu tượng công khai (lớp, enum, mixin, typedef, hàm, hằng, hàm/hằng static)
và khóa ARB không có tham chiếu nào ngoài chính tệp định nghĩa và test.

Phân loại (chú thích // bị bỏ qua khi đếm nên nhắc tên trong chú thích không tính là dùng):
  unused         không tham chiếu ở đâu cả (kể cả test) -> ứng viên xóa
  test_only      chỉ test tham chiếu -> mã chết thật nếu test chỉ kiểm chính nó (xóa cả hai) hoặc giữ có lý do
  file_internal  chỉ dùng trong chính tệp định nghĩa -> có thể đổi sang private (thông tin, không báo lỗi)
Bỏ qua: extension có tên (dùng ngầm qua lời gọi phương thức, không đếm được bằng tên), tên bắt đầu bằng '_', `main`, mã sinh (*.g.dart, app_localizations*.dart), khai báo có @visibleForTesting/@override.
Ngoại lệ cố ý giữ (mã đã có test nhưng chưa nối vào màn; mỗi dòng ghi gói WP và điều kiện mở khóa, kiểm bằng --require-wp) ghi ở tool/dead_code_allow.txt: mỗi dòng
`tên  # lý do`; thiếu lý do là lỗi; tên không còn tồn tại là "cũ", tên đã được mã lib khác dùng là "thừa" (needless_allow): đều báo.

Chạy: python3 tool/dead_code_scan.py            # in báo cáo
      python3 tool/dead_code_scan.py --check    # exit 1 nếu còn unused/unused_arb, ngoại lệ cũ (stale) hoặc ngoại lệ thừa (needless)
"""
import argparse
import json
import os
import re
import sys
from collections import Counter
from dataclasses import dataclass

TOKEN = re.compile(r"[A-Za-z_$][\w$]*")
KEYWORDS = {"import", "export", "part", "library", "class", "enum", "mixin", "typedef", "extension", "const", "final", "var", "late", "abstract", "sealed", "static", "return", "if", "else", "for", "while", "switch", "case", "new", "await", "throw", "in", "is", "as"}
SKIP_ANNOTATIONS = ("@visibleForTesting", "@override", "@pragma")
GENERATED = re.compile(r"(\.g\.dart|\.freezed\.dart|app_localizations[\w]*\.dart)$")

RE_CLASS = re.compile(r"^(?:(?:abstract|sealed|final|base|interface|mixin)\s+)*(?:class|enum|mixin)\s+(\w+)")
RE_TYPEDEF = re.compile(r"^typedef\s+(\w+)")
RE_FUNC = re.compile(r"^(?:external\s+)?(?:[\w<>?,\[\]]+(?:<[^()]*>)?\??\s+)+?(\w+)\s*(?:<[^>(]*>)?\s*\(")
RE_CONST = re.compile(r"^(?:const|final|var)\s+(?:(?:[\w<>?,\[\] ]+?)\s+)?(\w+)\s*=")
RE_STATIC = re.compile(r"^\s+static\s+(?:const\s+|final\s+)?(?:(?:[\w<>?,\[\] ]+?)\s+)?(\w+)\s*(?:=|\(|;|<)")


@dataclass
class Symbol:
    name: str
    kind: str
    file: str
    line: int
    reason: str = ""


def strip_comment(line):
    """Bỏ phần // ngoài chuỗi."""
    quote = None
    i = 0
    while i < len(line):
        c = line[i]
        if quote:
            if c == "\\":
                i += 2
                continue
            if c == quote:
                quote = None
        elif c in "'\"":
            quote = c
        elif c == "/" and line[i:i + 2] == "//":
            return line[:i]
        i += 1
    return line


def read_lines(path):
    with open(path, encoding="utf-8") as f:
        return [strip_comment(l.rstrip("\n")) for l in f]


def dart_files(base):
    out = []
    for d, _, fs in os.walk(base):
        for n in sorted(fs):
            if n.endswith(".dart"):
                out.append(os.path.join(d, n))
    return sorted(out)


def tokens(lines):
    c = Counter()
    for l in lines:
        c.update(TOKEN.findall(l))
    return c


def body_span(lines, start):
    """[start, end] (chỉ số dòng) của thân khai báo bắt đầu ở start bằng đếm ngoặc nhọn; không có thân thì chỉ dòng đó."""
    depth, seen = 0, False
    for i in range(start, len(lines)):
        for ch in lines[i]:
            if ch == "{":
                depth += 1
                seen = True
            elif ch == "}":
                depth -= 1
        if seen and depth <= 0:
            return start, i
        if not seen and lines[i].rstrip().endswith(";"):
            return start, i
    return start, len(lines) - 1


def declarations(lines):
    """(tên, loại, chỉ số dòng) của các khai báo công khai cần xét trong một tệp."""
    out = []
    for i, line in enumerate(lines):
        if not line.strip():
            continue
        annotations = [line]
        j = i - 1
        while j >= 0 and lines[j].strip().startswith("@"):  # chú giải đứng ngay phía trên chỉ áp cho khai báo này
            annotations.append(lines[j])
            j -= 1
        if any(a in " ".join(annotations) for a in SKIP_ANNOTATIONS):
            continue
        found = None
        if not line[0].isspace():
            for kind, rx in (("class", RE_CLASS), ("typedef", RE_TYPEDEF)):
                m = rx.match(line)
                if m:
                    found = (m.group(1), kind)
                    break
            if not found:
                first = line.split()[0] if line.split() else ""
                if first not in KEYWORDS or first in ("const", "final", "var"):
                    m = RE_CONST.match(line)
                    if m:
                        found = (m.group(1), "const")
                    elif first not in KEYWORDS:
                        m = RE_FUNC.match(line)
                        if m:
                            found = (m.group(1), "function")
        else:
            m = RE_STATIC.match(line)
            if m:
                found = (m.group(1), "static")
        if found and not found[0].startswith("_") and found[0] != "main" and found[0] not in KEYWORDS:
            out.append((found[0], found[1], i))
    return out


def load_allow(path):
    allow = {}
    with open(path, encoding="utf-8") as f:
        for n, raw in enumerate(f, 1):
            s = raw.strip()
            if not s or s.startswith("#"):
                continue
            name, _, reason = s.partition("#")
            name, reason = name.strip(), reason.strip()
            if not name or not reason:
                raise ValueError(f"{path}:{n}: ngoại lệ phải có dạng `tên  # lý do` (thiếu lý do)")
            allow[name] = reason
    return allow


def scan(root, allow=None):
    allow = allow or {}
    lib = os.path.join(root, "app", "lib")
    test = os.path.join(root, "app", "test")
    lib_files = dart_files(lib)
    test_files = dart_files(test) if os.path.isdir(test) else []
    lib_lines = {f: read_lines(f) for f in lib_files}
    lib_tok = {f: tokens(l) for f, l in lib_lines.items()}
    test_tok = Counter()
    for f in test_files:
        test_tok.update(tokens(read_lines(f)))
    total_lib = Counter()
    for c in lib_tok.values():
        total_lib.update(c)

    res = {k: [] for k in ("unused", "test_only", "file_internal", "unused_arb", "test_only_arb", "allowed", "stale_allow", "needless_allow")}
    seen_names = set()

    def classify(sym, other, self_refs, tests):
        seen_names.add(sym.name)
        if sym.name in allow:
            sym.reason = allow[sym.name]
            res["allowed"].append(sym)
            if other > 0:  # đã được tệp lib khác dùng: không còn cần ngoại lệ
                res["needless_allow"].append(sym)
            return
        if other > 0:
            return
        if self_refs > 0:
            res["file_internal"].append(sym)
        elif tests > 0:
            res["test_only"].append(sym)
        else:
            res["unused"].append(sym)

    for f in lib_files:
        if GENERATED.search(f):
            continue
        rel = os.path.relpath(f, root)
        lines = lib_lines[f]
        for name, kind, idx in declarations(lines):
            other = total_lib[name] - lib_tok[f][name]
            if kind in ("class", "typedef"):
                a, b = body_span(lines, idx)
                outside = tokens(lines[:a] + lines[b + 1:])[name]
                self_refs = outside
            else:
                self_refs = lib_tok[f][name] - 1
            classify(Symbol(name, kind, rel, idx + 1), other, max(self_refs, 0), test_tok[name])

    # Khóa ARB: tham chiếu trong lib (trừ mã sinh) và test.
    arb = os.path.join(lib, "l10n", "app_vi.arb")
    if os.path.isfile(arb):
        with open(arb, encoding="utf-8") as fh:
            keys = [k for k in json.load(fh) if not k.startswith("@")]
        used = Counter()
        for f in lib_files:
            if not GENERATED.search(f):
                used.update(lib_tok[f])
        for line_no, key in enumerate(keys, 1):
            sym = Symbol(key, "arb", os.path.relpath(arb, root), line_no)
            seen_names.add(key)
            if key in allow:
                sym.reason = allow[key]
                res["allowed"].append(sym)
                if used[key] > 0:  # khóa ARB đã được mã lib dùng: không còn cần ngoại lệ
                    res["needless_allow"].append(sym)
            elif used[key] == 0:
                (res["test_only_arb"] if test_tok[key] > 0 else res["unused_arb"]).append(sym)

    res["stale_allow"] = sorted(n for n in allow if n not in seen_names)
    return res


def render(res):
    lines = []

    def block(title, items):
        lines.append(f"## {title} ({len(items)})")
        for s in items:
            lines.append(f"- {s.name} [{s.kind}] {s.file}:{s.line}" + (f"  # {s.reason}" if s.reason else ""))
        lines.append("")

    block("unused: không tham chiếu ở đâu (ứng viên xóa)", res["unused"])
    block("test_only: chỉ test tham chiếu", res["test_only"])
    block("unused_arb: khóa ARB không dùng", res["unused_arb"])
    block("test_only_arb: khóa ARB chỉ test dùng", res["test_only_arb"])
    block("allowed: cố ý giữ (danh sách ngoại lệ)", res["allowed"])
    lines.append(f"## file_internal: chỉ dùng trong chính tệp, có thể đổi sang private ({len(res['file_internal'])})")
    for s in res["file_internal"]:
        lines.append(f"- {s.name} [{s.kind}] {s.file}:{s.line}")
    lines.append("")
    if res["needless_allow"]:
        lines.append(f"## needless_allow: ngoại lệ đã được dùng ở mã không phải test, không còn cần ({len(res['needless_allow'])})")
        lines += [f"- {s.name} [{s.kind}] {s.file}:{s.line}" for s in res["needless_allow"]]
        lines.append("")
    if res["stale_allow"]:
        lines.append(f"## stale_allow: ngoại lệ không còn tên tương ứng ({len(res['stale_allow'])})")
        lines += [f"- {n}" for n in res["stale_allow"]]
        lines.append("")
    return "\n".join(lines)


def main(argv=None):
    here = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--root", default=here)
    ap.add_argument("--allow", default=None, help="mặc định <root>/tool/dead_code_allow.txt nếu có")
    ap.add_argument("--check", action="store_true", help="exit 1 nếu còn unused/unused_arb, ngoại lệ cũ (stale) hoặc ngoại lệ thừa (needless)")
    ap.add_argument("--require-wp", action="store_true", help="mỗi ngoại lệ phải ghi gói WP (WP-nn) trong lý do; thiếu thì exit 1")
    args = ap.parse_args(argv)
    if not os.path.isdir(os.path.join(args.root, "app", "lib")):
        print(f"dead-code-scan: không thấy {os.path.join(args.root, 'app', 'lib')}", file=sys.stderr)
        return 2
    allow_path = args.allow or os.path.join(args.root, "tool", "dead_code_allow.txt")
    try:
        allow = load_allow(allow_path) if os.path.isfile(allow_path) else {}
    except ValueError as e:
        print(f"dead-code-scan: {e}", file=sys.stderr)
        return 2
    res = scan(args.root, allow)
    print(render(res))
    if args.require_wp:
        missing = sorted(n for n, r in allow.items() if not re.search(r"\bWP-\d{2}\b", r))
        if missing:
            print("dead-code-scan: ngoại lệ thiếu gói WP trong lý do: " + ", ".join(missing), file=sys.stderr)
            return 1
    if args.check and (res["unused"] or res["unused_arb"] or res["stale_allow"] or res["needless_allow"]):
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())

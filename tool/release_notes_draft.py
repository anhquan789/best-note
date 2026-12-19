#!/usr/bin/env python3
"""Sinh BẢN NHÁP mục "Có gì mới" từ docs/features/*/README.md (không cần Flutter).

Lấy các thư mục `docs/features/<tên>` đã vào staging kể từ main (dùng git), chỉ giữ chức năng người dùng thấy (nhánh `feat/` hoặc `fix/`,
hoặc README không ghi nhánh), nhóm theo gói công việc (tên gói lấy từ docs/BACKLOG.md), mỗi mục MỘT câu lấy từ chính README (đoạn mô tả đầu,
nếu không có thì mục "Thay đổi", nếu câu chứa tên mã/đường dẫn thì dùng tiêu đề), bỏ mọi tên nội bộ (Q.., WP-.., PR, #.., SCR-.., lát ..).
Không bịa mục: thư mục không có README hoặc là test/chore chỉ được liệt kê ở cuối ("Nội bộ"). Mỗi dòng kèm thư mục nguồn.

Chạy: python3 tool/release_notes_draft.py              # ghi docs/release-notes-draft.md
Chủ dự án duyệt và chỉnh bản nháp, rồi mới đưa vào ARB và app/lib/features/settings/release_notes.dart (PR riêng); script KHÔNG sửa hai nơi đó.
"""
import argparse
import os
import re
import subprocess
import sys

INTERNAL = re.compile(r"\bQ\d+\b|WP-\d+|SCR-[A-Z0-9-]+|\bPR\b|#\d+|\blát\s*\d+|\bđợt\s*\d+", re.IGNORECASE)
PAREN = re.compile(r"\s*\([^()]*\)")


def sanitize(text):
    """Bỏ nhóm ngoặc đơn có tên nội bộ, rồi các tên nội bộ còn sót, dấu backtick và khoảng trắng thừa."""
    def drop(m):
        return "" if INTERNAL.search(m.group(0)) else m.group(0)

    t = PAREN.sub(drop, text)
    t = INTERNAL.sub("", t).replace("`", "")
    t = re.sub(r"\s+", " ", t)
    t = re.sub(r"\s+([.,;:])", r"\1", t).strip(" ,;:-—")
    return t


TECH = re.compile(r"ErrCode|\bARB\b|Drift|Riverpod|\bprovider\b|\bintl\b|\bAPI\b|golden|ErrorWidget|RRULE|Firebase|\bJSON\b|\bUUID\b|\bUTC\b|\btoken\b", re.IGNORECASE)


def looks_internal(text):
    return bool(re.search(r"\.dart|\.sh\b|\.py\b|\w/\w|[a-z][A-Z]\w|\w_\w|\blib\b|\btest\b", text))


def first_sentence(text):
    text = text.strip()
    m = re.match(r"(.+?[.!?])(?:\s|$)", text)
    s = m.group(1) if m else text
    return s if len(s) <= 180 else s[:177].rstrip() + "…"


def clean_title(title):
    t = re.sub(r"^Q\d+[^:]*:\s*", "", title.strip())
    t = sanitize(t)
    return (t[:1].upper() + t[1:]) if t else t


def parse_readme(path):
    with open(path, encoding="utf-8") as f:
        lines = f.read().split("\n")
    title = next((l[2:].strip() for l in lines if l.startswith("# ")), "")
    head = "\n".join(lines[:12])
    br = re.search(r"Nhánh:\s*`([^`]+)`", head)
    wp = re.search(r"\bWP-(\d{2})\b", head)
    para, bullet, in_change = "", "", False
    seen_h1 = False
    for l in lines:
        if l.startswith("# "):
            seen_h1 = True
            continue
        if l.startswith("## "):
            in_change = l.lower().startswith("## thay đổi")
            if para:
                pass
            continue
        s = l.strip()
        if not s or s.startswith(">") or s.startswith("|") or s.startswith("!") or s.startswith("```"):
            continue
        if s.startswith(("- ", "* ")):
            if in_change and not bullet:
                bullet = s[2:].strip()
            continue
        if seen_h1 and not para and not in_change:
            para = s
    return {"title": title, "branch": br.group(1) if br else "", "wp": wp.group(1) if wp else "", "para": para, "bullet": bullet}


def wp_titles(root):
    titles = {}
    path = os.path.join(root, "docs", "BACKLOG.md")
    if not os.path.isfile(path):
        return titles
    with open(path, encoding="utf-8") as f:
        for l in f:
            m = re.match(r"^- \[.\] \*\*WP-(\d{2})\*\*\s*(.*)$", l.strip())
            if not m:
                continue
            rest = m.group(2)
            while True:  # bỏ mọi ngoặc đơn, kể cả lồng nhau, từ trong ra ngoài
                n = re.sub(r"\s*\([^()]*\)", "", rest)
                if n == rest:
                    break
                rest = n
            rest = re.split(r"[:;]", rest)[0].replace("`", "").strip()
            if len(rest) > 60:
                rest = rest[:60].rsplit(" ", 1)[0]
            if rest:
                titles[m.group(1)] = rest
    return titles


def line_for(info):
    for cand in (info["para"], info["bullet"]):
        if not cand or re.search(r"SCR-[A-Z0-9-]+", cand):  # câu liệt kê mã màn hình không dùng được cho người dùng
            continue
        s = sanitize(first_sentence(sanitize(cand)))
        if len(s) >= 12 and not looks_internal(s) and not TECH.search(s) and not re.search(r"[:,;]\.?$", s):
            return s if s.endswith((".", "!", "?", "…")) else s + "."
    t = clean_title(info["title"])
    if not t or TECH.search(t) or looks_internal(t):
        return ""
    return t if t.endswith(".") else t + "."


def build_draft(root, names):
    feats = os.path.join(root, "docs", "features")
    wps = wp_titles(root)
    groups, internal = {}, []
    for name in sorted(names):
        readme = os.path.join(feats, name, "README.md")
        if not os.path.isfile(readme):
            internal.append((name, "không có README, bỏ qua"))
            continue
        info = parse_readme(readme)
        if info["branch"] and not info["branch"].startswith(("feat/", "fix/")):
            internal.append((name, f"nhánh `{info['branch']}` là việc nội bộ (test/chore), không đưa vào Có gì mới"))
            continue
        text = line_for(info)
        if not text:
            internal.append((name, "chỉ còn mô tả kỹ thuật hoặc mã màn hình, chủ dự án quyết có đưa vào không và tự viết lại"))
            continue
        groups.setdefault(info["wp"], []).append((text, name))
    out = [
        "# Có gì mới: BẢN NHÁP",
        "",
        "> Sinh tự động bằng `python3 tool/release_notes_draft.py` từ `docs/features/*/README.md`. Đây là BẢN NHÁP: chủ dự án duyệt, viết lại cho người dùng đọc",
        "> (mỗi mục một câu ngắn) rồi mới đưa vào ARB và `app/lib/features/settings/release_notes.dart` bằng một PR riêng. Mỗi dòng ghi thư mục nguồn để đối chiếu.",
        "",
    ]
    order = sorted(k for k in groups if k) + ([""] if "" in groups else [])
    for k in order:
        out.append(f"## {wps.get(k, 'Khác') if k else 'Khác'}")
        out.append("")
        for text, name in groups[k]:
            out.append(f"- {text} _(nguồn: docs/features/{name})_")
        out.append("")
    out.append("## Nội bộ (không đưa vào Có gì mới)")
    out.append("")
    for name, why in internal:
        out.append(f"- {name}: {why}")
    out.append("")
    return "\n".join(out)


def features_since_main(root, base, head):
    res = subprocess.run(["git", "-C", root, "diff", "--name-only", "--diff-filter=A", f"{base}...{head}", "--", "docs/features"], capture_output=True, text=True)
    if res.returncode != 0:
        raise RuntimeError(res.stderr.strip() or "git diff lỗi")
    return sorted({p.split("/")[2] for p in res.stdout.split("\n") if p.startswith("docs/features/") and p.count("/") >= 3})


def main(argv=None):
    here = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--root", default=here)
    ap.add_argument("--base", default="origin/main")
    ap.add_argument("--head", default="origin/staging")
    ap.add_argument("--dirs", default=None, help="danh sách thư mục docs/features cách nhau dấu phẩy (bỏ qua git)")
    ap.add_argument("--out", default=None, help="mặc định <root>/docs/release-notes-draft.md")
    args = ap.parse_args(argv)
    feats = os.path.join(args.root, "docs", "features")
    if not os.path.isdir(feats):
        print(f"release-notes-draft: không thấy {feats}", file=sys.stderr)
        return 2
    try:
        names = [n for n in args.dirs.split(",") if n] if args.dirs else features_since_main(args.root, args.base, args.head)
    except RuntimeError as e:
        print(f"release-notes-draft: {e}", file=sys.stderr)
        return 2
    md = build_draft(args.root, names)
    out = args.out or os.path.join(args.root, "docs", "release-notes-draft.md")
    os.makedirs(os.path.dirname(os.path.abspath(out)), exist_ok=True)
    with open(out, "w", encoding="utf-8", newline="") as f:
        f.write(md)
    print(f"release-notes-draft: {len(names)} thư mục -> {out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())

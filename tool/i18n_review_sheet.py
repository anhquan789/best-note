#!/usr/bin/env python3
"""Xuất bảng duyệt bản dịch en/ja từ ARB (không cần Flutter).

Đọc app/lib/l10n/app_{vi,en,ja}.arb và ghi docs/i18n/review-sheet.md (hoặc CSV) cho người bản ngữ duyệt:
mỗi dòng gồm khóa, nhóm, ngữ cảnh (`@khóa.description`, nếu không có thì nhóm theo tiền tố khóa), vi, en, ja,
đánh dấu chuỗi có tham số/số nhiều và nhóm riêng cho văn bản pháp lý (cần chuyên gia).

Cách chạy (từ gốc kho):
    python3 tool/i18n_review_sheet.py                       # ghi docs/i18n/review-sheet.md
    python3 tool/i18n_review_sheet.py --format csv --out /tmp/review.csv
Tệp xuất là sản phẩm sinh ra: đừng sửa tay, hãy sửa ARB rồi chạy lại.
"""
import argparse
import csv
import io
import json
import os
import re
import sys
from dataclasses import dataclass, field

LANGS = ("vi", "en", "ja")

# Văn bản pháp lý (điều khoản, quyền riêng tư, xóa dữ liệu): bản en/ja cần luật sư hoặc người bản ngữ có chuyên môn, không chỉ rà ngôn ngữ thường.
LEGAL_PATTERNS = [re.compile(p) for p in (r"^authLegal", r"^authDelInfo", r"^privacyLegal")]

_PLACEHOLDER = re.compile(r"\{(\w+)\s*[,}]")
_LETTER = re.compile(r"[^\W\d_]")


@dataclass
class Row:
    key: str
    group: str
    context: str
    vi: str
    en: str
    ja: str
    placeholders: list = field(default_factory=list)
    plural: bool = False
    legal: bool = False
    notes: list = field(default_factory=list)


def _load(arb_dir, lang):
    path = os.path.join(arb_dir, f"app_{lang}.arb")
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def _group(key):
    m = re.match(r"[a-z0-9]+", key)
    return m.group(0) if m else key


def _placeholders(value):
    seen = []
    for name in _PLACEHOLDER.findall(value):
        if name not in seen:
            seen.append(name)
    return seen


def build_rows(arb_dir):
    data = {lang: _load(arb_dir, lang) for lang in LANGS}
    rows = []
    for key, vi in data["vi"].items():
        if key.startswith("@") or not isinstance(vi, str):
            continue
        meta = data["vi"].get("@" + key, {})
        declared = list(meta.get("placeholders", {}).keys()) if isinstance(meta, dict) else []
        names = declared or _placeholders(vi)
        group = _group(key)
        context = (meta.get("description") if isinstance(meta, dict) else None) or f"(nhóm: {group})"
        row = Row(
            key=key,
            group=group,
            context=context,
            vi=vi,
            en=data["en"].get(key, ""),
            ja=data["ja"].get(key, ""),
            placeholders=names,
            plural=", plural," in vi or ", select," in vi,
            legal=any(p.search(key) for p in LEGAL_PATTERNS),
        )
        for lang in ("en", "ja"):
            text = getattr(row, lang)
            if key not in data[lang]:
                row.notes.append(f"thiếu {lang}")
            elif text == vi and _LETTER.search(vi):
                row.notes.append(f"{lang} giống vi")
            elif set(_placeholders(text)) != set(_placeholders(vi)):
                row.notes.append(f"tham số lệch {lang}")
        rows.append(row)
    return rows


def _cell(text):
    return text.replace("|", "\\|").replace("\r", "").replace("\n", "<br>")


def _table(rows):
    out = ["| Khóa | Nhóm | Ngữ cảnh | vi | en | ja | Tham số | Ghi chú |", "|---|---|---|---|---|---|---|---|"]
    for r in rows:
        flags = (", ".join("{%s}" % p for p in r.placeholders)) + (" (số nhiều/chọn)" if r.plural else "")
        out.append(f"| `{r.key}` | {_cell(r.group)} | {_cell(r.context)} | {_cell(r.vi)} | {_cell(r.en)} | {_cell(r.ja)} | {_cell(flags.strip())} | {_cell('; '.join(r.notes))} |")
    return "\n".join(out)


def render_markdown(rows):
    legal = [r for r in rows if r.legal]
    param = [r for r in rows if not r.legal and (r.placeholders or r.plural)]
    rest = [r for r in rows if not r.legal and not (r.placeholders or r.plural)]
    flagged = [r for r in rows if r.notes]
    lines = [
        "# Bảng duyệt bản dịch en/ja",
        "",
        "> Tệp này SINH RA từ `app/lib/l10n/app_{vi,en,ja}.arb` bằng `python3 tool/i18n_review_sheet.py`; đừng sửa tay ở đây.",
        "",
        "## Cách duyệt",
        "",
        "1. Đọc từng dòng: cột **vi** là bản gốc, cột **en** và **ja** là bản cần duyệt; cột **Ngữ cảnh** cho biết chuỗi hiện ở đâu (nếu trống thì dùng nhóm theo tiền tố khóa).",
        "2. Giữ nguyên mọi tham số dạng `{ten}` và cú pháp số nhiều/chọn `{n, plural, one{...} other{...}}`; chỉ dịch phần chữ.",
        "3. Cột **Ghi chú** đánh dấu dòng cần nhìn kỹ: `thiếu en/ja`, `en/ja giống vi` (có thể chưa dịch), `tham số lệch` (tham số khác bản vi).",
        "4. Chỗ cần sửa: ghi lại khóa và bản đề xuất, rồi gửi bằng PR sửa `app/lib/l10n/app_en.arb` hoặc `app_ja.arb` (hoặc gửi danh sách khóa + bản đề xuất cho dev để tạo PR). Sau khi ARB đổi, chạy lại script để làm mới bảng.",
        "5. Nhóm **Văn bản pháp lý** (điều khoản, quyền riêng tư, xóa dữ liệu) cần luật sư hoặc người bản ngữ có chuyên môn rà, không chỉ rà ngôn ngữ thường.",
        "",
        f"Tổng: {len(rows)} chuỗi; pháp lý {len(legal)}; có tham số/số nhiều {len(param)}; còn lại {len(rest)}; cần nhìn kỹ (có ghi chú) {len(flagged)}.",
        "",
        f"## Văn bản pháp lý (cần chuyên gia) ({len(legal)})",
        "",
        _table(legal),
        "",
        f"## Chuỗi có tham số hoặc số nhiều ({len(param)})",
        "",
        _table(param),
        "",
        f"## Còn lại ({len(rest)})",
        "",
        _table(rest),
        "",
    ]
    return "\n".join(lines)


def render_csv(rows):
    buf = io.StringIO()
    w = csv.writer(buf, lineterminator="\n")
    w.writerow(["key", "nhóm", "ngữ cảnh", "vi", "en", "ja", "tham số", "số nhiều/chọn", "pháp lý", "ghi chú"])
    for r in rows:
        w.writerow([r.key, r.group, r.context, r.vi, r.en, r.ja, " ".join(r.placeholders), "có" if r.plural else "", "có" if r.legal else "", "; ".join(r.notes)])
    return buf.getvalue()


def main(argv=None):
    root = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--arb-dir", default=os.path.join(root, "app", "lib", "l10n"))
    ap.add_argument("--out", default=os.path.join(root, "docs", "i18n", "review-sheet.md"))
    ap.add_argument("--format", choices=("md", "csv"), default="md")
    args = ap.parse_args(argv)
    if not os.path.isdir(args.arb_dir):
        print(f"i18n-review-sheet: không thấy thư mục ARB: {args.arb_dir}", file=sys.stderr)
        return 2
    rows = build_rows(args.arb_dir)
    text = render_markdown(rows) if args.format == "md" else render_csv(rows)
    os.makedirs(os.path.dirname(os.path.abspath(args.out)), exist_ok=True)
    with open(args.out, "w", encoding="utf-8", newline="") as f:
        f.write(text)
    print(f"i18n-review-sheet: {len(rows)} chuỗi -> {args.out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())

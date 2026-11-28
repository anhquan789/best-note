#!/usr/bin/env python3
"""Kiểm MAPPING.md: đủ 164 ID prototype ở Bảng 1, đủ mã SCR chính thức ở Bảng 2, không mã lạ.

Dùng:  python3 tools/check_mapping.py [--screens <đường dẫn docs/ux/SCREENS.md>]
Chỉ dùng thư viện chuẩn. Mã thoát 1 nếu thiếu/thừa/lỗi.
"""
import argparse, json, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
PROTO = os.path.dirname(HERE)
CODE = re.compile(r"SCR-[A-Z]+-[A-Z0-9-]+")


def load_manifest():
    path = os.path.join(PROTO, "assets", "js", "manifest.js")
    s = open(path, encoding="utf-8").read()
    data = json.loads(s[s.index("{"):s.rindex("}") + 1])
    return set(data)


def load_official(path):
    ids = set()
    for line in open(path, encoding="utf-8").read().splitlines():
        m = re.match(r"\|\s*(SCR-[A-Z]+-[A-Z0-9-]+)\s*\|", line)
        if m:
            ids.add(m.group(1))
    return ids


def section_rows(text, heading_prefix):
    """Trả về các dòng bảng (list các ô) của mục bắt đầu bằng heading_prefix, tới mục '## ' kế tiếp."""
    rows, on = [], False
    for line in text.splitlines():
        if line.startswith("## "):
            on = line.startswith(heading_prefix)
            continue
        if on and line.startswith("|") and not re.match(r"^\|[\s\-|]+\|$", line):
            rows.append([c.strip() for c in line.strip().strip("|").split("|")])
    return rows


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--screens", default=None, help="đường dẫn SCREENS.md (mặc định ../../docs/ux/SCREENS.md so với thư mục prototype)")
    ap.add_argument("--mapping", default=os.path.join(PROTO, "MAPPING.md"))
    a = ap.parse_args()
    screens = a.screens or os.path.normpath(os.path.join(PROTO, "..", "..", "docs", "ux", "SCREENS.md"))
    if not os.path.isfile(screens):
        print(f"LỖI: không thấy SCREENS.md tại {screens} (truyền --screens <đường dẫn>)")
        return 1
    if not os.path.isfile(a.mapping):
        print(f"LỖI: không thấy {a.mapping}")
        return 1

    proto = load_manifest()
    off = load_official(screens)
    text = open(a.mapping, encoding="utf-8").read()
    b = section_rows(text, "## B.")
    c = section_rows(text, "## C.")
    # bỏ dòng tiêu đề cột
    b = [r for r in b if CODE.fullmatch(r[0].strip("`"))]
    c = [r for r in c if CODE.fullmatch(r[0].strip("`"))]

    errs = []
    b_ids = [r[0].strip("`") for r in b]
    c_ids = [r[0].strip("`") for r in c]
    for name, ids in (("Bảng 1", b_ids), ("Bảng 2", c_ids)):
        dup = sorted({i for i in ids if ids.count(i) > 1})
        if dup:
            errs.append(f"{name}: trùng hàng {dup}")
    miss_b = sorted(proto - set(b_ids)); extra_b = sorted(set(b_ids) - proto)
    miss_c = sorted(off - set(c_ids)); extra_c = sorted(set(c_ids) - off)
    if miss_b: errs.append(f"Bảng 1 thiếu ID prototype: {miss_b}")
    if extra_b: errs.append(f"Bảng 1 có ID lạ (không có trong manifest): {extra_b}")
    if miss_c: errs.append(f"Bảng 2 thiếu mã SCR: {miss_c}")
    if extra_c: errs.append(f"Bảng 2 có mã lạ (không có trong SCREENS.md): {extra_c}")
    # cột 4 của Bảng 1 phải là mã chính thức; cột 4 của Bảng 2 phải là ID prototype
    used_off, used_proto = set(), set()
    for r in b:
        if len(r) < 6:
            errs.append(f"Bảng 1 hàng {r[0]} thiếu cột"); continue
        for code in CODE.findall(r[3]):
            used_off.add(code)
            if code not in off:
                errs.append(f"Bảng 1 {r[0]}: mã chính thức lạ {code}")
        if r[3].strip() != "—" and not CODE.search(r[3]):
            errs.append(f"Bảng 1 {r[0]}: cột mã SCR không hợp lệ ({r[3]})")
    for r in c:
        if len(r) < 5:
            errs.append(f"Bảng 2 hàng {r[0]} thiếu cột"); continue
        for code in CODE.findall(r[3]):
            used_proto.add(code)
            if code not in proto:
                errs.append(f"Bảng 2 {r[0]}: ID prototype lạ {code}")
    # hai bảng phải khớp nhau (mỗi cặp b->c có chiều ngược lại)
    pairs_b = {(r[0].strip("`"), code) for r in b for code in CODE.findall(r[3])}
    pairs_c = {(code, r[0].strip("`")) for r in c for code in CODE.findall(r[3])}
    only_b = sorted(pairs_b - pairs_c); only_c = sorted(pairs_c - pairs_b)
    if only_b: errs.append(f"Cặp có ở Bảng 1 nhưng thiếu ở Bảng 2: {only_b[:10]}{'...' if len(only_b) > 10 else ''}")
    if only_c: errs.append(f"Cặp có ở Bảng 2 nhưng thiếu ở Bảng 1: {only_c[:10]}{'...' if len(only_c) > 10 else ''}")

    print(f"Prototype (manifest): {len(proto)} | Bảng 1: {len(b_ids)} hàng")
    print(f"Chính thức (SCREENS.md): {len(off)} | Bảng 2: {len(c_ids)} hàng")
    print(f"Mã chính thức được Bảng 1 dùng: {len(used_off)}; ID prototype được Bảng 2 dùng: {len(used_proto)}")
    if errs:
        print("KẾT QUẢ: LỖI")
        for e in errs:
            print(" -", e)
        return 1
    print("KẾT QUẢ: SẠCH (đủ, không thừa, hai bảng khớp nhau)")
    return 0


if __name__ == "__main__":
    sys.exit(main())

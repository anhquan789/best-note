#!/usr/bin/env python3
"""Q101: prototype không được hardcode màu (CLAUDE.md): quét `design/prototype/screens/**/*.html` (khối <style>, thuộc tính style="", khối <script> không nạp ngoài)
và `design/prototype/assets/css/*.css` (trừ `tokens.css` và các dòng có biến `--brand-*`) tìm `#hex`, `rgb(`/`rgba(`/`hsl(`/`hsla(` ngoài token.
Ngoại lệ có chủ đích ghi ở EXCEPTIONS (theo tệp và giá trị, kèm lý do) và có test chống ngoại lệ thừa. Chạy: python3 tool/tests/prototype_token_test.py"""
import glob
import os
import re
import tempfile
import unittest

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
PROTO = os.path.join(ROOT, "design", "prototype")

_HEX = re.compile(r"#[0-9a-fA-F]{3,8}\b")
_FUNC = re.compile(r"\b(?:rgba?|hsla?)\(")
# Lời gọi chọn phần tử trong JS: $('#fab'), querySelector('#x'), getElementById('x'): `#fab` là id chứ không phải màu.
_SEL_CALL = re.compile(r"""(?:\$|querySelector(?:All)?|getElementById)\(\s*(['"])[^'"]*\1\s*\)""")


def _css_values_only(css):
    """Bỏ phần chọn (trước dấu `{`): `#fab.fab{...}` có id `#fab` trùng dạng hex."""
    return re.sub(r"[^{};]*\{", "{", css)


def _blocks(html):
    out = []
    for m in re.finditer(r"<style[^>]*>(.*?)</style>", html, re.S):
        out.append(("css", m.start(1), m.group(1)))
    for m in re.finditer(r"<script(?![^>]*\bsrc=)[^>]*>(.*?)</script>", html, re.S):
        out.append(("js", m.start(1), m.group(1)))
    for m in re.finditer(r'\bstyle="([^"]*)"', html):
        out.append(("attr", m.start(1), m.group(1)))
    return out


def _hits(kind, line):
    t = line
    if kind == "css":
        t = _css_values_only(t)
    elif kind == "js":
        t = _SEL_CALL.sub("", t)
    return [m.group(0) for rx in (_HEX, _FUNC) for m in rx.finditer(t)]


def scan_html(text):
    """[(dòng, giá trị)] màu ngoài token trong một tệp HTML."""
    found = []
    for kind, pos, body in _blocks(text):
        for i, line in enumerate(body.split("\n")):
            if "--brand-" in line:
                continue
            base = text[:pos].count("\n") + i + 1
            found += [(base, v) for v in _hits(kind, line)]
    return found


def scan_css(text):
    found = []
    for i, line in enumerate(text.split("\n"), 1):
        if "--brand-" in line:
            continue
        found += [(i, v) for v in _hits("css", line)]
    return found


# (đường dẫn so với design/prototype) -> (lý do, các giá trị được miễn, viết thường).
EXCEPTIONS = {
    "assets/css/base.css": (
        "lớp công cụ kiểm thử của prototype (kiểm vùng chạm `data-audit`, vùng với tới `data-reach`, chấm chạm): chỉ hiện khi bật công cụ, không phải giao diện của app",
        {"#ff2d55", "#fff", "rgba("},
    ),
    "screens/12-settings-more/set-personalize.html": (
        "dữ liệu của bộ chọn màu (Studio giao diện): các bảng màu mẫu (Mực & giấy, Hoàng hôn, Rừng, Đêm Tokyo), màu cảnh báo khi mã màu sai và mã `rgb()` tính động để xem trước là DỮ LIỆU của công cụ chọn màu, không phải màu giao diện",
        {"#faf8f4", "#ffffff", "#1b2024", "#0f766e", "#fff3e8", "#3a1f12", "#c2410c", "#eff4ec", "#1d2a1f", "#2f6b3f", "#14121c", "#1f1b2b", "#f1ecff", "#ff5c97", "rgb("},
    ),
}


# Trần số chỗ ngoại lệ (Q104): chỉ được giảm. Q101 ghi 54 (components.css 20, base.css 12, set-personalize.html 22); Q104 đưa components.css về 0 bằng token.
MAX_EXCEPTION_HITS = 34


def tree_findings(proto=PROTO):
    """{đường dẫn tương đối: [(dòng, giá trị)]} cho cả cây prototype (chưa trừ ngoại lệ)."""
    out = {}
    for f in sorted(glob.glob(os.path.join(proto, "screens", "**", "*.html"), recursive=True)):
        with open(f, encoding="utf-8") as fh:
            v = scan_html(fh.read())
        if v:
            out[os.path.relpath(f, proto)] = v
    for f in sorted(glob.glob(os.path.join(proto, "assets", "css", "*.css"))):
        if os.path.basename(f) == "tokens.css":
            continue
        with open(f, encoding="utf-8") as fh:
            v = scan_css(fh.read())
        if v:
            out[os.path.relpath(f, proto)] = v
    return out


def unexcused(findings, exceptions=EXCEPTIONS):
    return {f: [(n, v) for n, v in vs if v.lower() not in exceptions.get(f, ("", set()))[1]] for f, vs in findings.items() if any(v.lower() not in exceptions.get(f, ("", set()))[1] for _, v in vs)}


class Detector(unittest.TestCase):
    def test_flags_hex_and_color_functions_in_each_scope(self):
        html = '<style>\n.a{color:#fff}\n.b{background:rgba(0,0,0,.5)}\n.c{border:1px solid hsl(10,20%,30%)}\n</style>\n<div style="color:#123456">x</div>\n<script>var c="#0F766E",d=\'rgb(\'+x+\')\';</script>'
        got = sorted(scan_html(html))
        self.assertEqual(got, [(2, "#fff"), (3, "rgba("), (4, "hsl("), (6, "#123456"), (7, "#0F766E"), (7, "rgb(")])

    def test_ignores_selectors_ids_text_and_brand(self):
        html = "<style>\n#fab.fab{bottom:var(--s4)}\n.x #add{color:var(--ink)}\n.y{--brand-google:#4285F4}\n</style>\n<p>Việc #123 và #fab</p>\n<script>$('#fab').click();document.querySelector('#add');getElementById('feed')</script>"
        self.assertEqual(scan_html(html), [])

    def test_css_files(self):
        self.assertEqual(scan_css(".a{color:#FFF}\n.b{color:var(--ink)}\n:root{--brand-line:#06C755}"), [(1, "#FFF")])

    def test_exception_logic(self):
        f = {"x.css": [(1, "#FFF"), (2, "#abc")]}
        self.assertEqual(unexcused(f, {"x.css": ("lý do", {"#fff"})}), {"x.css": [(2, "#abc")]})
        self.assertEqual(unexcused(f, {"x.css": ("lý do", {"#fff", "#abc"})}), {})


class RealTree(unittest.TestCase):
    def test_no_color_outside_tokens_except_documented_exceptions(self):
        bad = unexcused(tree_findings())
        msg = "\n".join(f"  {f}:{n}: {v}" for f, vs in bad.items() for n, v in vs[:5])
        self.assertEqual(bad, {}, f"màu hardcode trong prototype (dùng var(--...) trong tokens.css hoặc ghi ngoại lệ có lý do):\n{msg}")

    def test_exceptions_have_reasons_and_are_not_stale(self):
        found = tree_findings()
        for f, (reason, values) in EXCEPTIONS.items():
            self.assertGreaterEqual(len(reason), 40, f"{f}: lý do quá ngắn")
            present = {v.lower() for _, v in found.get(f, [])}
            stale = sorted(values - present)
            self.assertEqual(stale, [], f"{f}: ngoại lệ không còn dùng, hãy xóa: {stale}")

    def test_exception_ceiling_only_goes_down(self):
        found = tree_findings()
        hits = sum(len(found.get(f, [])) for f in EXCEPTIONS)
        self.assertLessEqual(hits, MAX_EXCEPTION_HITS, f"{hits} chỗ ngoại lệ, vượt trần {MAX_EXCEPTION_HITS}: thêm token thay vì thêm ngoại lệ")
        self.assertGreaterEqual(hits, MAX_EXCEPTION_HITS, f"chỉ còn {hits} chỗ ngoại lệ: hạ MAX_EXCEPTION_HITS xuống {hits}")
        self.assertNotIn("assets/css/components.css", EXCEPTIONS, "components.css phải dùng token hoàn toàn")

    def test_deliberate_hardcoded_color_is_caught(self):
        # Chèn thử #fff vào bản sao của một màn không có ngoại lệ: phải bị bắt.
        src = os.path.join(PROTO, "screens", "03-notes", "note-style.html")
        with open(src, encoding="utf-8") as f:
            text = f.read()
        self.assertEqual(scan_html(text), [], "màn mẫu để thử phải sạch")
        bad = text.replace("<style>", "<style>.probe{color:#fff}", 1)
        self.assertIn((text[: bad.index(".probe")].count("\n") + 1, "#fff"), scan_html(bad))

    def test_tokens_css_and_brand_variables_are_the_source(self):
        self.assertTrue(os.path.isfile(os.path.join(PROTO, "assets", "css", "tokens.css")))
        tokens = open(os.path.join(PROTO, "assets", "css", "tokens.css"), encoding="utf-8").read()
        self.assertRegex(tokens, r"--primary:\s*#")


if __name__ == "__main__":
    unittest.main(verbosity=2)

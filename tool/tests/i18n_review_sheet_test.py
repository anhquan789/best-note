#!/usr/bin/env python3
"""Test cho tool/i18n_review_sheet.py trên ARB mẫu (không cần Flutter). Chạy: python3 tool/tests/i18n_review_sheet_test.py"""
import csv
import io
import json
import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
import i18n_review_sheet as sheet  # noqa: E402

VI = {
    "@@locale": "vi",
    "hello": "Xin chào",
    "@hello": {"description": "Lời chào ở màn hình đầu"},
    "greet": "Chào {name}",
    "@greet": {"placeholders": {"name": {"type": "String"}}},
    "count": "{n, plural, one{{n} mục} other{{n} mục}}",
    "@count": {"placeholders": {"n": {"type": "int"}}},
    "authLegalT1Title": "Điều khoản sử dụng",
    "authLegalT1Text": "Bạn đồng ý với điều khoản này.",
    "pipe": "a | b\nc",
    "onlyVi": "Chỉ có tiếng Việt",
    "same": "OK",
}
EN = {
    "@@locale": "en",
    "hello": "Hello",
    "greet": "Hi {name}",
    "count": "{n, plural, one{{n} item} other{{n} items}}",
    "authLegalT1Title": "Terms of use",
    "authLegalT1Text": "You agree to these terms.",
    "pipe": "a | b\nc",
    "same": "OK",
}
JA = {
    "@@locale": "ja",
    "hello": "こんにちは",
    "greet": "{name}さん、こんにちは",
    "count": "{n, plural, other{{n}件}}",
    "authLegalT1Title": "利用規約",
    "authLegalT1Text": "この規約に同意します。",
    "pipe": "a | b\nc",
    "onlyVi": "ベトナム語のみ",
    "same": "OK",
}


def write_arb(d):
    for lang, data in (("vi", VI), ("en", EN), ("ja", JA)):
        with open(os.path.join(d, f"app_{lang}.arb"), "w", encoding="utf-8") as f:
            json.dump(data, f, ensure_ascii=False)


class SheetTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.mkdtemp()
        write_arb(self.tmp)
        self.rows = sheet.build_rows(self.tmp)
        self.by = {r.key: r for r in self.rows}

    def test_one_row_per_vi_key_in_vi_order(self):
        self.assertEqual([r.key for r in self.rows], ["hello", "greet", "count", "authLegalT1Title", "authLegalT1Text", "pipe", "onlyVi", "same"])

    def test_columns_and_description(self):
        r = self.by["hello"]
        self.assertEqual((r.vi, r.en, r.ja), ("Xin chào", "Hello", "こんにちは"))
        self.assertEqual(r.context, "Lời chào ở màn hình đầu")

    def test_context_falls_back_to_key_group(self):
        self.assertEqual(self.by["greet"].context, "(nhóm: greet)")

    def test_placeholders_and_plural_flags(self):
        self.assertEqual(self.by["greet"].placeholders, ["name"])
        self.assertFalse(self.by["greet"].plural)
        self.assertTrue(self.by["count"].plural)
        self.assertEqual(self.by["count"].placeholders, ["n"])
        self.assertEqual(self.by["hello"].placeholders, [])

    def test_legal_group(self):
        self.assertTrue(self.by["authLegalT1Title"].legal)
        self.assertTrue(self.by["authLegalT1Text"].legal)
        self.assertFalse(self.by["hello"].legal)

    def test_missing_translation_flag(self):
        self.assertEqual(self.by["onlyVi"].en, "")
        self.assertIn("thiếu en", self.by["onlyVi"].notes)
        self.assertNotIn("thiếu ja", self.by["onlyVi"].notes)

    def test_identical_to_vi_is_flagged_but_not_missing(self):
        self.assertIn("en giống vi", self.by["same"].notes)
        self.assertIn("ja giống vi", self.by["same"].notes)
        self.assertEqual(self.by["same"].en, "OK")

    def test_markdown_has_instructions_sections_and_escapes(self):
        md = sheet.render_markdown(self.rows)
        self.assertIn("Cách duyệt", md)
        self.assertIn("PR sửa", md)
        self.assertIn("Văn bản pháp lý", md)
        self.assertIn("Chuỗi có tham số hoặc số nhiều", md)
        self.assertIn("a \\| b<br>c", md)
        self.assertNotIn("a | b\nc", md)
        self.assertLess(md.index("Văn bản pháp lý"), md.index("Chuỗi có tham số hoặc số nhiều"))
        legal = md[md.index("Văn bản pháp lý"):md.index("Chuỗi có tham số hoặc số nhiều")]
        self.assertIn("authLegalT1Title", legal)
        self.assertNotIn("`hello`", legal)

    def test_each_key_appears_once_in_markdown(self):
        md = sheet.render_markdown(self.rows)
        for r in self.rows:
            self.assertEqual(md.count(f"| `{r.key}` |"), 1, r.key)

    def test_output_is_deterministic(self):
        self.assertEqual(sheet.render_markdown(self.rows), sheet.render_markdown(sheet.build_rows(self.tmp)))

    def test_csv_roundtrip(self):
        text = sheet.render_csv(self.rows)
        data = list(csv.reader(io.StringIO(text)))
        self.assertEqual(data[0][:5], ["key", "nhóm", "ngữ cảnh", "vi", "en"])
        self.assertEqual(len(data), len(self.rows) + 1)
        pipe = [r for r in data if r[0] == "pipe"][0]
        self.assertIn("\n", pipe[3])

    def test_cli_writes_file_and_exits_zero(self):
        out = os.path.join(self.tmp, "out", "sheet.md")
        rc = sheet.main(["--arb-dir", self.tmp, "--out", out])
        self.assertEqual(rc, 0)
        with open(out, encoding="utf-8") as f:
            self.assertIn("`greet`", f.read())

    def test_cli_csv_format(self):
        out = os.path.join(self.tmp, "sheet.csv")
        self.assertEqual(sheet.main(["--arb-dir", self.tmp, "--out", out, "--format", "csv"]), 0)
        with open(out, encoding="utf-8", newline="") as f:
            self.assertTrue(f.read().startswith("key,"))

    def test_missing_arb_dir_fails_cleanly(self):
        self.assertEqual(sheet.main(["--arb-dir", os.path.join(self.tmp, "none"), "--out", os.path.join(self.tmp, "x.md")]), 2)

    def test_real_arb_covers_every_vi_key(self):
        real = os.path.join(os.path.dirname(__file__), "..", "..", "app", "lib", "l10n")
        if not os.path.isdir(real):
            self.skipTest("không có app/lib/l10n")
        with open(os.path.join(real, "app_vi.arb"), encoding="utf-8") as f:
            keys = [k for k in json.load(f) if not k.startswith("@")]
        rows = sheet.build_rows(real)
        self.assertEqual(len(rows), len(keys))
        self.assertTrue(any(r.legal for r in rows), "phải có nhóm pháp lý trong ARB thật")


if __name__ == "__main__":
    unittest.main()

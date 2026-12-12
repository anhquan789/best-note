#!/usr/bin/env python3
"""Q97: mục lục `docs/features/README.md` do `tool/features_index.py` sinh; mục lục đã commit phải khớp đầu ra hiện tại.
Chạy: python3 tool/tests/features_index_test.py"""
import os
import re
import subprocess
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
sys.path.insert(0, os.path.join(HERE, ".."))
import features_index as fi  # noqa: E402

FEATURES = os.path.join(ROOT, "docs", "features")
COMMITTED = os.path.join(FEATURES, "README.md")


def write(base, name, text):
    os.makedirs(os.path.join(base, name), exist_ok=True)
    with open(os.path.join(base, name, "README.md"), "w", encoding="utf-8") as f:
        f.write(text)


class Parse(unittest.TestCase):
    def test_title_wp_and_screens_from_header(self):
        t = "# Q77: vuốt dòng ghi chú\n\n> Nhánh: `feat/x` · Ngày: 2026-12-11 · Gói: WP-15 · Màn: `SCR-NOTE-LIST` (danh sách), cài đặt ở `SCR-SET-GESTURES`\n\n## Thay đổi\nSCR-IGNORED-BODY ở thân bài\n"
        e = fi.parse_readme("x", t)
        self.assertEqual((e.title, e.wp, e.screens), ("Q77: vuốt dòng ghi chú", "WP-15", ["SCR-NOTE-LIST", "SCR-SET-GESTURES"]))

    def test_missing_fields_stay_empty_not_invented(self):
        e = fi.parse_readme("y", "# Chỉ có tiêu đề\n\nNội dung không có khối đầu.\nSCR-NOT-HEADER ở thân bài.\n")
        self.assertEqual((e.title, e.wp, e.screens), ("Chỉ có tiêu đề", "", []))
        e2 = fi.parse_readme("z", "Không có tiêu đề nào\n")
        self.assertEqual((e2.title, e2.wp, e2.screens), ("", "", []))

    def test_wp_with_slash_and_screens_deduplicated(self):
        e = fi.parse_readme("w", "# T\n\n> Gói: WP-15/WP-08/WP-02 (nối Q87) · Màn: `SCR-A-B`, `SCR-A-B`, `SCR-C`\n")
        self.assertEqual(e.wp, "WP-15/WP-08/WP-02")
        self.assertEqual(e.screens, ["SCR-A-B", "SCR-C"])

    def test_pipe_in_title_is_escaped_in_row(self):
        row = fi.render_row(fi.Entry("a", "x | y", "", []))
        self.assertIn("x \\| y", row)


class Generate(unittest.TestCase):
    def test_rows_sorted_by_name_and_only_dirs_with_readme(self):
        with tempfile.TemporaryDirectory() as d:
            write(d, "b-feature", "# B\n\n> Gói: WP-02 · Màn: `SCR-B`\n")
            write(d, "a-feature", "# A\n")
            os.makedirs(os.path.join(d, "c-no-readme"))
            with open(os.path.join(d, "_TEMPLATE.md"), "w") as f:
                f.write("# mẫu\n")
            out = fi.generate(d)
            names = re.findall(r"^\| \[([^\]]+)\]", out, flags=re.M)
            self.assertEqual(names, ["a-feature", "b-feature"])
            self.assertNotIn("c-no-readme", out)
            self.assertIn("| WP-02 | `SCR-B` |", out)

    def test_deliberate_change_makes_output_differ(self):
        with tempfile.TemporaryDirectory() as d:
            write(d, "a", "# A\n")
            before = fi.generate(d)
            write(d, "b", "# B\n")
            self.assertNotEqual(before, fi.generate(d))
            write(d, "a", "# A đổi\n")
            self.assertIn("A đổi", fi.generate(d))


class Committed(unittest.TestCase):
    def test_committed_index_matches_current_readmes(self):
        with open(COMMITTED, encoding="utf-8") as f:
            committed = f.read()
        fresh = fi.generate(FEATURES)
        self.assertEqual(committed, fresh, "docs/features/README.md lệch các README feature; chạy `python3 tool/features_index.py` rồi commit.")

    def test_index_lists_every_feature_directory_with_readme(self):
        with open(COMMITTED, encoding="utf-8") as f:
            text = f.read()
        listed = re.findall(r"^\| \[([^\]]+)\]", text, flags=re.M)
        dirs = sorted(d for d in os.listdir(FEATURES) if os.path.isfile(os.path.join(FEATURES, d, "README.md")))
        self.assertEqual(listed, dirs)
        self.assertGreater(len(dirs), 100)

    def test_cli_writes_the_same_output(self):
        with tempfile.TemporaryDirectory() as d:
            out = os.path.join(d, "idx.md")
            subprocess.run([sys.executable, os.path.join(ROOT, "tool", "features_index.py"), "--out", out], check=True, capture_output=True)
            with open(out, encoding="utf-8") as f:
                self.assertEqual(f.read(), fi.generate(FEATURES))


if __name__ == "__main__":
    unittest.main(verbosity=2)

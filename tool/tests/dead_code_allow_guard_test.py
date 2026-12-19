#!/usr/bin/env python3
"""Q100: bảo vệ `tool/dead_code_allow.txt` khỏi mục thừa/thiếu lý do. Chạy: python3 tool/tests/dead_code_allow_guard_test.py

Bắt: (1) mục không còn tồn tại trong app/lib (stale_allow) hoặc ĐÃ được dùng ở mã không phải test của tệp khác (needless_allow: không còn cần ngoại lệ);
(2) mục thiếu lý do hoặc gói WP-nn. Cả hai chạy trên cây mẫu (có ca sai cố ý cho kết quả đỏ) và trên danh sách thật."""
import json
import os
import re
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
sys.path.insert(0, os.path.join(HERE, ".."))
import dead_code_scan as scan  # noqa: E402


def write(root, rel, text):
    path = os.path.join(root, rel)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)


class SampleTree(unittest.TestCase):
    def setUp(self):
        self.root = tempfile.mkdtemp()
        write(self.root, "app/lib/a.dart", "String usedFn() => 'x';\nString unusedFn() => 'y';\nString onlyTestFn() => 'z';\nString selfOnlyFn() => 'w';\nString useSelf() => selfOnlyFn();\n")
        write(self.root, "app/lib/b.dart", "void main() { usedFn(); useSelf(); }\n")
        write(self.root, "app/test/t_test.dart", "void main() { onlyTestFn(); }\n")
        write(self.root, "app/lib/l10n/app_vi.arb", json.dumps({"@@locale": "vi", "keyUsed": "a", "keyUnused": "b"}))
        write(self.root, "app/lib/c.dart", "void c(dynamic l) { l.keyUsed; }\n")

    def run_scan(self, allow):
        return scan.scan(self.root, allow)

    def test_entry_used_in_other_non_test_file_is_needless(self):
        res = self.run_scan({"usedFn": "WP-01 cố ý giữ"})
        self.assertEqual([s.name for s in res["needless_allow"]], ["usedFn"])

    def test_arb_key_used_in_lib_is_needless(self):
        res = self.run_scan({"keyUsed": "WP-18 cố ý giữ"})
        self.assertEqual([s.name for s in res["needless_allow"]], ["keyUsed"])

    def test_legit_entries_are_not_needless(self):
        res = self.run_scan({"unusedFn": "WP-01 chờ màn", "onlyTestFn": "WP-01 chỉ test", "keyUnused": "WP-18 chờ", "selfOnlyFn": "WP-01 dùng nội bộ"})
        self.assertEqual(res["needless_allow"], [])
        self.assertEqual(res["stale_allow"], [])

    def test_missing_name_is_stale(self):
        res = self.run_scan({"ghostEntry": "WP-01 đã xóa khỏi mã"})
        self.assertEqual(res["stale_allow"], ["ghostEntry"])

    def test_check_exit_code_fails_for_needless_and_stale(self):
        allow = os.path.join(self.root, "allow.txt")
        base = "unusedFn  # WP-01 chờ\nkeyUnused  # WP-18 chờ\n"
        for extra in ("usedFn  # WP-01 thừa\n", "ghostEntry  # WP-01 không còn\n"):
            with open(allow, "w", encoding="utf-8") as f:
                f.write(base + extra)
            self.assertEqual(scan.main(["--root", self.root, "--check", "--allow", allow]), 1, extra)
        with open(allow, "w", encoding="utf-8") as f:
            f.write(base)
        # còn các ký hiệu khác chưa có ngoại lệ (onlyTestFn là test_only) nên chỉ kiểm không lỗi do hai mục trên
        res = self.run_scan(scan.load_allow(allow))
        self.assertEqual((res["needless_allow"], res["stale_allow"]), ([], []))

    def test_require_wp_rejects_entry_without_wp(self):
        allow = os.path.join(self.root, "allow.txt")
        with open(allow, "w", encoding="utf-8") as f:
            f.write("unusedFn  # có lý do nhưng thiếu gói\n")
        self.assertEqual(scan.main(["--root", self.root, "--allow", allow, "--require-wp"]), 1)

    def test_entry_without_reason_is_rejected(self):
        allow = os.path.join(self.root, "allow.txt")
        with open(allow, "w", encoding="utf-8") as f:
            f.write("unusedFn\n")
        self.assertEqual(scan.main(["--root", self.root, "--allow", allow]), 2)


class RealAllowList(unittest.TestCase):
    PATH = os.path.join(ROOT, "tool", "dead_code_allow.txt")

    def test_every_entry_has_reason_and_wp(self):
        allow = scan.load_allow(self.PATH)  # ném ValueError nếu thiếu lý do
        self.assertGreater(len(allow), 10)
        bad = sorted(n for n, r in allow.items() if not re.search(r"\bWP-\d{2}\b", r) or len(r) < 12)
        self.assertEqual(bad, [], f"mục thiếu gói WP-nn hoặc lý do quá ngắn: {bad}")

    def test_no_duplicate_names(self):
        names = [l.split("#")[0].strip() for l in open(self.PATH, encoding="utf-8") if l.strip() and not l.lstrip().startswith("#")]
        dup = sorted({n for n in names if names.count(n) > 1})
        self.assertEqual(dup, [], f"tên trùng trong danh sách: {dup}")

    def test_no_stale_or_needless_entries_in_real_tree(self):
        res = scan.scan(ROOT, scan.load_allow(self.PATH))
        self.assertEqual(res["stale_allow"], [], f"mục không còn tồn tại trong app/lib, hãy xóa: {res['stale_allow']}")
        needless = sorted(s.name for s in res["needless_allow"])
        self.assertEqual(needless, [], f"mục đã được dùng ở mã không phải test, không còn cần ngoại lệ: {needless}")


if __name__ == "__main__":
    unittest.main(verbosity=2)

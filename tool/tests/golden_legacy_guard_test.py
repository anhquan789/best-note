#!/usr/bin/env python3
"""Test cho tool/golden_legacy_guard.py (bánh cóc danh sách golden cũ)."""
import os
import subprocess
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
import golden_legacy_guard as g  # noqa: E402

GUARD = os.path.join(os.path.dirname(__file__), "..", "golden_legacy_guard.py")


class Check(unittest.TestCase):
    def test_giu_nguyen_hoac_co_lai_thi_qua(self):
        self.assertEqual(g.check({"a.png": 3.0, "b.png": 2.0}, {"a.png": 2.5}), [])

    def test_xoa_het_thi_qua(self):
        self.assertEqual(g.check({"a.png": 3.0}, {}), [])

    def test_them_anh_moi_bi_chan(self):
        self.assertEqual(len(g.check({"a.png": 3.0}, {"a.png": 3.0, "c.png": 1.0})), 1)

    def test_noi_nguong_bi_chan(self):
        self.assertEqual(len(g.check({"a.png": 3.0}, {"a.png": 3.1})), 1)


class Cli(unittest.TestCase):
    def run_cli(self, old, new):
        with tempfile.TemporaryDirectory() as d:
            def sh(*a):
                subprocess.run(a, cwd=d, check=True, capture_output=True)
            sh("git", "init", "-q", "-b", "main")
            sh("git", "config", "user.email", "t@t")
            sh("git", "config", "user.name", "t")
            os.makedirs(os.path.join(d, "app/test/support"))
            p = os.path.join(d, g.PATH)
            open(p, "w").write(old)
            sh("git", "add", "-A")
            sh("git", "commit", "-q", "-m", "base")
            open(p, "w").write(new)
            return subprocess.run([sys.executable, GUARD, "HEAD"], cwd=d, capture_output=True, text=True).returncode

    def test_cli(self):
        self.assertEqual(self.run_cli('{"a.png": 3}', '{"a.png": 2}'), 0)
        self.assertEqual(self.run_cli('{"a.png": 3}', '{"a.png": 4}'), 1)
        self.assertEqual(self.run_cli('{"a.png": 3}', '{"a.png": 3, "b.png": 1}'), 1)


if __name__ == "__main__":
    unittest.main()

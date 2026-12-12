#!/usr/bin/env python3
"""Q96: bảng duyệt `docs/i18n/review-sheet.md` đã commit phải khớp đầu ra hiện tại của `tool/i18n_review_sheet.py` trên ARB thật.
Lệch thì đỏ: sửa ARB rồi quên chạy `python3 tool/i18n_review_sheet.py` sẽ làm bảng cho người bản ngữ duyệt cũ.
Chạy: python3 tool/tests/i18n_review_sheet_fresh_test.py"""
import difflib
import os
import re
import subprocess
import sys
import tempfile
import unittest

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
COMMITTED = os.path.join(ROOT, "docs", "i18n", "review-sheet.md")
ARB_DIR = os.path.join(ROOT, "app", "lib", "l10n")


def generate(arb_dir=ARB_DIR):
    with tempfile.TemporaryDirectory() as d:
        out = os.path.join(d, "sheet.md")
        subprocess.run([sys.executable, os.path.join(ROOT, "tool", "i18n_review_sheet.py"), "--arb-dir", arb_dir, "--out", out], check=True, capture_output=True)
        with open(out, encoding="utf-8") as f:
            return f.read()


def diff(committed, fresh):
    """Danh sách dòng khác nhau (dạng diff), rỗng khi khớp."""
    return [l for l in difflib.unified_diff(committed.splitlines(), fresh.splitlines(), "đã commit", "sinh lại", lineterm="", n=0) if not l.startswith(("---", "+++", "@@"))]


class FreshSheet(unittest.TestCase):
    def test_committed_sheet_matches_current_arb(self):
        with open(COMMITTED, encoding="utf-8") as f:
            committed = f.read()
        d = diff(committed, generate())
        self.assertEqual(d, [], f"docs/i18n/review-sheet.md lệch ARB ({len(d)} dòng khác); chạy `python3 tool/i18n_review_sheet.py` rồi commit.\n" + "\n".join(d[:20]))

    def test_deliberate_drift_is_detected(self):
        # Ca lệch cố ý: thêm một khóa vào bản ARB sao chép thì bảng sinh lại phải khác bảng đã commit.
        import json
        import shutil

        with tempfile.TemporaryDirectory() as d:
            for lang in ("vi", "en", "ja"):
                shutil.copy(os.path.join(ARB_DIR, f"app_{lang}.arb"), d)
            for lang in ("vi", "en", "ja"):
                p = os.path.join(d, f"app_{lang}.arb")
                with open(p, encoding="utf-8") as f:
                    data = json.load(f)
                data["zzDriftProbe"] = "chuỗi thử lệch"
                with open(p, "w", encoding="utf-8") as f:
                    json.dump(data, f, ensure_ascii=False)
            with open(COMMITTED, encoding="utf-8") as f:
                committed = f.read()
            drift = diff(committed, generate(d))
            self.assertTrue(any("zzDriftProbe" in l for l in drift), "thêm khóa mới phải làm bảng lệch")

    def test_header_counts_match_rows(self):
        with open(COMMITTED, encoding="utf-8") as f:
            text = f.read()
        total = len(re.findall(r"^\| `", text, flags=re.M))
        nums = [int(n.replace(".", "").replace(",", "")) for n in re.findall(r"(\d[\d.,]*) chuỗi", text)]
        self.assertTrue(nums, "đầu bảng phải nêu số chuỗi")
        self.assertIn(total, nums, f"số dòng của bảng ({total}) phải có trong phần tóm tắt đầu bảng {nums}")


if __name__ == "__main__":
    unittest.main(verbosity=2)

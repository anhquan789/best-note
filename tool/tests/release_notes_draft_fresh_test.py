#!/usr/bin/env python3
"""Q105: bản nháp `docs/release-notes-draft.md` đã commit phải khớp đầu ra hiện tại của `tool/release_notes_draft.py` (so với origin/main).
Lệch thì đỏ: thêm chức năng vào docs/features mà quên chạy `python3 tool/release_notes_draft.py --head HEAD` sẽ làm "Có gì mới" nháp cũ
(đúng lỗi `tool/release_readiness.py` từng báo: 69 chức năng so với 84). Bản nháp không có ngày sinh nên so nguyên văn.
Cần `origin/main` trong kho (CI checkout fetch-depth 0); không có thì bỏ qua và nói rõ.
Chạy: python3 tool/tests/release_notes_draft_fresh_test.py"""
import difflib
import os
import re
import subprocess
import sys
import tempfile
import unittest

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
COMMITTED = os.path.join(ROOT, "docs", "release-notes-draft.md")
TOOL = os.path.join(ROOT, "tool", "release_notes_draft.py")


def has_main():
    return subprocess.run(["git", "-C", ROOT, "rev-parse", "--verify", "-q", "origin/main"], capture_output=True).returncode == 0


def generate(dirs=None):
    with tempfile.TemporaryDirectory() as d:
        out = os.path.join(d, "draft.md")
        cmd = [sys.executable, TOOL, "--root", ROOT, "--head", "HEAD", "--out", out]
        if dirs is not None:
            cmd += ["--dirs", ",".join(dirs)]
        subprocess.run(cmd, check=True, capture_output=True)
        with open(out, encoding="utf-8") as f:
            return f.read()


def diff(committed, fresh):
    return [l for l in difflib.unified_diff(committed.splitlines(), fresh.splitlines(), "đã commit", "sinh lại", lineterm="", n=0) if not l.startswith(("---", "+++", "@@"))]


def feature_count(text):
    """Số chức năng người dùng thấy: dòng có nguồn, trước mục "Nội bộ"."""
    body = re.split(r"^## Nội bộ", text, maxsplit=1, flags=re.M)[0]
    return len(re.findall(r"_\(nguồn: docs/features/", body))


@unittest.skipUnless(has_main(), "không có origin/main (cần fetch-depth 0)")
class FreshDraft(unittest.TestCase):
    def test_committed_draft_matches_current_features(self):
        with open(COMMITTED, encoding="utf-8") as f:
            committed = f.read()
        fresh = generate()
        d = diff(committed, fresh)
        self.assertEqual(d, [], f"docs/release-notes-draft.md lệch ({feature_count(committed)} chức năng, sinh lại ra {feature_count(fresh)}); chạy `python3 tool/release_notes_draft.py --head HEAD` rồi commit.\n" + "\n".join(d[:20]))

    def test_deliberate_drift_is_detected(self):
        # Ca lệch cố ý: sinh lại chỉ từ một thư mục chức năng thì khác bản đã commit, và số chức năng khác hẳn.
        with open(COMMITTED, encoding="utf-8") as f:
            committed = f.read()
        one = generate(dirs=["note-actions"])
        self.assertNotEqual(diff(committed, one), [])
        self.assertLess(feature_count(one), feature_count(committed))

    def test_counts_are_consistent(self):
        with open(COMMITTED, encoding="utf-8") as f:
            text = f.read()
        self.assertGreater(feature_count(text), 0)


class Helpers(unittest.TestCase):
    def test_feature_count_ignores_internal_section(self):
        t = "## A\n\n- x _(nguồn: docs/features/a)_\n- y _(nguồn: docs/features/b)_\n\n## Nội bộ\n\n- z _(nguồn: docs/features/c)_\n"
        self.assertEqual(feature_count(t), 2)

    def test_diff_reports_changed_lines(self):
        self.assertEqual(diff("a\nb", "a\nb"), [])
        self.assertEqual(diff("a\nb", "a\nc"), ["-b", "+c"])


if __name__ == "__main__":
    unittest.main(verbosity=2)

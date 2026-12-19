#!/usr/bin/env python3
"""Q108: tệp sinh tự động có test chống lệch (mục lục chức năng, bản nháp Có gì mới, bảng duyệt i18n) phải có MỘT lệnh sinh lại đúng thứ tự
(`tool/regen_generated.sh`) và được nêu ở `docs/AGENT-PLAYBOOK.md` mục "Tệp sinh ra". Bài học #355: bản nháp sinh trước khi README của chính PR được commit
thì lệch trên merge-ref của PR. Chạy: python3 tool/tests/regen_generated_test.py"""
import os
import re
import subprocess
import unittest

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SCRIPT = os.path.join(ROOT, "tool", "regen_generated.sh")
PLAYBOOK = os.path.join(ROOT, "docs", "AGENT-PLAYBOOK.md")
GENERATED = ("docs/features/README.md", "docs/release-notes-draft.md", "docs/i18n/review-sheet.md")
COMMANDS = ("tool/features_index.py", "tool/release_notes_draft.py", "tool/i18n_review_sheet.py")


def _read(p):
    with open(p, encoding="utf-8") as f:
        return f.read()


def playbook_section(text):
    m = re.search(r"^## Tệp sinh ra\b.*?(?=^## |\Z)", text, re.S | re.M)
    return m.group(0) if m else ""


class Script(unittest.TestCase):
    def test_script_exists_and_is_executable(self):
        self.assertTrue(os.path.isfile(SCRIPT), "thiếu tool/regen_generated.sh")
        self.assertTrue(os.access(SCRIPT, os.X_OK), "tool/regen_generated.sh phải có quyền chạy (chmod +x)")

    def test_script_runs_every_generator_in_order(self):
        s = _read(SCRIPT)
        pos = [s.find(c) for c in COMMANDS]
        self.assertTrue(all(p >= 0 for p in pos), f"script phải gọi đủ {COMMANDS}")
        self.assertEqual(pos, sorted(pos), "thứ tự: mục lục, rồi bản nháp, rồi bảng i18n")
        self.assertIn("--head HEAD", s, "bản nháp phải sinh với --head HEAD (đọc README đã commit)")

    def test_script_refuses_uncommitted_feature_readmes(self):
        s = _read(SCRIPT)
        self.assertIn("git status --porcelain", s)
        self.assertRegex(s, r"commit", "phải nhắc commit README trước")
        self.assertIn("exit 1", s)

    def test_script_is_idempotent_on_current_tree(self):
        # Chạy hai lần liên tiếp: lần hai không được đổi gì (ba tệp sinh ra giữ nguyên nội dung).
        run = lambda: subprocess.run(["bash", SCRIPT], cwd=ROOT, capture_output=True, text=True)
        first = run()
        if first.returncode != 0:
            self.skipTest("cây làm việc có README chức năng chưa commit: " + first.stdout.strip()[:120])
        snap = {g: _read(os.path.join(ROOT, g)) for g in GENERATED}
        second = run()
        self.assertEqual(second.returncode, 0, second.stdout + second.stderr)
        self.assertEqual(snap, {g: _read(os.path.join(ROOT, g)) for g in GENERATED})


class Playbook(unittest.TestCase):
    def test_playbook_has_generated_files_section(self):
        sec = playbook_section(_read(PLAYBOOK))
        self.assertTrue(sec, "docs/AGENT-PLAYBOOK.md thiếu mục '## Tệp sinh ra'")
        for g in GENERATED:
            self.assertIn(g, sec, f"mục 'Tệp sinh ra' phải nêu {g}")
        self.assertIn("tool/regen_generated.sh", sec)
        self.assertRegex(sec, r"README.*commit.*(sinh lại|regen)", "phải nêu thứ tự: viết README, commit, rồi sinh lại")

    def test_section_helper(self):
        self.assertEqual(playbook_section("# a\n## Khác\nx\n"), "")
        self.assertIn("y", playbook_section("## Tệp sinh ra\ny\n## Sau\nz\n"))
        self.assertNotIn("z", playbook_section("## Tệp sinh ra\ny\n## Sau\nz\n"))


if __name__ == "__main__":
    unittest.main(verbosity=2)

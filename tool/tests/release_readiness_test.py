#!/usr/bin/env python3
"""Q102: test cho tool/release_readiness.py trên cây thư mục mẫu (có và không có blocker). Chạy: python3 tool/tests/release_readiness_test.py"""
import io
import os
import sys
import tempfile
import unittest
from contextlib import redirect_stdout

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import release_readiness as rr  # noqa: E402

NOTES = """final List<ReleaseNote> releaseNotes = [
  ReleaseNote(version: '{v}', date: DateTime(2026, 12, 3), items: (l) => [{items}]),
];
"""


def write(root, rel, text):
    p = os.path.join(root, rel)
    os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p, "w", encoding="utf-8") as f:
        f.write(text)


def tree(root, *, pub="0.1.0+1", note_v="0.1.0", note_items=4, draft_items=3, domain_lines=(), test_domain=True):
    write(root, "app/pubspec.yaml", f"name: x\nversion: {pub}\n")
    write(root, "app/lib/features/settings/release_notes.dart", NOTES.format(v=note_v, items=", ".join(f"l.item{i}" for i in range(note_items))))
    write(root, "app/lib/core/env/app_env.dart", "const a = 1;\n" + "\n".join(domain_lines) + "\n")
    if test_domain:
        write(root, "app/test/x_test.dart", "const h = 'dev.teamnotes.example';\n")  # test không tính
    draft = "# Có gì mới: BẢN NHÁP\n\n## Gói A\n\n" + "".join(f"- Mục {i}. _(nguồn: docs/features/f{i})_\n" for i in range(draft_items)) + "\n## Nội bộ (không đưa vào Có gì mới)\n\n- t1: nhánh `test/x` là việc nội bộ\n"
    write(root, "docs/release-notes-draft.md", draft)


class Readiness(unittest.TestCase):
    def setUp(self):
        self.root = tempfile.mkdtemp()

    def run_cli(self, *a):
        buf = io.StringIO()
        with redirect_stdout(buf):
            rc = rr.main(["--root", self.root, *a])
        return rc, buf.getvalue()

    def test_clean_tree_has_no_blockers_and_exit_0(self):
        tree(self.root)
        rc, out = self.run_cli()
        self.assertEqual(rc, 0, out)
        self.assertEqual(rr.check(self.root), [])
        self.assertIn("sạch", out)

    def test_fake_domain_in_lib_is_a_blocker_with_file_and_line(self):
        tree(self.root, domain_lines=["const h = 'staging.teamnotes.example';", "const ok = 'x';", "// teamnotes.example trong chú thích vẫn đếm"])
        b = rr.check(self.root)
        dom = [x for x in b if x.code == "domain"]
        self.assertEqual(len(dom), 1)
        self.assertIn("app/lib/core/env/app_env.dart:2", dom[0].detail)
        self.assertIn("app/lib/core/env/app_env.dart:4", dom[0].detail)
        self.assertIn("2 lần", dom[0].detail)
        rc, out = self.run_cli()
        self.assertEqual(rc, 1)
        self.assertIn("BLOCKER", out)

    def test_domain_in_tests_is_not_counted_but_in_android_config_is(self):
        tree(self.root, test_domain=True)
        self.assertEqual([x for x in rr.check(self.root) if x.code == "domain"], [])
        write(self.root, "app/android/app/src/main/AndroidManifest.xml", '<data android:host="teamnotes.example"/>\n')
        dom = [x for x in rr.check(self.root) if x.code == "domain"]
        self.assertEqual(len(dom), 1)
        self.assertIn("AndroidManifest.xml:1", dom[0].detail)

    def test_version_mismatch_between_pubspec_and_latest_release_note(self):
        tree(self.root, pub="0.2.0+3", note_v="0.1.0")
        v = [x for x in rr.check(self.root) if x.code == "version"]
        self.assertEqual(len(v), 1)
        self.assertIn("0.2.0", v[0].detail)
        self.assertIn("0.1.0", v[0].detail)

    def test_release_notes_older_than_features_since_release(self):
        tree(self.root, note_items=2, draft_items=5)
        n = [x for x in rr.check(self.root) if x.code == "notes"]
        self.assertEqual(len(n), 1)
        self.assertIn("2", n[0].detail)
        self.assertIn("5", n[0].detail)

    def test_notes_with_enough_items_is_clean_even_if_more_than_draft(self):
        tree(self.root, note_items=6, draft_items=5)
        self.assertEqual([x for x in rr.check(self.root) if x.code == "notes"], [])

    def test_internal_section_of_draft_is_not_counted(self):
        tree(self.root, note_items=3, draft_items=3)
        self.assertEqual([x for x in rr.check(self.root) if x.code == "notes"], [])

    def test_missing_files_are_reported_not_crashed(self):
        rc, out = self.run_cli()
        self.assertEqual(rc, 1)
        self.assertIn("BLOCKER", out)

    def test_all_blockers_at_once_exit_1(self):
        tree(self.root, pub="0.3.0", note_v="0.1.0", note_items=1, draft_items=4, domain_lines=["const h = 'teamnotes.example';"])
        codes = sorted(x.code for x in rr.check(self.root))
        self.assertEqual(codes, ["domain", "notes", "version"])
        self.assertEqual(self.run_cli()[0], 1)


if __name__ == "__main__":
    unittest.main(verbosity=2)

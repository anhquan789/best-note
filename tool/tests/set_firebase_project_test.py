#!/usr/bin/env python3
"""Đổi project Firebase bằng MỘT lệnh: tool/set_firebase_project.py <project-id>.
Đổi `.firebaserc` (default/dev/staging) và mọi lệnh `--project`/tên project trong tài liệu, chú thích, test needle; KHÔNG đụng `app/lib/firebase_options_*.dart`
(giá trị đó do FlutterFire sinh cho project mới), tài liệu lịch sử (docs/features, docs/tickets, BACKLOG) và không bao giờ ghi khóa/bí mật.
Chạy: python3 tool/tests/set_firebase_project_test.py"""
import json
import pathlib
import subprocess
import sys
import tempfile
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
SCRIPT = ROOT / "tool/set_firebase_project.py"


def run(root, *args):
    return subprocess.run([sys.executable, "-I", str(SCRIPT), "--root", str(root), *args], capture_output=True, text=True)


def tree(root):
    def w(rel, text):
        p = root / rel
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(text)
    w(".firebaserc", json.dumps({"projects": {"default": "old-proj", "dev": "old-proj", "staging": "old-proj"}}, indent=2))
    w("firebase/README.md", "firebase deploy --only firestore:rules --project old-proj\nProject `old-proj`\n")
    w("docs/qa/X.md", "dự án `old-proj`\n")
    w("docs/features/a/README.md", "lịch sử old-proj\n")
    w("docs/BACKLOG.md", "old-proj lịch sử\n")
    w("app/lib/firebase_options_dev.dart", "projectId: 'old-proj',\n")
    w("app/lib/data/firebase/firebase_init.dart", "/// cùng project `old-proj`\n")


class SetProject(unittest.TestCase):
    def setUp(self):
        self._t = tempfile.TemporaryDirectory()
        self.root = pathlib.Path(self._t.name)
        tree(self.root)

    def tearDown(self):
        self._t.cleanup()

    def test_changes_rc_docs_and_comments_but_not_options_or_history(self):
        r = run(self.root, "new-proj-1a2b3")
        self.assertEqual(r.returncode, 0, r.stderr)
        rc = json.loads((self.root / ".firebaserc").read_text())["projects"]
        self.assertEqual(set(rc.values()), {"new-proj-1a2b3"})
        self.assertIn("--project new-proj-1a2b3", (self.root / "firebase/README.md").read_text())
        self.assertIn("new-proj-1a2b3", (self.root / "docs/qa/X.md").read_text())
        for keep in ("app/lib/data/firebase/firebase_init.dart", "app/lib/firebase_options_dev.dart", "docs/features/a/README.md", "docs/BACKLOG.md"):
            self.assertIn("old-proj", (self.root / keep).read_text(), keep)

    def test_dry_run_changes_nothing_and_lists_files(self):
        before = (self.root / ".firebaserc").read_text()
        r = run(self.root, "new-proj-1a2b3", "--dry-run")
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertEqual((self.root / ".firebaserc").read_text(), before)
        self.assertIn(".firebaserc", r.stdout)

    def test_idempotent_second_run_changes_nothing(self):
        run(self.root, "new-proj-1a2b3")
        r = run(self.root, "new-proj-1a2b3")
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("không có gì để đổi", r.stdout)

    def test_rejects_bad_ids(self):
        for bad in ("", "Has Space", "UPPER", "a", "x" * 31, "-abc", "abc-", "../x", "a;b", "AIzaSyDUMMYDUMMYDUMMYDUMMYDUMMYDUMMY000"):
            self.assertNotEqual(run(self.root, bad).returncode, 0, bad)

    def test_real_repo_dry_run_leaves_options_files_alone(self):
        r = subprocess.run([sys.executable, "-I", str(SCRIPT), "--root", str(ROOT), "x-test-proj1", "--dry-run"], capture_output=True, text=True)
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertNotIn("firebase_options_", r.stdout)
        self.assertNotIn("docs/features", r.stdout)
        self.assertIn(".firebaserc", r.stdout)


if __name__ == "__main__":
    unittest.main()

#!/usr/bin/env python3
"""Q172: vùng Cloud Functions thống nhất với Firestore (`asia-east1`, SYNC-DESIGN §7 quyết định 3) và có hướng dẫn Blaze cho chủ dự án.
- `functions/src` không còn `asia-southeast1`; `index.ts` đặt `asia-east1`.
- `docs/ARCHITECTURE.md` không còn ghi Singapore làm vùng dữ liệu.
- `firebase/BLAZE-SETUP.md` có đủ các phần và CẢNH BÁO NGÂN SÁCH đứng TRƯỚC bước deploy.
Chạy: python3 tool/tests/functions_region_test.py"""
import pathlib
import re
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
PROJECT = __import__("json").loads((ROOT / ".firebaserc").read_text())["projects"]["default"]
OLD = "asia-southeast1"


class FunctionsRegion(unittest.TestCase):
    def test_functions_source_uses_asia_east1(self):
        src = (ROOT / "functions/src/index.ts").read_text()
        self.assertIn("region: 'asia-east1'", src)
        for p in (ROOT / "functions/src").rglob("*.ts"):
            self.assertNotIn(OLD, p.read_text(), str(p))

    def test_architecture_doc_region(self):
        text = (ROOT / "docs/ARCHITECTURE.md").read_text()
        self.assertIn("asia-east1", text)
        self.assertNotIn(OLD, text)
        self.assertNotRegex(text, r"Vùng dữ liệu[^\n]*Singapore")

    def test_no_old_region_outside_history_notes(self):
        # Chỉ được nhắc vùng cũ trong ghi chú lịch sử (SYNC-DESIGN, REALITY-CHECK, BACKLOG, R3-DESIGN) và chính test/hướng dẫn này.
        allowed = {"docs/SYNC-DESIGN.md", "docs/REALITY-CHECK.md", "docs/BACKLOG.md", "docs/R3-DESIGN.md", "tool/tests/functions_region_test.py", "firebase/BLAZE-SETUP.md"}
        bad = []
        for rel in ("README.md", "docs/ARCHITECTURE.md", "docs/R3-DESIGN.md", "firebase/README.md", "functions/src/index.ts", "functions/src/workspace.ts"):
            p = ROOT / rel
            if p.exists() and OLD in p.read_text() and rel not in allowed:
                bad.append(rel)
        self.assertEqual(bad, [])

    def test_blaze_setup_guide(self):
        p = ROOT / "firebase/BLAZE-SETUP.md"
        self.assertTrue(p.exists(), "thiếu firebase/BLAZE-SETUP.md")
        t = p.read_text()
        for needle in ("cảnh báo ngân sách", f"firebase deploy --only functions --project {PROJECT}", "createWorkspace", "nhật ký", "chi phí", "quay về", "KHÔNG làm"):
            self.assertRegex(t.lower(), re.escape(needle.lower()), needle)
        self.assertLess(t.lower().index("cảnh báo ngân sách"), t.index("firebase deploy --only functions"), "cảnh báo ngân sách phải đứng trước bước deploy")
        self.assertNotRegex(t, r"AIza|private_key|@[a-z0-9-]+\.(com|net)")


if __name__ == "__main__":
    unittest.main()

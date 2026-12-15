#!/usr/bin/env python3
"""LOGIC-FIRST L0: cấu hình Firebase trong kho công khai.
- `firebase/.firebaserc`: default, dev, staging trỏ `teamnotes-dev`; prod chưa có project nên không được trỏ tới `bestnote-*` cũ.
- `firebase/README.md` ghi lệnh chạy test Rules bằng Emulator.
- Không có tệp dịch vụ/bí mật bị commit (google-services.json, GoogleService-Info.plist, khóa service account).
Chạy: python3 tool/tests/firebase_config_test.py"""
import json
import pathlib
import subprocess
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]


class FirebaseConfig(unittest.TestCase):
    def test_firebaserc_points_to_teamnotes_dev(self):
        p = json.loads((ROOT / "firebase/.firebaserc").read_text())["projects"]
        for alias in ("default", "dev", "staging"):
            self.assertEqual(p.get(alias), "teamnotes-dev", alias)

    def test_prod_has_no_project_yet(self):
        p = json.loads((ROOT / "firebase/.firebaserc").read_text())["projects"]
        self.assertNotIn("prod", p, "prod chưa có project: không trỏ tới tên cũ bestnote-prod")
        self.assertFalse([v for v in p.values() if v.startswith("bestnote-")])

    def test_readme_documents_emulator_rules_tests(self):
        t = (ROOT / "firebase/README.md").read_text()
        for needle in ("cd firebase/rules-tests", "npm ci", "npm test", "Emulator", "teamnotes-dev", "không deploy"):
            self.assertIn(needle, t, needle)

    def test_no_secret_files_tracked(self):
        files = subprocess.run(["git", "ls-files"], cwd=ROOT, capture_output=True, text=True, check=True).stdout.splitlines()
        bad = [f for f in files if f.endswith(("google-services.json", "GoogleService-Info.plist")) or "serviceAccount" in f or f.endswith("-adminsdk.json")]
        self.assertEqual(bad, [])


if __name__ == "__main__":
    unittest.main()

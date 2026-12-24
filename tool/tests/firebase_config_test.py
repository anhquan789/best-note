#!/usr/bin/env python3
"""LOGIC-FIRST L0: cấu hình Firebase trong kho công khai.
- `firebase/.firebaserc`: default, dev, staging trỏ `best-note-cfce7`; prod chưa có project nên không được trỏ tới `bestnote-*` cũ.
- `firebase/README.md` ghi lệnh chạy test Rules bằng Emulator.
- Không có tệp dịch vụ/bí mật bị commit (google-services.json, GoogleService-Info.plist, khóa service account).
Chạy: python3 tool/tests/firebase_config_test.py"""
import json
import pathlib
import subprocess
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
PROJECT = json.loads((ROOT / ".firebaserc").read_text())["projects"]["default"]  # một nguồn: .firebaserc (đổi bằng tool/set_firebase_project.py)


class FirebaseConfig(unittest.TestCase):
    def test_firebaserc_aliases_share_one_project(self):
        p = json.loads((ROOT / ".firebaserc").read_text())["projects"]
        for alias in ("default", "dev", "staging"):
            self.assertEqual(p.get(alias), PROJECT, alias)

    def test_prod_has_no_project_yet(self):
        p = json.loads((ROOT / ".firebaserc").read_text())["projects"]
        self.assertNotIn("prod", p, "prod chưa có project: không trỏ tới tên cũ bestnote-prod")
        self.assertFalse([v for v in p.values() if v.startswith("bestnote-")])

    def test_readme_documents_emulator_rules_tests(self):
        t = (ROOT / "firebase/README.md").read_text()
        for needle in ("cd firebase/rules-tests", "npm ci", "npm test", "Emulator", PROJECT, "không deploy"):
            self.assertIn(needle, t, needle)

    def test_firebase_json_at_repo_root_with_no_path_outside_project(self):
        # firebase-tools 14 từ chối `deploy --only functions` khi nguồn Functions nằm ngoài thư mục chứa firebase.json ("../functions is outside of project directory").
        self.assertFalse((ROOT / "firebase/firebase.json").exists(), "chỉ một firebase.json, ở gốc repo")
        cfg = json.loads((ROOT / "firebase.json").read_text())
        paths = [cfg["firestore"]["rules"], cfg["firestore"]["indexes"], cfg["storage"]["rules"], cfg["hosting"]["public"]] + [f["source"] for f in cfg["functions"]]
        for path in paths:
            self.assertNotIn("..", path, path)
            self.assertTrue((ROOT / path).exists(), f"{path} phải tồn tại")
        self.assertEqual(cfg["functions"][0]["source"], "functions")

    def test_no_doc_or_ci_still_uses_old_config_location(self):
        out = subprocess.run(["git", "grep", "-n", "-e", "--config ../firebase.json", "--", ":!tool/tests"], cwd=ROOT, capture_output=True, text=True).stdout
        self.assertEqual(out, "", "đường dẫn cấu hình cũ còn sót")
        for f in ("firebase/BLAZE-SETUP.md", "firebase/README.md", "docs/qa/REAL-SYNC-CHECKLIST.md"):
            t = (ROOT / f).read_text()
            self.assertNotIn("cd firebase\nfirebase deploy", t, f)

    def test_functions_runtime_is_node22_everywhere(self):
        # Cloud Functions ngừng hỗ trợ Node 20 (2026-10-30): deploy báo "Runtime Node.js 20 was decommissioned".
        pkg = json.loads((ROOT / "functions/package.json").read_text())
        self.assertEqual(pkg["engines"]["node"], "22")
        self.assertTrue(pkg["devDependencies"]["@types/node"].lstrip("^").startswith("22."))
        ci = (ROOT / ".github/workflows/ci.yml").read_text()
        self.assertNotIn("node-version: 20", ci)
        for f in ("functions/README.md", "firebase/BLAZE-SETUP.md", "firebase/README.md"):
            t = (ROOT / f).read_text()
            self.assertNotRegex(t, r"Node 20|cần 20", f)

    def test_blaze_setup_has_deploy_lessons(self):
        t = (ROOT / "firebase/BLAZE-SETUP.md").read_text()
        for needle in ("roles/cloudbuild.builds.builder", "compute@developer.gserviceaccount.com", "functions:delete", "Failed to set invoker", "iam.allowedPolicyMemberDomains", "thư mục gốc repo", "Node 22", "set_firebase_project.py", "compute.googleapis.com", "gcloud auth login", "firebase logout"):
            self.assertIn(needle, t, needle)

    def test_no_secret_files_tracked(self):
        files = subprocess.run(["git", "ls-files"], cwd=ROOT, capture_output=True, text=True, check=True).stdout.splitlines()
        bad = [f for f in files if f.endswith(("google-services.json", "GoogleService-Info.plist")) or "serviceAccount" in f or f.endswith("-adminsdk.json")]
        self.assertEqual(bad, [])


if __name__ == "__main__":
    unittest.main()

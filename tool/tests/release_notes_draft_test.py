#!/usr/bin/env python3
"""Test cho tool/release_notes_draft.py trên cây docs mẫu (không cần Flutter/git). Chạy: python3 tool/tests/release_notes_draft_test.py"""
import os
import re
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
import release_notes_draft as rn  # noqa: E402

BACKLOG = """# Backlog
### Pha B
- [x] **WP-01** (xong, #115) Menu hành động, ghi nhanh, ghim/gần đây: `SCR-NOTE-ACTIONS`
- [~] **WP-10** Họp và ghi chú trên lịch: `SCR-MEET-MARKS`
- [ ] **WP-19** Trợ năng và hiệu năng: bảng tương phản
"""

FEATURES = {
    "note-actions": """# Q40: Menu hành động của ghi chú (WP-01)

> Nhánh: `feat/note-actions` · Ngày: 2026-11-20 · PR: #115 · Gói: WP-01

Menu hành động ghi chú gồm ghim, chuyển thư mục, nhân đôi và xóa (lát 2). Ảnh ở dưới.

## Thay đổi
- Thêm `NoteActionsSheet` ở `app/lib/features/notes/note_actions_sheet.dart` (PR #115, Q40).
""",
    "meet-marks": """# Dấu họp trên lịch

> Nhánh: `feat/meet-marks` · Gói: WP-10

## Thay đổi
- Lịch hiện chấm nhỏ ở ngày có ghi chú họp, chạm để xem danh sách.
- Chi tiết khác.
""",
    "perf-test": """# Q67: ngân sách khởi động

> Nhánh: `test/perf-cold-start-budget` · Gói: WP-19

## Thay đổi
- Chỉ thêm test.
""",
    "no-wp": """# Tìm kiếm theo thẻ

> Nhánh: `feat/tag-search`

Tìm ghi chú theo thẻ ngay trong ô tìm kiếm.
""",
    "path-only": """# Q55: quét tệp

> Nhánh: `fix/scan` · Gói: WP-01

## Thay đổi
- Sửa `lib/data/x.dart` và `test/y_test.dart`.
""",
}


def make(root):
    os.makedirs(os.path.join(root, "docs", "features"), exist_ok=True)
    with open(os.path.join(root, "docs", "BACKLOG.md"), "w", encoding="utf-8") as f:
        f.write(BACKLOG)
    for name, text in FEATURES.items():
        d = os.path.join(root, "docs", "features", name)
        os.makedirs(d, exist_ok=True)
        with open(os.path.join(d, "README.md"), "w", encoding="utf-8") as f:
            f.write(text)
    os.makedirs(os.path.join(root, "docs", "features", "no-readme"), exist_ok=True)


class DraftTest(unittest.TestCase):
    def setUp(self):
        self.root = tempfile.mkdtemp()
        make(self.root)
        self.names = list(FEATURES) + ["no-readme"]
        self.md = rn.build_draft(self.root, self.names)

    def test_only_user_facing_branches_become_lines(self):
        lines = [l for l in self.md.split("\n") if l.startswith("- ") and "nguồn:" in l]
        sources = [re.search(r"docs/features/([\w-]+)", l).group(1) for l in lines]
        self.assertEqual(sorted(sources), ["meet-marks", "no-wp", "note-actions", "path-only"])

    def test_every_source_dir_exists(self):
        for m in re.finditer(r"docs/features/([\w-]+)", self.md):
            self.assertTrue(os.path.isdir(os.path.join(self.root, "docs", "features", m.group(1))), m.group(1))

    def test_no_internal_names_in_user_lines(self):
        user = [l for l in self.md.split("\n") if l.startswith("- ") and "nguồn:" in l]
        for l in user:
            text = l.split("_(nguồn")[0]
            for bad in (r"\bQ\d+\b", r"WP-\d+", r"#\d+", r"\bPR\b", r"\blát\b", r"\.dart", r"`", r"SCR-"):
                self.assertIsNone(re.search(bad, text), f"{bad} trong: {text}")

    def test_sentences_come_from_readme_not_invented(self):
        self.assertIn("Lịch hiện chấm nhỏ ở ngày có ghi chú họp, chạm để xem danh sách.", self.md)
        self.assertIn("Tìm ghi chú theo thẻ ngay trong ô tìm kiếm.", self.md)
        self.assertIn("Menu hành động ghi chú gồm ghim, chuyển thư mục, nhân đôi và xóa", self.md)

    def test_path_only_sentence_falls_back_to_title(self):
        line = [l for l in self.md.split("\n") if "docs/features/path-only" in l][0]
        self.assertTrue(line.startswith("- Quét tệp."), line)

    def test_grouped_by_work_package_title(self):
        self.assertIn("## Menu hành động, ghi nhanh, ghim/gần đây", self.md)
        self.assertIn("## Họp và ghi chú trên lịch", self.md)
        self.assertIn("## Khác", self.md)
        self.assertLess(self.md.index("## Menu hành động"), self.md.index("## Họp và ghi chú"))

    def test_internal_and_missing_readme_are_listed_not_invented(self):
        tail = self.md.split("## Nội bộ")[1]
        self.assertIn("perf-test", tail)
        self.assertIn("no-readme", tail)
        self.assertNotIn("ngân sách khởi động", self.md.split("## Nội bộ")[0])

    def test_header_says_draft_and_owner_reviews(self):
        self.assertIn("BẢN NHÁP", self.md)
        self.assertIn("chủ dự án", self.md)

    def test_each_included_dir_appears_once_as_a_line(self):
        for n in ("meet-marks", "no-wp", "note-actions", "path-only"):
            self.assertEqual(self.md.count(f"docs/features/{n}"), 1, n)

    def test_dangling_sentence_after_removing_internal_names_falls_back(self):
        d = os.path.join(self.root, "docs", "features", "dangling")
        os.makedirs(d)
        with open(os.path.join(d, "README.md"), "w", encoding="utf-8") as f:
            f.write("# Hiện diện khi sửa\n\n> Nhánh: `feat/presence`\n\nMã màn hình: SCR-EDIT-PRES.\n")
        md = rn.build_draft(self.root, ["dangling"])
        self.assertIn("- Hiện diện khi sửa. _(nguồn: docs/features/dangling)_", md)
        self.assertNotIn("Mã màn hình", md)

    def test_technical_only_features_go_to_internal(self):
        d = os.path.join(self.root, "docs", "features", "techy")
        os.makedirs(d)
        with open(os.path.join(d, "README.md"), "w", encoding="utf-8") as f:
            f.write("# Q61 lát 3: mã lỗi có kiểu (ErrCode) thay bảng tra chữ\n\n> Nhánh: `feat/i18n-data-layer-3`\n\nĐổi `errMsg` sang ErrCode và ARB.\n")
        md = rn.build_draft(self.root, ["techy"])
        self.assertNotIn("docs/features/techy", md.split("## Nội bộ")[0])
        self.assertIn("techy", md.split("## Nội bộ")[1])

    def test_group_title_has_no_parentheses(self):
        self.assertEqual(rn.wp_titles(self.root)["01"], "Menu hành động, ghi nhanh, ghim/gần đây")

    def test_sanitize(self):
        self.assertEqual(rn.sanitize("Thêm menu (PR #115, Q40, WP-01, lát 2) cho ghi chú."), "Thêm menu cho ghi chú.")

    def test_cli_writes_file(self):
        out = os.path.join(self.root, "out", "draft.md")
        rc = rn.main(["--root", self.root, "--dirs", ",".join(self.names), "--out", out])
        self.assertEqual(rc, 0)
        with open(out, encoding="utf-8") as f:
            self.assertIn("BẢN NHÁP", f.read())

    def test_cli_missing_features_dir_fails(self):
        self.assertEqual(rn.main(["--root", os.path.join(self.root, "none"), "--dirs", "a"]), 2)

    def test_real_repo_every_line_points_to_real_dir(self):
        root = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
        feats = os.path.join(root, "docs", "features")
        if not os.path.isdir(feats):
            self.skipTest("không có docs/features")
        names = sorted(d for d in os.listdir(feats) if os.path.isdir(os.path.join(feats, d)))
        md = rn.build_draft(root, names)
        for m in re.finditer(r"docs/features/([\w.-]+)", md):
            self.assertTrue(os.path.isdir(os.path.join(feats, m.group(1))), m.group(1))
        user = md.split("## Nội bộ")[0]
        for l in user.split("\n"):
            if l.startswith("- ") and "nguồn:" in l:
                text = l.split("_(nguồn")[0]
                for bad in (r"\bQ\d+\b", r"WP-\d+", r"#\d+", r"\bPR\b", r"\.dart"):
                    self.assertIsNone(re.search(bad, text), f"{bad} trong: {text}")


if __name__ == "__main__":
    unittest.main()

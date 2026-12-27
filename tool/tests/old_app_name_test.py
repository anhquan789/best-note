#!/usr/bin/env python3
"""Q358: tên app là Best Note. Tên cũ "Team Calendar Notes" / "Team Notes" không được quay lại trong prototype, trang web, mã app và tài liệu đang dùng.
Tài liệu lịch sử (BACKLOG, docs/features, docs/tickets, docs/qa) và test kiểm tên (app_name_test.dart, liệt kê tên cũ để chắc app không dùng) được giữ nguyên.
Tên miền `teamnotes.example` chưa đổi (chờ chủ dự án) nên không bị quét. Chạy: python3 tool/tests/old_app_name_test.py"""
import os
import re
import unittest

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OLD = re.compile(r"Team Calendar Notes|Team Notes(?!\w)|TeamNotes\b|Team Calendar\b")
SCAN = ["design/prototype", "web", "app/lib", "docs"]
SKIP_DIRS = {"node_modules", "build", ".dart_tool", "features", "tickets", "qa", "ui-compare", "i18n"}
SKIP_FILES = {"docs/BACKLOG.md", "docs/release-notes-draft.md"}
EXTS = {".html", ".js", ".css", ".md", ".dart", ".arb", ".json", ".txt"}


def files():
    for top in SCAN:
        for d, dirs, names in os.walk(os.path.join(ROOT, top)):
            dirs[:] = [x for x in dirs if x not in SKIP_DIRS]
            for n in names:
                p = os.path.join(d, n)
                rel = os.path.relpath(p, ROOT)
                if os.path.splitext(n)[1] in EXTS and rel not in SKIP_FILES:
                    yield rel, p


class OldNameTest(unittest.TestCase):
    def test_no_old_app_name(self):
        found = []
        for rel, p in files():
            with open(p, encoding="utf-8", errors="ignore") as fh:
                for i, line in enumerate(fh, 1):
                    if OLD.search(line):
                        found.append(f"{rel}:{i}: {line.strip()[:90]}")
        self.assertEqual(found, [], "tên cũ còn trong:\n" + "\n".join(found[:40]))


if __name__ == "__main__":
    unittest.main()

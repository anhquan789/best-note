#!/usr/bin/env python3
"""Q367: mọi địa chỉ mẫu (`*.example`, `@example.com`) còn trong app/lib phải được liệt kê trong docs/OWNER-DECISIONS.md
(việc chờ chủ dự án điền địa chỉ thật). Bỏ qua `app/lib/data/fake/` (dữ liệu giả chỉ ở debug/test) và `web/` (có test riêng, Q366). Thêm địa chỉ mẫu mới mà quên ghi vào tài liệu thì test đỏ; tài liệu ghi địa chỉ đã bỏ khỏi mã cũng đỏ.
Chạy: python3 tool/tests/sample_addresses_test.py"""
import os
import re
import unittest

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
DOC = os.path.join(ROOT, "docs", "OWNER-DECISIONS.md")
ADDR = re.compile(r"[\w.+-]+@example\.com|[\w.+-]*[\w-]+\.example\b|[\w.+-]+@[\w.-]+\.example\b")
SKIP = {"app_localizations.dart", "app_localizations_vi.dart", "app_localizations_en.dart", "app_localizations_ja.dart"}


def used():
    found = {}
    for top in ("app/lib",):
        for d, _, names in os.walk(os.path.join(ROOT, top)):
            if os.sep + os.path.join("data", "fake") in d + os.sep:
                continue  # dữ liệu giả chỉ dựng ở debug/test (`releaseModeProvider` false), người dùng bản thật không thấy
            for n in names:
                if n in SKIP or os.path.splitext(n)[1] not in {".dart", ".arb", ".html", ".js"}:
                    continue
                p = os.path.join(d, n)
                with open(p, encoding="utf-8", errors="ignore") as f:
                    for i, line in enumerate(f, 1):
                        if line.lstrip().startswith(("///", "//")):
                            continue
                        for m in ADDR.findall(line):
                            found.setdefault(m, f"{os.path.relpath(p, ROOT)}:{i}")
    return found


class SampleAddressesTest(unittest.TestCase):
    def test_doc_exists(self):
        self.assertTrue(os.path.exists(DOC), "thiếu docs/OWNER-DECISIONS.md")

    def test_every_sample_address_is_listed(self):
        doc = open(DOC, encoding="utf-8").read() if os.path.exists(DOC) else ""
        missing = [f"{a} ({w})" for a, w in sorted(used().items()) if a not in doc]
        self.assertEqual(missing, [], "địa chỉ mẫu chưa ghi vào docs/OWNER-DECISIONS.md:\n" + "\n".join(missing))

    def test_no_stale_entries(self):
        if not os.path.exists(DOC):
            self.skipTest("chưa có tài liệu")
        doc = open(DOC, encoding="utf-8").read()
        listed = set(re.findall(r"`([^`\s]+(?:\.example|@example\.com))`", doc))
        stale = sorted(a for a in listed if a not in used())
        self.assertEqual(stale, [], "tài liệu ghi địa chỉ không còn trong mã: " + ", ".join(stale))


if __name__ == "__main__":
    unittest.main()

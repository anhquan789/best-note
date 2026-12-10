#!/usr/bin/env python3
"""Test cho tool/dead_code_scan.py trên cây app/lib mẫu (không cần Flutter). Chạy: python3 tool/tests/dead_code_scan_test.py"""
import json
import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
import dead_code_scan as scan  # noqa: E402


def write(root, rel, text):
    path = os.path.join(root, rel)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)


class ScanTest(unittest.TestCase):
    def setUp(self):
        self.root = tempfile.mkdtemp()
        lib = "app/lib"
        write(self.root, f"{lib}/a.dart", """
/// Dùng ở b.dart.
String usedFn() => 'x';
String unusedFn() => 'y'; // không ai gọi
String onlyTestFn() => 'z';
String selfOnlyFn() => 'w';
String useSelf() => selfOnlyFn();
const usedConst = 1;
const unusedConst = 2;
class UsedClass {
  const UsedClass();
  static int usedStatic() => 1;
  static int unusedStatic() => 2;
  static const int unusedStaticConst = 3;
}
class UnusedClass {
  const UnusedClass();
  UnusedClass copy() => const UnusedClass();
}
enum UnusedEnum { a, b }
extension UnusedExt on String { int get len2 => length; }
@visibleForTesting
String keptForTests() => 'k';
String _privateUnused() => 'p';
String mentionedOnlyInComment() => 'm';
// mentionedOnlyInComment trong chú thích không tính là dùng
""")
        write(self.root, f"{lib}/b.dart", """
import 'a.dart';
void main() { usedFn(); useSelf(); print(usedConst); const UsedClass(); UsedClass.usedStatic(); }
""")
        write(self.root, f"{lib}/data.g.dart", "String generatedUnused() => 'g';\n")
        write(self.root, "app/test/a_test.dart", "import 'package:app/a.dart';\nvoid main() { onlyTestFn(); }\n")
        write(self.root, f"{lib}/l10n/app_vi.arb", json.dumps({"@@locale": "vi", "keyUsed": "a", "keyUnused": "b", "keyTestOnly": "c", "@keyUsed": {}}))
        write(self.root, f"{lib}/l10n/app_localizations.dart", "String get keyUsed => ''; String get keyUnused => '';\n")
        write(self.root, f"{lib}/c.dart", "void c(dynamic l) { l.keyUsed; }\n")
        write(self.root, "app/test/k_test.dart", "void main() { l.keyTestOnly; }\n")
        self.result = scan.scan(self.root)

    def names(self, cat):
        return sorted(s.name for s in self.result[cat])

    def test_unused_symbols_found(self):
        got = self.names("unused")
        for n in ["unusedFn", "unusedConst", "UnusedClass", "UnusedEnum", "unusedStatic", "unusedStaticConst", "mentionedOnlyInComment"]:
            self.assertIn(n, got)

    def test_used_symbols_not_reported(self):
        allnames = self.names("unused") + self.names("test_only") + self.names("file_internal")
        for n in ["usedFn", "usedConst", "UsedClass", "usedStatic", "main", "useSelf"]:
            self.assertNotIn(n, allnames)

    def test_test_only_and_file_internal(self):
        self.assertEqual(self.names("test_only"), ["onlyTestFn"])
        self.assertEqual(self.names("file_internal"), ["selfOnlyFn"])

    def test_class_used_only_by_its_own_body_is_still_unused(self):
        self.assertIn("UnusedClass", self.names("unused"))

    def test_visible_for_testing_private_and_generated_are_skipped(self):
        allnames = self.names("unused") + self.names("test_only") + self.names("file_internal")
        for n in ["keptForTests", "_privateUnused", "generatedUnused"]:
            self.assertNotIn(n, allnames)

    def test_named_extensions_are_not_reported(self):
        allnames = self.names("unused") + self.names("test_only") + self.names("file_internal")
        self.assertNotIn("UnusedExt", allnames)

    def test_arb_keys(self):
        self.assertEqual(self.names("unused_arb"), ["keyUnused"])
        self.assertEqual(self.names("test_only_arb"), ["keyTestOnly"])

    def test_allowlist_moves_to_allowed_with_reason(self):
        res = scan.scan(self.root, allow={"unusedFn": "cổng công khai"})
        self.assertNotIn("unusedFn", [s.name for s in res["unused"]])
        self.assertEqual([(s.name, s.reason) for s in res["allowed"]], [("unusedFn", "cổng công khai")])

    def test_allowlist_parse(self):
        p = os.path.join(self.root, "allow.txt")
        with open(p, "w", encoding="utf-8") as f:
            f.write("# chú thích\nfoo  # lý do dài đủ\n\nbar # lý do khác\n")
        self.assertEqual(scan.load_allow(p), {"foo": "lý do dài đủ", "bar": "lý do khác"})

    def test_allowlist_entry_without_reason_is_rejected(self):
        p = os.path.join(self.root, "allow.txt")
        with open(p, "w", encoding="utf-8") as f:
            f.write("foo\n")
        with self.assertRaises(ValueError):
            scan.load_allow(p)

    def test_cli_exit_codes(self):
        self.assertEqual(scan.main(["--root", self.root, "--check"]), 1)
        allow = os.path.join(self.root, "allow.txt")
        names = self.names("unused") + self.names("unused_arb")
        with open(allow, "w", encoding="utf-8") as f:
            f.write("".join(f"{n}  # cố ý giữ cho thử nghiệm\n" for n in names))
        self.assertEqual(scan.main(["--root", self.root, "--check", "--allow", allow]), 0)
        self.assertEqual(scan.main(["--root", os.path.join(self.root, "none")]), 2)

    def test_require_wp_rejects_reasons_without_work_package(self):
        allow = os.path.join(self.root, "allow.txt")
        names = self.names("unused") + self.names("unused_arb")
        with open(allow, "w", encoding="utf-8") as f:
            f.write("".join(f"{n}  # cố ý giữ cho thử nghiệm\n" for n in names))
        self.assertEqual(scan.main(["--root", self.root, "--check", "--allow", allow, "--require-wp"]), 1)
        with open(allow, "w", encoding="utf-8") as f:
            f.write("".join(f"{n}  # WP-12: chờ nối màn SCR-X\n" for n in names))
        self.assertEqual(scan.main(["--root", self.root, "--check", "--allow", allow, "--require-wp"]), 0)

    def test_report_lists_file_and_line(self):
        text = scan.render(self.result)
        self.assertIn("unusedFn", text)
        self.assertIn("app/lib/a.dart:", text)


if __name__ == "__main__":
    unittest.main()

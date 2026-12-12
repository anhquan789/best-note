#!/usr/bin/env python3
"""Q103: test cho tool/backlog_lint.py trên BACKLOG mẫu (đúng và sai từng ca) và trên docs/BACKLOG.md thật. Chạy: python3 tool/tests/backlog_lint_test.py"""
import os
import sys
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
sys.path.insert(0, os.path.join(HERE, ".."))
import backlog_lint as bl  # noqa: E402

HEAD = "# Backlog\n\n## 3. Hàng đợi hiện tại (làm từ trên xuống)\n| # | Nhánh | Nội dung | Nghiệm thu |\n|---|---|---|---|\n"
TAIL = "\n## 4. Gói công việc\n- [x] **WP-01** (xong Q61, Q62) Việc cũ\n\n## 5. Theo dõi\n"


def doc(rows, tail=TAIL):
    return HEAD + "\n".join(rows) + "\n" + tail


OK1 = "| Q10 | `feat/a` | Làm A | Test xanh |"
OK2 = "| Q11 | `test/b` | Làm B với `a|b` trong mã | Test xanh |"
OK3 = "| Q12 | `chore/c` | Làm C | Ảnh |"


class Lint(unittest.TestCase):
    def test_valid_backlog_is_clean(self):
        self.assertEqual(bl.lint(doc([OK1, OK2, OK3])), [])

    def test_pipe_inside_backticks_does_not_split_columns(self):
        self.assertEqual(bl.split_row(OK2), ["Q11", "`test/b`", "Làm B với `a|b` trong mã", "Test xanh"])

    def test_duplicate_code(self):
        got = bl.lint(doc([OK1, "| Q10 | `feat/z` | Trùng | x |"]))
        self.assertTrue(any("trùng" in e and "Q10" in e for e in got), got)

    def test_codes_must_increase(self):
        got = bl.lint(doc([OK2, OK1]))
        self.assertTrue(any("tăng dần" in e for e in got), got)

    def test_too_few_columns(self):
        got = bl.lint(doc([OK1, "| Q11 | `test/b` | Thiếu cột nghiệm thu |"]))
        self.assertTrue(any("4 cột" in e and "Q11" in e for e in got), got)

    def test_too_many_columns(self):
        got = bl.lint(doc(["| Q10 | `feat/a` | A | B | thừa |"]))
        self.assertTrue(any("4 cột" in e for e in got), got)

    def test_empty_cell(self):
        got = bl.lint(doc(["| Q10 | `feat/a` |  | Test |"]))
        self.assertTrue(any("trống" in e for e in got), got)

    def test_bad_code_format(self):
        got = bl.lint(doc(["| 10 | `feat/a` | A | B |"]))
        self.assertTrue(any("mã" in e for e in got), got)

    def test_branch_prefix(self):
        for b in ("feat/x", "fix/x", "chore/x", "test/x", "perf/x", "docs/x"):
            self.assertEqual(bl.lint(doc([f"| Q10 | `{b}` | A | B |"])), [], b)
        for b in ("task/x", "main", "feature/x", "x"):
            got = bl.lint(doc([f"| Q10 | `{b}` | A | B |"]))
            self.assertTrue(any("nhánh" in e for e in got), (b, got))

    def test_queued_code_marked_done_in_section_4(self):
        got = bl.lint(doc([OK1, OK2], tail="\n## 4. Gói công việc\n- [~] **WP-02** (xong Q10, #121) Đang làm\n\n## 5. Theo dõi\n"))
        self.assertTrue(any("Q10" in e and "xong" in e for e in got), got)

    def test_done_code_not_in_queue_is_fine(self):
        self.assertEqual(bl.lint(doc([OK1], tail="\n## 4. G\n- xong Q9 và xong Q8\n\n## 5. T\n")), [])

    def test_missing_section_3_is_reported(self):
        self.assertTrue(bl.lint("# không có mục nào\n"))

    def test_empty_queue_is_allowed(self):
        self.assertEqual(bl.lint(doc([])), [])


class RealBacklog(unittest.TestCase):
    def test_real_backlog_is_clean(self):
        with open(os.path.join(ROOT, "docs", "BACKLOG.md"), encoding="utf-8") as f:
            errors = bl.lint(f.read())
        self.assertEqual(errors, [], "docs/BACKLOG.md vi phạm lint:\n" + "\n".join(errors))

    def test_cli_exit_codes(self):
        import tempfile

        with tempfile.TemporaryDirectory() as d:
            good, bad = os.path.join(d, "g.md"), os.path.join(d, "b.md")
            open(good, "w", encoding="utf-8").write(doc([OK1]))
            open(bad, "w", encoding="utf-8").write(doc(["| Q10 | `x/a` | A | B |"]))
            self.assertEqual(bl.main(["--file", good]), 0)
            self.assertEqual(bl.main(["--file", bad]), 1)


if __name__ == "__main__":
    unittest.main(verbosity=2)

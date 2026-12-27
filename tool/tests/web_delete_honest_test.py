#!/usr/bin/env python3
"""Q366: `web/public/delete-account.html` phải nói đúng việc đang có. Trang này KHÔNG gọi máy chủ nên không được:
- báo "đã nhận yêu cầu" / hiện mã yêu cầu / hứa số ngày xóa (khi chưa có lời gọi máy chủ);
- có biểu mẫu nhập email, ô nhập, nút "Xác minh bằng Google/Apple" giả;
- còn câu "giả định", email mẫu có tên người, mã nội bộ.
Phải có cả vi/en/ja, các bước xóa trong app, dữ liệu bị xóa/ở lại, nói rõ yêu cầu qua web chưa mở; có `lang`, `<main>`, tiêu đề, không hardcode màu.
Chạy: python3 tool/tests/web_delete_honest_test.py"""
import os
import re
import unittest

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
PAGE = os.path.join(ROOT, "web", "public", "delete-account.html")

RECEIVED = re.compile(r"Đã nhận yêu cầu|Request received|リクエストを受け付けました|Mã yêu cầu|Request code|リクエスト番号|DEL-\d", re.I)
SERVER_CALL = re.compile(r"\bfetch\s*\(|XMLHttpRequest|httpsCallable|firebase\.functions|navigator\.sendBeacon")
PROMISE_DAYS = re.compile(r"30 ngày|30 days|30日")
ASSUME = re.compile(r"giả định|assumption|仮|TODO|mô phỏng|T\d{3}\b|SCR-|WP-|NFR-", re.I)
SAMPLE_PEOPLE = re.compile(r"(quan|khac|lan|hoa)[.\w]*@example\.com", re.I)
HEX = re.compile(r"#[0-9a-fA-F]{3,8}\b")
RGB = re.compile(r"\b(?:rgba?|hsla?)\(")


def page():
    with open(PAGE, encoding="utf-8") as f:
        return f.read()


class WebDeleteHonestTest(unittest.TestCase):
    def test_no_fake_received_without_server_call(self):
        h = page()
        if RECEIVED.search(h):
            self.assertRegex(h, SERVER_CALL, "trang nói đã nhận yêu cầu nhưng không có lời gọi máy chủ")

    def test_no_fake_flow(self):
        h = page()
        self.assertNotRegex(h, RECEIVED)
        self.assertNotRegex(h, PROMISE_DAYS, "số ngày xóa chưa chốt, không được hứa")
        self.assertNotRegex(h, ASSUME)
        self.assertNotRegex(h, SAMPLE_PEOPLE)
        for tag in ("<form", "<input", "<textarea", "<dialog", "prov google", "prov apple", "setTimeout"):
            self.assertNotIn(tag, h, tag)

    def test_says_what_is_true(self):
        h = page()
        for lang in ("vi", "en", "ja"):
            self.assertRegex(h, rf'lang="{lang}"', lang)
        for needle in ("Cài đặt", "Settings", "設定", "Thành viên cũ", "Former member", "元メンバー", "chưa mở", "not available yet", "まだ利用できません"):
            self.assertIn(needle, h, needle)

    def test_says_personal_notes_are_deleted(self):
        """AccountDeletionService xóa cả ghi chú, lịch, việc của không gian cá nhân trên máy chủ: phải nói ra, đó là phần người dùng mất nhiều nhất."""
        h = page()
        for needle in ("trong không gian cá nhân", "in your personal workspace", "個人ワークスペースの"):
            self.assertIn(needle, h, needle)

    def test_accessible_and_themed(self):
        h = page()
        self.assertIn("<main", h)
        self.assertEqual(len(re.findall(r"<h1\b", h)), 3, "mỗi ngôn ngữ một h1")
        self.assertRegex(h, r'<html lang="')
        css = "\n".join(re.findall(r"<style>(.*?)</style>", h, re.S))
        self.assertNotRegex(re.sub(r"[^{};]*\{", "{", css), HEX)
        self.assertNotRegex(css, RGB)


if __name__ == "__main__":
    unittest.main()

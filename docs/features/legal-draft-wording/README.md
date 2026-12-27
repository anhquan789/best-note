# Màn điều khoản: bỏ mã nội bộ, ghi chú bản nháp đúng (Q367)

> Nhánh: `fix/legal-draft-wording` · Ngày: 2026-12-28 · **Chữ mới (vi/en/ja) chờ chủ dự án duyệt.**

## Vấn đề
Ghi chú đầu màn điều khoản ghi "(T701/T702)" (mã việc nội bộ) cho người dùng ở cả vi/en/ja.

## Việc đã làm
| Khóa | Trước | Sau (vi) |
|---|---|---|
| `authLegalDraftNote` | "Bản nháp minh họa để thử bố cục. Nội dung pháp lý chính thức do bộ phận pháp lý soạn (T701/T702)…" | "Đây là bản nháp, chưa phải văn bản chính thức. Khi có bản chính thức, nội dung này sẽ được thay. Trang mở theo ngôn ngữ giao diện của bạn." |
| `authLegalP4Text` | "…xóa tài khoản ngay trong app **hoặc qua trang web**…" | "…xóa tài khoản ngay trong app…" (xóa qua web chưa mở, Q366) |

`authLegalP4Text` là chỗ thứ hai tôi thấy khi chụp ảnh: điều khoản hứa một cách xóa chưa có. Bản en/ja sửa tương ứng.

## Kiểm thử
- `test/l10n/no_internal_codes_test.dart` nới regex: chặn thêm `T000`, `WP-`, `D-000`, `TODO` ở mọi chuỗi vi/en/ja (đỏ trước: bắt đúng `authLegalDraftNote` ×3).
- `test/auth/legal_draft_shots_test.dart`: ghi chú hiện đúng, không có "T701", điều khoản không nhắc "trang web" (vi/en/ja, sáng/tối) và sinh ảnh.
- `tool/tests/sample_addresses_test.py` (trong `run_all.sh`): mọi địa chỉ mẫu `.example` / `@example.com` trong `app/lib` phải có trong `docs/OWNER-DECISIONS.md`.

## Rà địa chỉ, trang web, liên kết hiện trong app
Quét mọi chuỗi vi/en/ja và mã Dart (bản thật và bản dùng thử). Chỉ còn: `support@teamnotes.example`, `dev.`/`staging.teamnotes.example` (chỉ flavor dev/staging; prod ẩn), và `quan@example.com` trong ví dụ báo lỗi. Đã liệt kê trong [`docs/OWNER-DECISIONS.md`](../../OWNER-DECISIONS.md); không tự đặt địa chỉ mới.

## Ảnh chụp
`screenshots/legal-{vi,en,ja}-{light,dark}.png`.

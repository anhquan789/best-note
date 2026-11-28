# SECURITY-SCAN — quét an toàn `design/prototype/` (T205sf)

> Ngày quét: 2026-10-26 (cuối phiên T205sf). Phạm vi: toàn bộ `design/prototype/` (210 tệp: 167 html, 22 js, 13 css, 5 md, 3 py) trước khi push. Người quét: UX designer (Claude), bằng `grep -rnE` có hệ thống; chưa dùng công cụ quét secret chuyên dụng (đề xuất chạy thêm gitleaks trước PR).

## Phương pháp
1. Secret: mẫu `AIza…`, `sk-…`, `ghp_/gho_`, `xox[bap]-`, `AKIA…`, `-----BEGIN … PRIVATE`, `private_key`, `client_secret`, `api_key`, `secret_key`, `bearer <chuỗi dài>`; từ khóa password/mật khẩu/token/passcode (đọc từng dòng khớp).
2. URL: mọi `http(s)://…`, rồi lọc `w3.org`, `localhost`, `.example`; thêm quét tên miền trần (`x.com/.vn/.jp/.app/.io…`).
3. Email: mọi địa chỉ `x@y.z`; chỉ cho phép miền ví dụ.
4. Đường dẫn tuyệt đối máy cá nhân (`/Users/`, `/home/`, `C:\`).
5. Số điện thoại (mẫu VN, JP, US), địa chỉ (đường/phố/street/〒), `mailto:`/`tel:`.
6. Tài nguyên ngoài (`src/href` http, Google Fonts, CDN): không có.
7. Tên người trong dữ liệu mẫu (`assets/js/data.js` và màn hình).

## Kết quả
| Hạng mục | Kết quả |
|---|---|
| Secret/khóa API/token/khóa riêng | Không có. Các dòng khớp "token/password" là mã giao diện (token hóa văn bản, `EC.addedTokens`), văn bản giải thích quyền riêng tư, và chuỗi minh họa cắt cụt `auth.token = "eyJhbGciOiJSUzI1NiIsImtp…"` trong `priv-crash.html` (ví dụ dữ liệu không được gửi, không phải JWT thật). |
| URL thật | Không còn. Còn lại: `http://localhost:8765/` (README, lệnh chạy), `https://teamnotes.example/…` (liên kết mời mẫu, trang chia sẻ), `https://meet.example.com/…` (liên kết họp mẫu), `https://` (tiền tố hiển thị ở ws-invite). Tất cả nằm trong miền dành riêng/cục bộ. |
| Email thật | Không có. Mọi email mẫu ở `@example.com`; hỗ trợ `support@teamnotes.example` (chỗ giữ chỗ O-04). |
| Đường dẫn tuyệt đối máy cá nhân | Không có. |
| Số điện thoại, địa chỉ thật | Không có (các khớp mẫu số là hằng số thuật toán như 1440 phút, 0123456789). |
| `mailto:`/`tel:`/tài nguyên ngoài | Không có. |
| Tên người | Dữ liệu mẫu: Quân Phạm, Linh Trần, 田中 優子, Minh Nguyễn, 佐藤 健, Hà Lê (họ tên hư cấu theo mẫu). **Lưu ý:** "Quân Phạm" trùng tên Chủ sản phẩm (Quan) ở 17 tệp; email đi kèm là `quan@example.com`. Chưa đổi vì là nhân vật chủ không gian của toàn bộ prototype; đề nghị team lead/Quan quyết định có đổi sang tên hư cấu trước khi công khai repo. |

## Việc đã xử lý trong lượt quét
- `tanaka@example.jp`, `sato@example.jp` (miền `example.jp` không thuộc miền dành riêng IANA) → `@example.com` ở 16 tệp (`assets/js/data.js` và các màn khu 02, 01, 09).
- `tcnotes.app`, `teamnotes.app` (có thể là tên miền đăng ký thật) → `teamnotes.example` (ws-invite, ws-switcher, link-preview, UX-FINDINGS…).
- `tin-tuc.example.vn` → `tin-tuc.example` (note-share-in).

## Chưa chắc / việc tiếp
- Quét thủ công bằng grep, có thể sót chuỗi mã hóa/bất thường; nên chạy gitleaks hoặc trufflehog ở bước PR.
- Quyết định tên "Quân Phạm" (xem trên).
- Màu `#…`, tên "Studio Hoa Mai", "Kuma 開発チーム" là dữ liệu hư cấu; không xác minh trùng tên doanh nghiệp thật.

# Giảm ngoại lệ màu hardcode ở prototype (components.css)

> Nhánh: `chore/prototype-token-burndown` · Ngày: 2026-12-12 · PR: Q104 · Gói: WP-19 · Không đụng `app/`; không đổi giao diện prototype hay app.

## Mục tiêu
Test Q101 (`tool/tests/prototype_token_test.py`) ghi 54 chỗ ngoại lệ màu. CLAUDE.md yêu cầu thêm token thay vì giữ hằng cục bộ, nên đưa `assets/css/components.css` từ 20 ngoại lệ về 0.

## Thay đổi
- Ngoại lệ **54 → 34** (components.css 20 → 0; còn base.css 12 là công cụ audit và set-personalize.html 22 là bảng màu mẫu, giữ vì cố ý, lý do ghi trong test).
- Dùng lại token có sẵn: `#fff` → `var(--white)`, `#111` → `--brand-ios-ink`, `#f2f2f2` → `--brand-ios-ink-on-dark`, `4px` viền → `--d4`.
- Thêm token ở `tokens.css`: `--on-accent` (chữ tối trên nền hổ phách), `--ev-edge`, `--os-card-bg` (có bản sáng và bản tối), `--os-card-shadow`, `--lock-1/2/3` (màn khóa giả lập). Giá trị y hệt mã cũ nên giao diện không đổi.
- Chưa thêm vào `tokens.dart`: các token này chỉ phục vụ prototype (thẻ thông báo hệ điều hành và màn khóa giả lập), app không dùng.
- Test: thêm trần `MAX_EXCEPTION_HITS = 34` (chỉ được giảm, báo nếu đếm ít hơn để hạ tiếp) và kiểm `components.css` không còn trong danh sách ngoại lệ. Commit `test:` đi trước (đỏ), `chore:` làm xanh.

## Ảnh chụp
Màn khóa `SCR-NOTIF-PUSH` (dùng `os-card`, `lock-bg`, `.btn`) trước và sau, sáng và tối:

![Trước (sáng)](screenshots/man-khoa-truoc-light.jpg) ![Sau (sáng)](screenshots/man-khoa-sau-light.jpg)
![Trước (tối)](screenshots/man-khoa-truoc-dark.jpg) ![Sau (tối)](screenshots/man-khoa-sau-dark.jpg)

Ngoài ảnh, đã so màu tính toán (color, background, boxShadow, viền trái) của mọi phần tử trên 8 màn dùng các lớp bị đổi (notif-push, set-applock, cal-widget, cal-month, cal-day, ws-switcher, cmt-mention, notif-primer) ở cả sáng và tối: băm trước và sau trùng nhau.

## Kiểm thử
- `python3 tool/tests/prototype_token_test.py` (xanh); `bash tool/tests/run_all.sh`.

## Ghi chú / việc còn lại
Có thể tiếp tục đưa base.css (màu công cụ audit) về token nếu muốn; hiện giữ vì không phải giao diện app.

# Q101: test cấm hardcode màu trong prototype

> Nhánh: `test/prototype-token-guard` · Ngày: 2026-12-12 · Gói: WP-19 (nối `prototype_radius_test.sh`) · Không đụng `app/`, không đổi giao diện nhìn thấy.

## Thay đổi
Thêm `tool/tests/prototype_token_test.py` (8 test, nối vào `run_all.sh`). Quét `design/prototype/screens/**/*.html` (khối `<style>`, thuộc tính `style="…"`, khối `<script>` nội tuyến) và `design/prototype/assets/css/*.css` (trừ `tokens.css`; bỏ dòng có biến `--brand-*`) tìm `#hex`, `rgb(`, `rgba(`, `hsl(`, `hsla(` ngoài token. Bộ dò bỏ qua id/bộ chọn trùng dạng hex (`#fab.fab{…}`, `$('#fab')`, `querySelector('#add')`, `getElementById`) và chữ thường như "#123".

## Vi phạm có sẵn (54 chỗ ở 3 tệp) và cách xử lý
Không sửa sang `var(--…)` vì đổi giá trị sẽ đổi giao diện nhìn thấy (ví dụ `#fff` chữ trên nền màu, còn `--on-color` đảo sang mực tối ở chế độ tối). Ghi vào danh sách ngoại lệ theo tệp và giá trị, kèm lý do:
| Tệp | Số chỗ | Lý do |
|---|---|---|
| `assets/css/components.css` | 20 | `#fff` (10), `rgba(` (4) và một số màu lẻ: chữ trắng cố định trên nền màu của dữ liệu (huy hiệu, avatar, công tắc, ô chọn, sự kiện), lớp phủ kính, khung giả lập hệ điều hành (`os-card`) và màn khóa (`lock-bg`) |
| `assets/css/base.css` | 12 | lớp công cụ kiểm thử của prototype (`data-audit`, `data-reach`, chấm chạm), chỉ hiện khi bật công cụ |
| `screens/12-settings-more/set-personalize.html` | 22 | dữ liệu của bộ chọn màu (bảng màu mẫu Mực & giấy, Hoàng hôn, Rừng, Đêm Tokyo; màu cảnh báo; `rgb()` tính động) |

Test chống ngoại lệ thừa: mỗi giá trị miễn phải còn xuất hiện trong tệp tương ứng, mỗi mục kèm lý do ≥ 40 ký tự. Nếu sau này đổi sang token thì xóa giá trị khỏi danh sách (test sẽ nhắc).

## Thử cố ý
Chèn `.probe{color:#fff}` vào `<style>` của `screens/03-notes/note-style.html`: test đỏ (`screens/03-notes/note-style.html:17: #fff`); đã hoàn tác, không commit. Test bộ dò cũng kiểm đúng ca bắt và ca bỏ qua trên mã mẫu.

## Giới hạn
Chỉ quét màu viết trực tiếp; không bắt màu tạo bằng chuỗi nối trong JS (ví dụ `'rgb('+r+…`, chỉ bắt được phần `rgb(`) và không quét thuộc tính SVG như `fill="#…"`.

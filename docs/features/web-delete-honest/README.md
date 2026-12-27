# Trang xóa tài khoản trên web nói đúng (Q366)

> Nhánh: `fix/web-delete-honest` · Ngày: 2026-12-28 · **Chữ mới (vi/en/ja) chờ chủ dự án duyệt.**

## Vấn đề
`web/public/delete-account.html` là bản mô phỏng: không xác minh, không gửi gì, nhưng báo "Đã nhận yêu cầu" kèm mã giả `DEL-…` và hứa xóa trong 30 ngày (số chưa chốt), còn ghi "giả định" và email mẫu có tên người. `firebase deploy` không kèm `--only` sẽ đưa trang này lên mạng.

## Việc đã làm
- Bỏ mọi bước giả (nhập email, "xác minh" Google/Apple, hộp thoại gửi, mã yêu cầu, thanh 30 ngày).
- Trang chỉ thông tin, đủ vi/en/ja: **cách xóa trong app** (Cài đặt › Xóa tài khoản, xuất dữ liệu, xử lý không gian đang làm chủ, xác minh, giữ nút hoặc gõ "XÓA"), **dữ liệu bị xóa**, **dữ liệu ở lại**, và nói rõ **gửi yêu cầu qua web chưa mở**. Các bước và chữ lấy theo màn thật của app (`authDelInfo*`, `authDelConfirm*`).
- Không còn số ngày, câu "giả định", email mẫu hay mã nội bộ. Màu theo `tokens.css` (sáng/tối), có `lang`, `<main>`, tiêu đề h1/h2, danh sách có số cho các bước, nút đổi ngôn ngữ có `aria-pressed`.
- `docs/WEB-DELETE-DESIGN.md`: thiết kế ngắn cho bản gửi yêu cầu thật (đăng nhập web, hàm phía máy chủ, việc chủ dự án phải bật, yêu cầu Google Play). Chưa viết mã.

## Kiểm thử
`tool/tests/web_delete_honest_test.py` (trong `run_all.sh`, đỏ trước): chặn "đã nhận"/mã yêu cầu khi không có lời gọi máy chủ, chặn số ngày, "giả định", email mẫu, biểu mẫu và ô nhập; đòi đủ vi/en/ja, `<main>`, đúng 3 h1 và không hardcode màu.

## Ảnh chụp
`screenshots/web-{vi,en,ja}-{light,dark}.png` (Chrome, rộng 500 px). Mở trang với `?lang=en&theme=dark` để xem.

## Lưu ý
Trang này có thể chưa đủ cho yêu cầu Google Play về đường dẫn xóa tài khoản vì chưa cho gửi yêu cầu; xem `docs/WEB-DELETE-DESIGN.md`.

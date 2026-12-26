# Logo chữ "Best Note"

> Đã chốt (Quan): tên hiển thị "Best Note", phương án 2 — chữ "o" của "Note" là vòng hổ phách giống vòng "hôm nay" trên icon.

| File | Dùng cho |
|---|---|
| `svg/wordmark.svg` | nền sáng (chữ mực `#1F2A37`, vòng hổ phách `#E0A33A`) |
| `svg/wordmark-dark.svg` | nền tối (chữ giấy `#F6F1E7`, vòng hổ phách) |
| `png/wordmark-1200.png`, `png/wordmark-dark-1200.png` | bản PNG trong suốt, rộng 1200 px |

- "Best" nét thường (Nunito 400), "Note" nét đậm (Nunito 800). Chữ đã chuyển thành đường nét (`path`), không cần cài font; Nunito theo giấy phép SIL OFL 1.1.
- Màu trùng bảng màu icon (`assets/icon/README.md`); logo là tài sản thương hiệu nên dùng mã màu trực tiếp trong SVG như bộ icon, không dùng token giao diện.
- Không sửa tay SVG; muốn đổi thì vẽ lại và ghi lại ở đây.
- Chưa đưa vào app (chưa khai báo trong `pubspec.yaml`); khi dùng ở màn hình đăng nhập hay splash thì làm trong task riêng.

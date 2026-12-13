# Lịch tháng: mũi tên đổi tháng nhỏ ở dòng gợi ý

> Nhánh: `feat/month-hint-arrows` · Ngày: 2026-12-13 · PR: Q131 · Gói: WP-19 · Màn: `SCR-CAL-MONTH` (prototype `screens/05-calendar/cal-month.html`), mục #13 của `docs/features/parity-audit-1/README.md`

## Mục tiêu
Prototype đặt hai mũi tên nhỏ ngay đầu dòng gợi ý "Vuốt ngang để đổi tháng · chạm ngày để xem trước" (ngoài cặp mũi tên lớn cạnh "Hôm nay"). App chỉ có cặp lớn.

## Thay đổi
- Thêm cặp mũi tên nhỏ trước chữ gợi ý (khóa `hint-prev`, `hint-next`), cùng hành vi cặp lớn: đổi sang tháng trước/sau bằng chính hàm chuyển trang của lưới.
- Vùng chạm 44×44 (`AppTokens.touch`), icon nhỏ màu `ink3`; Semantics là nút với nhãn có sẵn `calPrevMonth`/`calNextMonth` (vi/en/ja). Không thêm chuỗi hay token.
- Prototype dùng hai mũi tên làm hoạt ảnh gợi ý (không bấm được); theo BACKLOG, app làm chúng bấm được. Vì vùng chạm 44dp nên hai mũi tên cách nhau rộng hơn prototype và dòng gợi ý cao hơn khoảng 30dp.
- Hai nút cùng nhãn với cặp lớn nên `find.bySemanticsLabel('Tháng sau')` trả về hai nút; `calendar_page_test.dart` chọn nút đầu (cặp lớn), commit `test(fix)` riêng.

## Ảnh chụp
Dựng bằng widget test ở 402×874 (chưa dùng simulator iPhone 17 Pro).

| Ảnh | Sáng | Tối | Sáng, chữ 200% |
|---|---|---|---|
| Lịch tháng | ![](screenshots/month-hint-light.png) | ![](screenshots/month-hint-dark.png) | ![](screenshots/month-hint-light-x2.png) |

## Kiểm thử
`app/test/calendar/month_hint_arrows_test.dart` (4 ca): "sau" sang tháng 11 và "trước" quay lại; hai lần "sau" sang tháng 12; nhãn Semantics vi/en/ja; vùng chạm ≥ 44, tối và chữ 200% không tràn. Các test lịch hiện có xanh.

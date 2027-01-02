# Lịch tháng: dòng ngày ở bảng dưới có khoảng thở giữa "Mở ngày" và "+ Thêm"

> Nhánh: `fix/month-day-row-spacing` · Ngày: 2026-12-13 · PR: Q126 · Gói: WP-19 · Màn: `SCR-CAL-MONTH`, mục Should #12 của `docs/features/parity-audit-1/README.md`

## Vấn đề
Ở bảng ngày phía dưới lịch tháng (khung 402), chữ "Mở ngày" nằm sát nút "+ Thêm" và tiêu đề nằm sát "Mở ngày", nhìn như một cụm dính liền.

## Thay đổi
- Thêm khoảng `AppTokens.s2` giữa "Mở ngày" và "+ Thêm" và giữa tiêu đề và "Mở ngày". Không đổi hành vi, không token mới.
- Tiêu đề vẫn tối đa 2 dòng rồi cắt bằng "…", nên ở chữ 200% tiêu đề co lại trước, hai nút giữ nguyên kích thước (vùng chạm ≥ 44dp).
- Khóa kiểm thử mới: `drawer-title`, `drawer-open-day`, `drawer-add`.

## Ảnh chụp
Dựng bằng widget test ở 402×874 (chưa dùng simulator iPhone 17 Pro); trước = `origin/staging`.

| Ảnh | Trước | Sau |
|---|---|---|
| Sáng | ![](screenshots/truoc-light.png) | ![](screenshots/sau-light.png) |
| Tối | ![](screenshots/truoc-dark.png) | ![](screenshots/sau-dark.png) |
| Sáng, chữ 200% | ![](screenshots/truoc-light-x2.png) | ![](screenshots/sau-light-x2.png) |

Chênh lệch ở khung 402 chỉ vài pixel nên ảnh trước/sau gần như giống nhau ở chữ 100%; khoảng cách được test đo bằng số. Không golden nào đổi.

## Kiểm thử
`app/test/calendar/month_day_row_spacing_test.dart` (7 ca): vi/en/ja, sáng/tối, chữ 100% và 200%: khoảng giữa hai nút ≥ `s2`, tiêu đề cách nút ≥ `s2`, vùng chạm hai nút ≥ 44dp, không tràn.

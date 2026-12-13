# Ô ngày lịch tháng: nền theo số sự kiện, dấu cả ngày, nhãn đọc được

> Nhánh: `feat/month-cell-more-allday` · Ngày: 2026-12-13 · PR: Q120 · Gói: WP-19 · Màn: `SCR-CAL-MONTH` (prototype `screens/05-calendar/cal-month.html` và `_cal.css`), mục Should #11 của `docs/features/parity-audit-1/README.md`

## Mục tiêu
Ô ngày ở lịch tháng theo đúng quy tắc của prototype. Đọc `cal-month.html`: tối đa **3 chấm** kèm "+N" (N = số sự kiện − 3), **nền** màu chính đậm thêm **4% mỗi sự kiện, tối đa 16%** (`--heat`), và một **dấu vuông 7×7 ở góc trên bên phải** cho sự kiện cả ngày, màu của sự kiện cả ngày đầu tiên (`.ad-dot`).

## Cách hoạt động
- **Đã có từ trước** (đối chiếu lại, không đổi): tối đa 3 chấm và nhãn "+N"; bản audit Q115 ghi thiếu "+N" là do ảnh dùng dữ liệu giả có tối đa 3 sự kiện mỗi ngày. Nay có test với 6 sự kiện.
- **Mới**:
  - Nền ô theo `AppTokens.monthHeatStep` (4%) và `monthHeatMax` (16%) nhân màu chính (`t.primary`); ô không có sự kiện trong suốt, ô đang chọn vẫn dùng `primarySoft`. Thay nền trắng đặc cũ.
  - Dấu cả ngày: ô vuông `d7` bo `rGrab` ở `Positioned(top: d5, right: d6)`, màu `eventColors` của sự kiện cả ngày đầu tiên của ngày đó.
  - Nhãn Semantics: "…, 3 sự kiện, 1 cả ngày" (chuỗi ARB mới `calEventsAllDayCount` ở vi/en/ja: "{n} cả ngày", "{n} all-day", "うち終日{n}件").
  - Khóa kiểm thử: `month-day-<ngày>`, `month-tile-<ngày>`, `month-dot-<i>`, `month-allday-mark`.
- Không đổi dữ liệu. Token mới ở `tokens.dart` (`monthHeatStep`, `monthHeatMax`) và `tokens.css` (`--month-heat-step`, `--month-heat-max`, theo phần trăm; prototype hiện viết thẳng 4 và 16 trong `cal-month.html`).
- Hai kích thước cứng của chấm (6, 6) trong ô đổi sang `AppTokens.d6`, nên trần `calendar_page.dart` ở bộ dò `Container(width/height)` hạ 8 → 6.

## Ảnh chụp
Dựng bằng widget test ở 402×874 (chưa dùng simulator iPhone 17 Pro).

| Ảnh | Sáng | Tối |
|---|---|---|
| Dữ liệu giả mặc định: trước (nền trắng đặc, không dấu cả ngày) | ![](screenshots/truoc-light.png) | ![](screenshots/truoc-dark.png) |
| Dữ liệu giả mặc định: sau (nền nhạt, dấu vuông ở 28, 31, 1/11) | ![](screenshots/sau-light.png) | ![](screenshots/sau-dark.png) |
| Dữ liệu của test: 1, 3, 6 sự kiện (+3), cả ngày | ![](screenshots/du-lieu-mau-light.png) | ![](screenshots/du-lieu-mau-dark.png) |

Golden được cập nhật (commit `test(fix)`) chỉ vì phần ô ngày đổi: `calendar_default`, `calendar_offline`, `calendar_viewer` (sáng và tối); các golden lịch khác không đổi.

## Kiểm thử
- `app/test/calendar/month_cell_marks_test.dart` (9 ca): 0, 1, 3, 6 sự kiện cho đúng số chấm và "+3"; dấu cả ngày chỉ ở ô có sự kiện cả ngày và đúng màu; nền 0 / 4% / 12% / 16% (trần); nhãn Semantics đúng; chuỗi en/ja; sáng/tối và chữ 200% không tràn.
- `container_size_ratchet_test.dart` (trần `calendar_page.dart` 6) và các test lịch hiện có xanh.

## Ghi chú / việc còn lại
Prototype còn hàng "minis" (tiêu đề rút gọn trong ô, `.cal-mini`) ở khung rộng; app chưa có và task này không yêu cầu.

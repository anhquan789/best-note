# Q59: cỡ chữ cứng trong `ts(màu, cỡ)` thành token (WP-19 lát 7)

> Nhánh: `chore/font-size-ts-helper` · Ngày: 2026-12-11 · PR: xem PR của nhánh này

Nối #211 (chỉ dọn tham số `fontSize:`). Lát này dọn nốt cỡ chữ cứng truyền cho hàm `ts` (`core/widgets/app_widgets.dart`).

## Thay đổi
- 581 chỗ gọi `ts(màu, <số>)` ở `lib/features/**`, `lib/core/widgets/**` (66 tệp, nhiều nhất `tags_page`, `folders_page`, `calendar_event_edit_page`, `calendar_date_page`, `templates_page`, `calendar_event_page`, `intro_page`, `workspace/create_page`) đổi sang `AppTokens.t*`; số đứng riêng trong biểu thức cũng đổi (`ts(c, big ? 28 : 14)` thành token).
- Giá trị không đổi: 14→`tSm`, 12→`tXs`, 16→`tBody`, 22→`tTitle`, 17→`tH`, 20→`tXl`, 18→`tLg`, 28→`tDisplay`, 11→`tMicro`.
- Tám giá trị chưa có token nên thêm ở **cả CSS và Flutter** (`design/prototype/assets/css/tokens.css` ↔ `app/lib/core/theme/tokens.dart`), giữ nguyên số: `tFine` 10 (số tuần và "+N" của ô lịch tháng), `tCaption` 13, `tLead` 15, `tSubhead` 21, `tHeading` 24, `tHeadline` 26, `tAvatarLg` 34, `tStat` 40. Test đồng bộ CSS ↔ Dart (`tokens_css_sync_test.dart`) vẫn xanh.
- Không đổi hành vi hay bố cục.

## Kiểm thử
`test/core/features_no_magic_font_size_test.dart`:
- bộ dò mới `magicTsSizes`: lấy tham số thứ hai của `ts(` (tính cả ngoặc lồng, chuỗi, màu là lời gọi hàm), bắt số cứng kể cả trong biểu thức; có test **dương** (4 mẫu sai) và **âm** (token, hệ số nhân, biến, tham số có tên, hàm khác tên `tsx`);
- quét mọi tệp ở `features/**` và `core/widgets/**` (405 bài). Commit `test:` đi trước và đỏ 63 tệp trên mã cũ.
- Toàn bộ test cũ, kể cả golden, xanh không sửa.

## Chứng minh bố cục không lệch
Dựng ứng dụng bằng mã **cũ** và mã **mới**, chụp cùng 4 màn trên iPhone 17 Pro (sáng): Thẻ, Thư mục, Sửa sự kiện, Giới thiệu. Cắt bỏ thanh trạng thái (giờ đổi) rồi so mã băm ảnh: **cả 4 màn giống hệt từng điểm ảnh**. Ảnh sáng/tối bản mới dưới đây (tối được đảm bảo bởi golden và bởi cùng token).
![Thẻ (sáng)](screenshots/tags-light.png)
![Thẻ (tối)](screenshots/tags-dark.png)
![Thư mục (sáng)](screenshots/folders-light.png)
![Thư mục (tối)](screenshots/folders-dark.png)
![Sửa sự kiện (sáng)](screenshots/evedit-light.png)
![Sửa sự kiện (tối)](screenshots/evedit-dark.png)
![Giới thiệu (sáng)](screenshots/intro-light.png)
![Giới thiệu (tối)](screenshots/intro-dark.png)

# Màn tìm kiếm khi chưa gõ: Gần đây, Thử ngay, quyền riêng tư

> Nhánh: `feat/search-empty-state` · Ngày: 2026-12-13 · PR: Q119 · Gói: WP-19 · Màn: `SCR-SRCH-HOME` (prototype `screens/03-notes/srch-home.html`), mục Should #23 của `docs/features/parity-audit-1/README.md`

## Mục tiêu
Khi chưa gõ, màn tìm kiếm hiện đúng bố cục prototype thay vì danh sách "Tất cả ghi chú" dài.

## Cách hoạt động
- **Gần đây**: lịch sử câu tìm, mới nhất đứng đầu, **tối đa 10**, mỗi dòng có nút "x" xóa riêng và nút "Xóa" xóa hết; bấm một dòng điền vào ô tìm. Lưu cục bộ bằng `shared_preferences` (khóa `pref.recentSearches`), **không gửi đi đâu**, và bị xóa (cả bản đã lưu) khi đăng xuất. Câu được lưu khi người dùng gửi tìm (Enter).
- **Chỉ nhớ câu an toàn** (`isSafeRecentQuery`): 2 đến 60 ký tự, không có `@`, không có `://`, không có dãy từ 6 chữ số liền nhau (mã, số điện thoại, thẻ). Câu hỏng hoặc không an toàn trong dữ liệu đã lưu bị bỏ khi đọc.
- **Thử ngay**: bốn thẻ cú pháp mẫu (`hop nhom`, `họp nhóm`, `議事録`, `ke hoach 15/12`) kèm mô tả; bấm một thẻ điền câu mẫu vào ô tìm.
- **Dòng quyền riêng tư**: "Chỉ tìm trong ghi chú bạn có quyền xem ở {tên không gian}." (tên lấy từ không gian đang chọn).
- **Danh sách tất cả ghi chú** chỉ hiện khi đã gõ hoặc đã chọn bộ lọc thư mục/thẻ (chọn bộ lọc khi chưa gõ vẫn hiện danh sách đã lọc); xóa hết chữ thì về khối gợi ý.
- Chuỗi ARB mới (vi/en/ja): `searchTryNow`, `searchTry0..3Query/Hint`, `searchPrivacyScope`, `searchRecentRemove`.
- **Chưa nối** "cài đặt quyền riêng tư tắt lịch sử tìm" vì hiện không có cài đặt đó trong app (BACKLOG ghi "nếu có"); khi có, chỉ cần `add` bỏ qua theo cờ.

## Ảnh chụp (golden `search_default`, chưa gõ, có 3 mục gần đây giả)
| | Sáng | Tối |
|---|---|---|
| Trước | ![](screenshots/truoc-light.png) | ![](screenshots/truoc-dark.png) |
| Sau | ![](screenshots/sau-light.png) | ![](screenshots/sau-dark.png) |

Ảnh dựng bằng widget test (chữ Nhật hiện ô vuông vì phông thử nghiệm chỉ có Roboto, không phải lỗi app). Chỉ golden `search_default_*` được cập nhật (commit `test(fix)`); các golden khác của màn tìm kiếm không đổi.

## Kiểm thử
- `app/test/search/recent_searches_test.dart` (9 ca): câu an toàn/không an toàn, tối đa 10, dedupe và đưa lên đầu, xóa từng mục/xóa hết, lưu và đọc lại, bỏ dữ liệu hỏng, xóa khi đăng xuất, không có kho thì chỉ giữ trong bộ nhớ.
- `app/test/search/search_empty_state_test.dart` (13 ca): từng khối (có/không lịch sử, xóa từng mục, thẻ mẫu điền ô, ẩn danh sách khi chưa gõ), Enter lưu câu và bỏ câu không an toàn, bộ lọc thẻ, en/ja, sáng/tối, chữ 200% không tràn.

## Ghi chú / việc còn lại
Chưa lưu câu khi bấm một kết quả (chỉ khi gửi tìm); chưa có tùy chọn tắt lịch sử tìm trong Cài đặt.

# Lịch sử phiên bản: so sánh, đặt tên, dòng thời gian (lát 2)

> Nhánh: `feat/note-versions-more` · Ngày: 2026-12-05 · Gói: WP-06 (lát 2) · Màn: SCR-VER-COMPARE, SCR-VER-NAME, SCR-VER-SCRUB

## Mục tiêu
Từ danh sách phiên bản (lát 1) xem được sự khác nhau giữa hai bản bất kỳ, đặt tên cho bản quan trọng ("Bản gửi khách") và kéo thanh dòng thời gian để thấy ghi chú ở từng thời điểm.

## Cách hoạt động
- **SCR-VER-COMPARE** (`/notes/edit/:id/versions/compare?a=&b=`, nút "So sánh" ở danh sách): chọn "Từ (cũ)" và "Đến (mới)" (mặc định hai bản mới nhất; chọn ngược vẫn luôn tính từ cũ tới mới); tóm tắt `+thêm · −xóa · ~sửa` (khối và tiêu đề); hai chế độ **Hợp nhất theo dòng** và **Hai cột Trước | Sau** (chữ thêm xanh gạch chân, chữ xóa đỏ gạch ngang, tiếng Nhật và tiếng Việt có dấu theo từ). Chọn hai bản giống nhau → "Không có khác biệt". Mọi vai trò so sánh được.
- **SCR-VER-NAME** (nút "Đặt tên/Sửa tên" ở màn xem một phiên bản): sheet có ô tên tối đa 40 ký tự (bộ đếm, không cắt đôi ký tự), 5 gợi ý, Lưu/Xóa tên. Tên hiện ở danh sách, màn xem, chọn phiên bản, dòng thời gian. **Đặt tên không đổi nội dung, số bản, thời gian, tác giả và không tạo phiên bản mới**; bản khôi phục không thừa hưởng tên. Chỉ người chỉnh sửa trở lên đặt được (người xem/bình luận chỉ xem tên, sheet chỉ đọc kèm giải thích); cần mạng (như khôi phục) nên ngoại tuyến báo rõ; release chưa có bản thật báo lỗi chung, không sập.
- **SCR-VER-SCRUB** (`/notes/edit/:id/versions/scrub?v=`, nút "Dòng thời gian"): thanh trượt theo các phiên bản tăng dần, cột cao = thay đổi nhiều khối, mốc đầu ngày theo múi giờ người xem, hiện nội dung đúng bản + người sửa + tên; "Xem chi tiết bản này" mở màn xem/khôi phục. Chỉ một phiên bản → không có thanh trượt, báo rõ. Mọi vai trò dùng được.
- Logic thuần ở `data/versions/version_history.dart` (`normalizeVersionName`, `renameVersion`, `scrubPoints`) và `VersionsRepository.rename` (bản giả trong bộ nhớ; bản thật nối máy chủ ở lát sau, quyền do Security Rules thực thi).

## Quyết định
- Chưa có khái niệm "bản chưa tải về máy" (prototype có trạng thái cần mạng khi so sánh/kéo qua bản chưa tải): lịch sử tải cả danh sách một lần, lỗi tải đã có trạng thái riêng. Làm khi có bộ nhớ đệm từng phiên bản.
- Không có nút phát lại tự động ở dòng thời gian (prototype có) — để lát sau.

## Ảnh chụp
![Danh sách (sáng)](screenshots/list-light.png) ![Danh sách (tối)](screenshots/list-dark.png)
![So sánh hợp nhất (sáng)](screenshots/compare-light.png) ![So sánh hợp nhất (tối)](screenshots/compare-dark.png)
![So sánh hai cột (sáng)](screenshots/compare-columns-light.png) ![So sánh hai cột (tối)](screenshots/compare-columns-dark.png)
![Đặt tên (sáng)](screenshots/name-light.png) ![Đặt tên (tối)](screenshots/name-dark.png)
![Bản đã đặt tên (sáng)](screenshots/named-light.png) ![Bản đã đặt tên (tối)](screenshots/named-dark.png)
![Dòng thời gian (sáng)](screenshots/scrub-light.png) ![Dòng thời gian (tối)](screenshots/scrub-dark.png)

## Kiểm thử
- `test/versions/version_naming_test.dart` (đỏ trước): chuẩn hóa tên (rỗng, khoảng trắng, 40 ký tự gồm tiếng Nhật và emoji), đặt tên không đổi nội dung/số bản/tham chiếu tài liệu, bản khôi phục không thừa hưởng tên, so sánh tiếng Nhật bất kể thứ tự đối số, thang thời gian (thứ tự, độ lớn thay đổi, mốc ngày theo múi giờ).
- `test/versions/version_rename_provider_test.dart`: người xem/bình luận bị chặn, editor trở lên đặt được, ngoại tuyến cần mạng, release chưa khả dụng, lịch sử làm mới có tên và không thêm bản.
- `test/versions/note_versions_more_pages_test.dart`: đặt/sửa/xóa tên, gợi ý, bộ đếm, người xem chỉ đọc, ngoại tuyến; so sánh (mặc định, chọn lại, cùng bản, tiếng Nhật, một bản, hai chế độ); dòng thời gian (kéo thanh đổi nội dung, tên, một bản, người xem); lối vào từ danh sách.

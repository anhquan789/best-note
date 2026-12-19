# Lịch sử phiên bản dạng dòng thời gian

> Nhánh: `feat/versions-timeline` · Ngày: 2026-12-15 · PR: Q140 · Gói: WP-19 · Màn: `SCR-VER-LIST` (prototype `screens/04-editor-collab/ver-list.html`), mục 4 và 5 của `docs/features/parity-audit-3/README.md`

## Mục tiêu
Lịch sử phiên bản của app là một thẻ liệt kê phẳng. Prototype nhóm theo ngày, đặt mỗi bản là một thẻ trên trục có chấm, kèm avatar, bộ đếm thêm/xóa, sao cho bản đặt tên, nút "⋮", ghi chú giải thích và chip lọc.

## Thay đổi
- **Nhóm theo ngày** của người xem (`groupVersionsByDay`, hàm thuần trong `data/versions/version_history.dart`): tiêu đề ngày (`ver-day-<yyyy-mm-dd>`, đầu mục Semantics), ngày mới trước, trong ngày bản mới trước; trong nhóm chỉ hiện giờ.
- **Trục và thẻ**: mỗi bản có chấm trên trục (`ver-dot-<id>`, bản hiện tại tô đặc), thẻ có avatar người sửa (`ver-avatar-<id>`), giờ, nhãn "Bản hiện tại" (chỉ bản mới nhất), sao + tên với bản đặt tên, tên người sửa, "Khôi phục từ …" và tóm tắt thay đổi như trước.
- **Bộ đếm thêm/xóa** (`ver-delta-<id>`, `versionDeltas`): số khối thêm (+N, xanh) và xóa (−N, đỏ) so với bản liền trước theo thời gian; bản đầu: số khối là phần thêm; bản chỉ sửa chữ không có bộ đếm (prototype hiện "±0"; app bỏ vì đã có dòng tóm tắt).
- **Ghi chú giải thích** (`ver-info`) và **chip lọc** "Tất cả / Bản đặt tên" (`ver-filter-all`, `ver-filter-named`, `namedOnly`); lọc ra rỗng thì báo "Chưa có bản nào được đặt tên…" (`ver-named-empty`).
- **Nút "⋮"** mỗi thẻ (`ver-more-<id>`, 44dp, nhãn "Tùy chọn phiên bản") mở bảng: Xem phiên bản này, So sánh với bản hiện tại (khóa ở bản hiện tại), Đặt/Sửa tên và Khôi phục (chỉ vai trò sửa được; Khôi phục khóa ở bản hiện tại), dùng lại màn và bảng đặt tên có sẵn. Chạm thân thẻ vẫn mở màn xem như cũ; hai nút So sánh / Dòng thời gian giữ nguyên.
- Không đổi lưu trữ. Khác prototype: một bản chỉ có một tác giả nên là một avatar (prototype hiện chồng avatar), bộ đếm tính theo khối chứ không theo dòng chữ.
- ARB vi/en/ja: `edVerInfo`, `edVerFilterAll`, `edVerFilterNamed`, `edVerNamedEmpty`, `edVerMenuOptions`, `edVerMenuView`, `edVerMenuCompare`; còn lại dùng chuỗi có sẵn.

## Ảnh chụp
Dựng bằng widget test ở 402×874 (chưa dùng simulator iPhone 17 Pro); prototype chụp bằng Chrome không đầu. Dữ liệu hai bên khác nhau (bản "Bản gửi khách" đặt tên trong ảnh app).

| | Sáng | Tối |
|---|---|---|
| Prototype | ![](screenshots/proto-verlist-light.jpg) | ![](screenshots/proto-verlist-dark.jpg) |
| App | ![](screenshots/app-verlist-light.png) | ![](screenshots/app-verlist-dark.png) |

## Kiểm thử
- `app/test/versions/version_timeline_test.dart` (8 ca, hàm thuần): nhóm theo ngày ở UTC+7 và UTC (ranh giới đổi theo múi giờ), danh sách rỗng và không sửa dữ liệu gốc; bộ đếm của bản đầu, bản thêm/bớt khối, bản chỉ sửa chữ, thứ tự đầu vào đảo; `namedOnly`.
- `app/test/versions/version_timeline_page_test.dart` (12 ca): nhóm ngày đúng thứ tự trên màn hình; chấm, avatar, nhãn "Bản hiện tại" chỉ ở bản mới nhất; bộ đếm +/−; ghi chú và chip lọc; lọc Bản đặt tên (rỗng, rồi chỉ bản đã đặt tên); menu ⋮ của bản cũ, bản hiện tại và người xem; nhãn Semantics; vi/en/ja; tối, chữ 200% không tràn, vùng chạm ≥ 44. Các test phiên bản cũ (`note_versions_pages_test` …) xanh.

# Danh sách bình luận: số đếm, bộ lọc và thẻ luồng đầy đủ hơn

> Nhánh: `feat/comments-filters-counts` · Ngày: 2026-12-15 · PR: Q141 · Gói: WP-19 · Màn: `SCR-CMT-LIST` (prototype `screens/04-editor-collab/cmt-list.html`), mục 1 và 2 của `docs/features/parity-audit-3/README.md`

## Mục tiêu
Danh sách bình luận chỉ có ba chip "Đang mở / Đã xử lý / Tất cả" không số, và thẻ luồng chỉ có tên, nội dung, "N trả lời". Prototype có số đếm, ba bộ lọc phụ và thẻ giàu thông tin hơn.

## Thay đổi
- **Số đếm thật**: chip trạng thái ghi "Đang mở · N" và "Đã xử lý · N" (`countThreads`, tính trên mọi luồng, không đổi theo bộ lọc phụ, bỏ luồng mà mọi bình luận đã xóa). Giữ nguyên khóa `cmt-filter-open/resolved/all`.
- **Ba bộ lọc phụ** (chip bật/tắt, áp cùng trạng thái đang chọn, bấm lại để bỏ; hàm thuần `filterByScope`):
  - "Tôi đã viết" (`cmt-scope-mine`): luồng có bình luận còn lại của mình;
  - "@ Nhắc tôi" (`cmt-scope-mention`): luồng có bình luận của người KHÁC gõ `@` + một từ trong tên mình (bỏ dấu, không phân biệt hoa thường, `@` phải đứng đầu từ; tự nhắc mình không tính; `mentionsMember`). Mô hình bình luận chưa có trường nhắc tên riêng nên nhận diện bằng chữ `@tên` trong nội dung;
  - "Mất neo" (`cmt-scope-orphan`): luồng của đoạn đã xóa.
  Lọc ra rỗng thì báo "Không có luồng nào khớp bộ lọc này." (`cmt-empty-scope`).
- **Thẻ luồng**: chồng avatar người tham gia (tối đa 3, `cmt-avatars-<id>`, `threadParticipants`), dòng "N bình luận · thời gian" (`cmt-meta-<id>`, thay "N trả lời"), nhãn "Mất neo" ở luồng của đoạn đã xóa (`cmt-orphan-badge-<id>`); trích dẫn của luồng mất neo gạch ngang (`cmt-quote-orphan-<id>`). Nhãn Semantics của thẻ nêu thêm "Mất neo".
- Dùng dữ liệu bình luận có sẵn, không đổi lưu trữ. ARB vi/en/ja mới: `commentsFilterMine`, `commentsFilterMentions`, `commentsFilterOrphan`, `commentsCountOpen/Resolved`, `commentsMeta` (en có số nhiều), `commentsEmptyScope`, `commentsOrphanBadge`; bỏ hai khóa `commentsFilterOpen/Resolved` không còn dùng.
- Khác prototype: chưa có nút "⋮" ở thanh tiêu đề, mũi tên mở rộng ở thẻ và dấu cảnh báo ở thẻ mất neo; bộ chuyển Đang mở/Đã xử lý vẫn là hàng chip có thêm "Tất cả" (giữ hành vi cũ).

## Ảnh chụp
Dựng bằng widget test ở 402×874 (chưa dùng simulator iPhone 17 Pro); prototype chụp bằng Chrome không đầu. Dữ liệu hai bên khác nhau (người lạ hiện là "Thành viên cũ").

| | Sáng | Tối |
|---|---|---|
| Prototype | ![](screenshots/proto-cmtlist-light.jpg) | ![](screenshots/proto-cmtlist-dark.jpg) |
| App | ![](screenshots/app-cmtlist-light.png) | ![](screenshots/app-cmtlist-dark.png) |

## Kiểm thử
- `app/test/comments/comments_filters_test.dart` (10 ca, hàm thuần): nhắc tên (bỏ dấu, ranh giới từ, `@` trong email không tính); đếm luồng; từng phạm vi lọc (kể cả bình luận đã xóa và tự nhắc mình); người tham gia và số bình luận.
- `app/test/comments/comments_filters_page_test.dart` (11 ca): số đếm khớp dữ liệu; từng bộ lọc lọc đúng và kết hợp với Đã xử lý; bấm lại bỏ lọc; rỗng riêng của bộ lọc; avatar và dòng meta; nhãn và gạch ngang của luồng mất neo; Semantics có trạng thái chọn; vi/en/ja; tối, chữ 200% không tràn và chip ≥ 44.
- `comments_pages_test.dart`: một khẳng định đổi từ "1 trả lời" sang dòng meta mới (commit `test(fix)`, có lý do).

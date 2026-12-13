# Trình soạn thảo: đoạn có bình luận được tô nhạt, nút bình luận ở tiêu đề

> Nhánh: `feat/editor-comment-underline` · Ngày: 2026-12-13 · PR: Q125 · Gói: WP-19 · Màn: `SCR-NOTE-EDIT` (prototype `screens/03-notes/`), mục Should #8 và #9 của `docs/features/parity-audit-1/README.md`

## Mục tiêu
Bình luận neo theo đoạn nhưng trong trình soạn thảo không thấy đoạn nào đang có bình luận, và lối vào bình luận chỉ nằm trong nhóm nút tắt. Thêm dấu ở đoạn và nút ở thanh tiêu đề.

## Cách hoạt động
- **Đoạn**: nếu có luồng bình luận ĐANG MỞ (chưa xử lý, chưa xóa hết), đoạn được tô nền `accentSoft` (nếu đoạn đã có màu tô riêng thì giữ màu đó) và có dấu bình luận bấm được ở cuối hàng (khóa `block-comments-<id>`, ≥ 44dp, kèm số khi có nhiều hơn một luồng). Bấm: một luồng → mở luồng đó; nhiều luồng → mở danh sách bình luận.
- **Tiêu đề**: nút bình luận (khóa `hdr-comments`, biểu tượng `comment` lấy từ prototype) kèm huy hiệu số luồng chưa xử lý; 0 thì không hiện số. Bấm mở danh sách. Chỉ có với ghi chú đã lưu.
- Người xem/bình luận cũng thấy (chỉ đọc bình luận). Chỉ dùng dữ liệu bình luận đã có (`commentThreadsProvider`); không đổi dữ liệu.
- Semantics: "Đoạn có N bình luận" và "Bình luận, N chưa xử lý" (ARB `edEdBlockComments`, `edEdCommentsUnresolved` ở vi/en/ja, en có số nhiều).
- Chip vai trò ("Chỉ xem") co được và cắt bằng "…" để tiêu đề thêm nút vẫn không tràn ở chữ 200%.
- Không làm cụm người đang xem (hai avatar): cần dữ liệu hiện diện thật, theo đúng phạm vi của BACKLOG.

## Giới hạn
Bình luận neo theo **khối**, không theo khoảng chữ, nên "đoạn có bình luận" là cả khối được tô chứ không phải một cụm chữ. Gạch dưới từng cụm chữ cần mô hình neo theo khoảng; để sau nếu chủ dự án muốn.

## Ảnh chụp
Dựng bằng widget test 402×874 (chưa dùng simulator iPhone 17 Pro). Dữ liệu: 1 luồng ở "Ra bản beta…", 2 luồng ở "Chốt phạm vi", 1 luồng đã xử lý ở "Phân công" (không đánh dấu).

| Ảnh | Sáng | Tối |
|---|---|---|
| Có bình luận | ![](screenshots/editor-comments-light.png) | ![](screenshots/editor-comments-dark.png) |
| Không có bình luận | ![](screenshots/editor-no-comments-light.png) | |

## Kiểm thử
`app/test/editor/editor_comment_underline_test.dart` (9 ca): tô đúng đoạn; luồng đã xử lý/đã xóa không đánh dấu; mở đúng luồng hoặc danh sách; số trên nút khớp dữ liệu, 0 không hiện số; người xem vẫn thấy; Semantics vi/en/ja; vùng chạm ≥ 44; tối và chữ 200% không tràn.

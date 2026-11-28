# UX-FINDINGS — điều rút ra khi dựng prototype (đầu vào cho T201–T207)

> Tóm tắt: các phát hiện, giả định và câu hỏi do 9 người dựng màn hình ghi lại khi thiết kế 131 màn hình. Chưa kiểm thử với người dùng thật; mọi con số (ngân sách chạm, số ngày, giá, giới hạn gói) là minh họa. Ngày: 2026-10-25. Nguồn: báo cáo từng khu; đã gom và bỏ trùng.

## A. Quy tắc thao tác nên chốt (đề xuất cho DESIGN-SYSTEM, T204)
1. **Hành động chính ở nửa dưới, vùng ngón cái**: nút Lưu/Tiếp, "Ghi quyết định/Thêm việc" (chế độ họp), thanh So sánh phiên bản, nút Hôm nay/đổi kỳ của lịch (hiện đang ở đầu trang, xa ngón cái).
2. **Mọi cử chỉ phải có đường thay thế bằng chạm**: vuốt (đã đọc, thu hồi liên kết, ghim/xóa), kéo-thả (sắp xếp thư mục, kéo việc vào khung giờ, kéo tạo sự kiện), giữ (xóa tài khoản, chuyển quyền, nút + giữ để chọn mẫu), trượt-để-tham-gia. Đã làm: nút Lên/Xuống, nút "Đặt giờ", gõ xác nhận XÓA/DELETE/削除, chạm nút tròn.
3. **Hành động phá hủy**: có xác nhận hoặc Hoàn tác; hai hành động nguy hiểm không đặt sát nhau (Đăng xuất/Xóa tài khoản trong Cài đặt); lối thoát mặc định an toàn (xóa thư mục → chuyển ghi chú ra ngoài, không vào thùng rác).
4. **Lưới tháng 7 cột dưới ~340dp không đạt 44px** (Fold gập 280dp): đề xuất dải ngày cuộn ngang dưới 340dp. **Tuần 7 cột ở 280–360dp** gần như không đọc được: mặc định 3 ngày dưới ~400dp hoặc chuyển sang Ngày.
5. **Chạm vào đoạn có bình luận khi đang sửa** không nên mở sheet che bàn phím: chỉ mở khi chạm biểu tượng ở lề; chạm chữ = đặt con trỏ.
6. **Nút cần mạng** không mờ/khóa chạm: cho chạm rồi báo "cần mạng, thao tác chưa được ghi nhận" (US-1103).
7. **Vuốt ngang đổi ngày/tháng xung đột cuộn dọc**: ràng buộc góc vuốt; luôn có nút trước/sau.
8. **Kéo thanh cỡ chữ**: chỉ phóng khung xem trước khi đang kéo, nhả tay mới áp dụng cho cả app (tránh thanh trượt dịch chuyển dưới ngón tay).

## B. Điểm dễ sai nên thử với người thật (T207)
- Chọn múi giờ sai ngày/giờ; sự kiện cả ngày không đổi ngày theo múi giờ (cần ghi chú).
- Sửa chuỗi lặp: ba lựa chọn nên viết thành câu có ngày cụ thể ("từ 2/11 trở đi").
- Sự kiện Google và sự kiện nhóm trùng giờ: chia hai làn, dấu nhận biết ngoài màu (nét đứt + "G" + huy hiệu "Chỉ mình bạn") — giữ cả ở widget.
- "Kết nối lại" Google nên có banner ngay trong Lịch; tách rõ ngoại tuyến với hết hạn.
- Người xin quyền hay đăng nhập nhầm tài khoản: màn không đủ quyền luôn hiện tài khoản đang dùng + "Dùng tài khoản khác".
- Trong trình duyệt của Zalo/LINE nút "Mở bằng app" thường không chạy: cần hướng dẫn "⋯ → Mở bằng trình duyệt"; chưa có deferred deep link.
- Chọn "Bất kỳ ai có liên kết" cạnh mặc định dễ chạm nhầm: có cảnh báo xác nhận trong sheet.
- Người dùng Apple "ẩn email" thấy địa chỉ chuyển tiếp ở Hồ sơ và ở trang xóa tài khoản trên web.
- Bắt xem đủ 5 mục hậu quả ở DELETE-INFO có thể gây bực; nên thử, phương án nhẹ hơn: chỉ giữ tiến độ.
- Gõ tiếng Việt/Nhật: người dùng không biết đang bật bộ gõ nào; cân nhắc nhãn bộ gõ nhỏ cạnh thanh định dạng.
- Việc đến hạn trên dòng thời gian làm trang dài trên điện thoại: cho thu gọn hoặc ghim tóm tắt.
- Người xem chạm vào chữ không có phản hồi: nên có gợi ý "Chỉ xem".

## C. Giả định cần team lead/Quan xác nhận (không có trong story/PERMISSIONS)
1. ~~**Thứ tự mở đầu**: SPLASH → chọn ngôn ngữ → giới thiệu → đăng nhập → chọn tạo/tham gia.~~ **Đã chuyển theo SCREENS.md (2026-10-27)**: WELCOME (có nút đổi ngôn ngữ) → LOGIN → CONSENT → INTRO → CHOOSE; SPLASH là màn khởi động của hệ điều hành.
2. ~~**SCR-WS-OWNERLESS**: không gian không chủ chỉ đọc; Quản trị viên được "Nhận quyền chủ sở hữu" — đề xuất mới, ngoài PM-7 Q1 (PM-2 nói không tồn tại không gian không chủ).~~ **Đã bỏ theo team lead 2026-10-27** (trái GQ-21): màn WS-OWNERLESS đã xóa; trạng thái "không gian không còn chủ sở hữu" là trạng thái lỗi `noowner` trong màn WS-SETTINGS, chỉ hướng dẫn liên hệ hỗ trợ, không có nút tự nhận quyền.
3. **Giờ yên lặng** của thông báo (NOTIF-SETTINGS) không có trong story.
4. **Kéo việc vào khung giờ** (DAY-CANVAS) nằm ở "Để sau 1.0" của E08; hạn của việc trong story là theo ngày, "giờ" chỉ là giờ nhắc thêm để thử.
5. **Người đã xóa tài khoản** hiển thị "Người dùng đã xóa" (chờ PM-7 Q2); hạn xóa hoàn tất "30 ngày" ở WEB-DELETE là giả định chờ pháp lý (NFR-018).
6. **Liên kết công khai** chỉ Chủ sở hữu/Quản trị viên bật; chỉ xem, không bình luận; 1.0 chưa có đăng ký trên web nên "Tạo ghi chú của riêng bạn" dẫn tới trang tải app.
7. **Liên kết chia sẻ không cấp thêm quyền** (US-1605) nên "chọn quyền xem/bình luận/sửa" được làm thành khối xem thử vai trò, không phải bộ chọn quyền thật.
8. **Thùng rác 30 ngày**, tệp đính kèm tối đa 25 MB, thư mục một cấp, chỉ Chủ sở hữu/Quản trị viên xóa vĩnh viễn: số minh họa, chờ T108/T301.
9. **Giá và giới hạn gói** (Free 10 thành viên/1 GB/30 ngày; Team 50/20 GB/1 năm; 99.000₫ / $3,99 / ¥580): hoàn toàn minh họa, nhãn "chờ G1".
10. **Khôi phục phiên bản bị khóa khi ngoại tuyến** (theo D-48) và hai bản cũ nhất coi như chưa tải về.
11. Tên miền `teamnotes.example` (trước đây còn `tcnotes.app`, đã đổi ở T205sf) và email hỗ trợ là chỗ giữ chỗ (O-04).
12. DELETE-INFO rẽ nhánh theo `role=owner` của lab; bản thật phải xét "có sở hữu không gian nào không".

## D. Việc còn lại của prototype
- Chưa có ai bấm thử trên máy thật; hoạt cảnh/cử chỉ mới được kiểm bằng quét tự động (373 trạng thái ở 360×640: không lỗi JS, không cuộn ngang trang) và xem mẫu bằng mắt.
- Chưa phủ US-1502 (quyền đọc/ghi dữ liệu) và US-1503 (sao lưu/khôi phục): hạ tầng, không có giao diện.
- Một số màn hình tự chứa mã sinh/ghi đè nhỏ (`.editor` trùng tên với huy hiệu vai trò đã sửa ở lõi; `.segmented` 44px; sheet rộng đóng đã ẩn). Màn "chỉ là sheet" tự quay lại khi đóng.
- Đã biết còn vùng chạm nhỏ ở một số trạng thái (chạy `assets` audit trong lab hoặc `tools/sweep.html`); danh sách ở báo cáo bàn giao.

## E. Họp trực tiếp nhiều thiết bị (T205q, `docs/ux/LIVE-MEETING.md`)
- **Phân luồng 3 trục** (vai trò × chế độ Vẽ & ghi / Gõ nhanh / Chỉ xem × làn Bảng / Biên bản / Trao đổi): chế độ chỉ giới hạn thêm trên vai trò. Cần thử "hiểu chế độ mà không đọc chữ" (khung dây + màu + icon) trên Fold 280dp, nơi ba khung dây rất nhỏ.
- **Gõ nhanh một tay**: rủi ro lớn nhất là chọn nhầm làn (Quyết định/Công việc/Ghi chú/Câu hỏi) → viền màu theo làn, làn mặc định Ghi chú, tự nhận tiền tố ("Chốt:", "Việc:", "Hỏi:", @tên), nút "Đổi làn" sau khi gửi. Enter không gửi (IME chốt chữ) nên bắt buộc có nút Gửi. Chữ 200% và máy cao < 700dp: ô gõ chiếm gần hết nguồn cấp → cần thử, cân nhắc chế độ "chỉ ô gõ".
- **Bảng trên iPad**: chống chạm nhầm lòng bàn tay (chỉ nhận bút, bỏ qua ngón chạm ≤ 0,9 giây sau bút) chỉ mới giả lập; iPad dọc 744–834dp: bảng chỉ chiếm ~50% chiều cao → cân nhắc bảng cao hơn khi dọc. Chọn vòng/ghi chú dán cần 2 thao tác. Hiệu năng: vẽ lại toàn bộ mỗi khung hình, chưa có lớp đệm (hàng trăm nét).
- **Theo dõi vs tự do** (Chỉ xem): thoát theo dõi khi kéo/phóng/đổi khung/đổi tab; chip "Về chỗ Quân" luôn hiện ngay dưới thanh tab; chưa rõ người dùng có hiểu theo dõi tắt khi chỉ mở tab Biên bản.
- **Khóa/giải thích quyền**: mọi công cụ bị khóa đều có chữ giải thích lý do (vai trò, bảng khóa, chỉ điều phối vẽ, đủ 8 người). Có thể bị đẩy sang Gõ nhanh khi đủ 8 người vẽ → cần quyết định có hàng chờ chỗ vẽ thật không.
- **Điều phối**: dễ nhầm "Quản trị viên" (đồng điều phối) với "điều phối viên"; thuật ngữ mới cần chốt vào GLOSSARY: Điều phối/Host/ホスト, Đồng điều phối/Co-host/共同ホスト, Chế độ/Mode/モード, Làn/Lane/レーン, Biên bản/Minutes/議事録, Ghi chú dán/Sticky note/付箋, chế độ Vẽ & ghi / Gõ nhanh / Chỉ xem (描いて書く / クイック入力 / 閲覧のみ). Làn "Công việc" thay "Việc cần làm" theo GLS-4.4.
- **Giả định mới**: tối đa 8 người cùng vẽ; ghi chú dán khóa mềm 8 giây; khung bảng theo mục chương trình; kết thúc họp lưu ảnh chụp bảng + quyết định + công việc vào ghi chú sự kiện; người xem ngoại tuyến thấy "bản cũ lúc hh:mm" và bị khóa phản ứng.
- **Chưa thử được**: Apple Pencil/bút thật (áp lực, hover, nút tẩy), hai thiết bị vật lý (BroadcastChannel chỉ đồng bộ trong một trình duyệt), VoiceOver/TalkBack, độ trễ cảm nhận, hai khung cùng ghi `localStorage`.

## F. Cài đặt mở rộng (T205r, `docs/ux/SETTINGS.md`)
- **Phạm vi phải nhìn thấy được**: nhãn Tài khoản / Máy này / Không gian trên từng hàng giúp tránh nhầm "đổi trên iPad có đổi điện thoại không?"; ở 280dp nhãn phải được xuống dòng hoặc thu thành biểu tượng.
- **Đăng xuất và Xóa tài khoản** nằm cùng chỗ dễ nhầm → tách bằng vạch + câu "Khác hẳn đăng xuất", buộc đi qua màn xác nhận. Cảnh báo máy lạ cần hai hành động rõ (Đúng là tôi / Không phải tôi) và nói thẳng app không đổi được mật khẩu Google/Apple.
- **Hiện hậu quả cụ thể trước khi xác nhận** ("tắt liên kết công khai vô hiệu hóa 3 liên kết") dễ quyết hơn cảnh báo chung; áp dụng cho mọi cài đặt cấp không gian.
- **Màu nhấn tự chọn** có thể làm nút khó nhìn (màu pha cho tương phản 1,2:1) → bắt buộc kiểm tương phản + "Chỉnh giúp tôi". Studio giao diện nên dùng cỡ chữ cố định trong khung xem trước để không vỡ ở 200%.
- **Hiệu chỉnh vùng với tới** là xấp xỉ (vòng tròn quanh điểm gốc ở mép dưới), không phải đo sinh trắc; cần thử với ngón cái thật (T207). Chế độ một tay đưa thanh công cụ xuống dưới, nút + theo tay thuận; cần kiểm lại khi có thanh điều hướng dưới và bàn phím.
- **Cử chỉ**: phải có đường thay thế không cần cử chỉ (phím mũi tên, menu), phát hiện hai cử chỉ trùng việc, hành động xóa luôn có Hoàn tác bắt buộc; người xem vẫn ghim được (ghim cá nhân).
- **Khóa app**: mã chỉ che app, không mã hóa dữ liệu; quên mã phải đăng xuất và thay đổi chưa đồng bộ có thể mất → nói trung thực; sai 5 lần chờ 30 giây (số giả định). Cần ARC/LEG.
- **Kéo thanh trượt** (cỡ chữ, giờ làm việc) sinh nhiều toast → gộp thành một bước Hoàn tác khi dừng 0,7 giây; nên giới hạn tối đa 2 toast cùng lúc.
- **Tìm kiếm cài đặt** không phân biệt dấu làm "tối" khớp cả "tôi" ("của tôi") → xếp hạng khớp tên/từ khóa lên trước, nhưng vẫn lọt; cân nhắc từ điển đồng nghĩa có trọng số.
- **Ưu tiên lịch** (ngày đầu tuần, 12/24 giờ, múi giờ thứ hai) là điểm khác Việt–Nhật rẻ nhưng giá trị cao; cần nối đủ vào lịch (`cal.view`, `region.dateFmt` chưa nối).
- **Kỹ thuật prototype**: `core.js` gắn `data-lang`, `data-hand`, `data-state`… lên `<body>` nên selector trùng tên trong màn hình khớp nhầm mọi lần click; `body.wide` chỉ từ 840dp nên tablet dọc 744–834dp chưa có hai cột.
- **Giả định cần duyệt**: `ws.membersInvite` chỉ Chủ sở hữu và đổi bảng quyền; `ws.publicLinks` Quản trị viên + Chủ sở hữu; dòng "Trình duyệt web" trong danh sách thiết bị dù web làm sau; thời hạn lưu dữ liệu "chờ pháp lý"; PERMISSIONS không quy định ai đổi `ws.trashDays`, `ws.dailyShared`.
- **Chưa thử được**: cảm ứng/bút/rung/âm thanh/Face ID thật, VoiceOver/TalkBack, hai thiết bị vật lý, Safari/iOS.

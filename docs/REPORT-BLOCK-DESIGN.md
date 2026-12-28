# Thiết kế: báo cáo và chặn nội dung lạm dụng (chưa viết mã)

> Q373 · 2026-12-28 · Chỉ là tài liệu để chủ dự án quyết. **Không có mã, không gửi thông tin dự án ra ngoài** (chỉ đọc trang công khai của Apple và Google). Câu hỏi cho chủ dự án nằm ở cuối và đã thêm vào [`OWNER-DECISIONS.md`](OWNER-DECISIONS.md).

## 1. Yêu cầu hiện hành (đọc ngày 2026-12-28)
Nguồn đọc trực tiếp trang chính thức. Ghi chú nguồn: phần Apple 1.2 và 1.5 đọc nguyên văn; dòng 5.1.1(v) và ngày cập nhật của Apple chỉ có từ bản tóm tắt tự động, **cần đối chiếu lại trên trang thật trước khi trích**. Trang Google không hiện ngày cập nhật (chỉ "©2026").

### Apple, App Store Review Guidelines
Trang: <https://developer.apple.com/app-store/review/guidelines/> (mục 1.2, 1.2.1, 1.5).
- **1.2 Nội dung do người dùng tạo** áp dụng cho app mà người dùng "tạo, tải lên, chia sẻ hoặc đóng góp" nội dung. App như vậy **phải có**:
  1. cách **lọc** nội dung không phù hợp trước khi đăng;
  2. cơ chế **báo cáo** nội dung xúc phạm **và phản hồi kịp thời** (không nêu số giờ cụ thể);
  3. khả năng **chặn** người dùng lạm dụng;
  4. **thông tin liên hệ công khai** để người dùng dễ liên lạc.
- Vi phạm: Apple yêu cầu gỡ nội dung và nộp kế hoạch tuân thủ; app có thể bị gỡ cho tới khi tuân thủ; vi phạm nặng hoặc lặp lại có thể bị loại khỏi App Store và chương trình nhà phát triển.
- **1.5 Thông tin nhà phát triển**: app và Support URL phải có cách liên hệ dễ dàng.
- 5.1.1(v) (chưa kiểm nguyên văn): app cho tạo tài khoản phải cho xóa tài khoản trong app. Đã làm; xem `WEB-DELETE-DESIGN.md`.

### Google Play, chính sách Nội dung do người dùng tạo (UGC)
Trang: <https://support.google.com/googleplay/android-developer/answer/9876937>.
- Phải có "kiểm duyệt đủ mạnh" phù hợp loại nội dung, gồm: điều khoản/chính sách người dùng mà người dùng **đồng ý trước khi tạo/tải lên**; định nghĩa và **cấm** nội dung, hành vi xấu trong điều khoản; hệ thống **báo cáo và chặn trong app** đối với nội dung và người dùng; **hành động** với người vi phạm.
- App có tương tác 1–1 (nhắn tin trực tiếp): phải cho **chặn trong app**. App có UGC công khai: phải cho **báo cáo người dùng và nội dung** và chặn người dùng.
- Không có thời hạn phản hồi cố định; ví dụ vi phạm: "liên tục không xử lý khiếu nại" của người dùng.
- Không đòi thông tin liên hệ riêng trong chính sách này (đã có ở Data safety và mục liên hệ).

### Google Play, xóa tài khoản (liên quan)
Trang: <https://support.google.com/googleplay/android-developer/answer/13327111>: đường dẫn xóa trong app **và** liên kết web yêu cầu xóa. Đã có thiết kế riêng (`WEB-DELETE-DESIGN.md`).

## 2. App của ta đang có và thiếu gì
Người dùng thấy nội dung của người khác ở: **ghi chú và bình luận trong không gian chung**, **tên/ảnh thành viên**, **lời nhắc (@)** và **liên kết mời**. Không có tin nhắn riêng, không có nội dung công khai tìm kiếm được (vào không gian chỉ qua lời mời; `publicLinks` là liên kết riêng cho từng ghi chú).

| Yêu cầu | Hiện trạng | Thiếu |
|---|---|---|
| Báo cáo | Màn Báo cáo có form (`AbuseReport`: loại, mã nội dung, không gian, lý do, ghi chú ≤ 500 ký tự, **không** gửi tiêu đề/nội dung/tên) | `reportGatewayProvider` là `null` ở release nên **không gửi được**; chưa có chỗ nhận (không có bộ sưu tập, Function hay email); chưa có lối vào từ bình luận/thành viên/ghi chú |
| Chặn | Chủ/Quản trị có thể xóa thành viên, đổi vai trò; ai cũng rời được không gian | **Chưa có chặn** theo nghĩa người dùng tự ẩn một người |
| Lọc | Giới hạn độ dài, vai trò chỉnh sửa/chỉ xem, chỉ vào qua lời mời | Chưa có lọc chữ; cần quyết có cần không (xem câu hỏi) |
| Điều khoản | Màn điều khoản là bản nháp | Chưa có điều khoản định nghĩa và cấm nội dung xấu, chưa có bước đồng ý trước khi tạo/đăng |
| Liên hệ công khai | Email hỗ trợ prod = `null` (ẩn) | Cần địa chỉ thật (chủ dự án) |
| Phản hồi | Chưa có quy trình | Cần người nhận, nơi xem, thời hạn nội bộ |

## 3. Phương án nhận báo cáo
| | A. Email | B. Function ghi vào bộ sưu tập riêng | C. Client ghi trực tiếp, Rules chỉ cho tạo |
|---|---|---|---|
| Cách làm | Mở ứng dụng email của người dùng với nội dung đã điền sẵn tới hộp thư hỗ trợ | Callable `submitReport` (cần đăng nhập, kiểm là thành viên không gian đó, giới hạn tần suất) ghi `reports/{id}` bằng Admin SDK; Rules chặn mọi đọc/ghi từ app | App ghi `reports/{id}` qua Rules: chỉ `create`, chỉ người đăng nhập, danh sách trường cố định, giới hạn kích thước, không `read/update/delete` |
| Chi phí | 0 đồng; cần plugin mở email (đổi `pubspec`, báo Tech Lead trước) và một hộp thư thật | Cần Blaze (đã dự kiến cho Functions, xem `firebase/BLAZE-SETUP.md`); mỗi lần gọi vài đồng/ngàn lần, thực tế gần 0 | 0 thêm; chạy được cả khi chưa có Function |
| Riêng tư | Lộ email người báo cho hộp thư hỗ trợ; gói trong email do người dùng sửa được; không kiểm chứng được người báo | Gói tối thiểu như hiện nay (mã, lý do, ghi chú); `reporterUid` lấy từ token chứ không tin client; chủ dự án đọc trong Console | Giống B nhưng `reporterUid` phải đối chiếu với `request.auth.uid` trong Rules |
| Rules | Không đổi | Thêm `match /reports/{id} { allow read, write: if false; }` (Admin SDK bỏ qua Rules); thêm test Rules | Thêm `allow create` với kiểm trường/độ dài/thành viên; test Rules; **không** `read` |
| Chống lạm dụng chính hệ thống báo cáo | Yếu (ai cũng gửi được, không giới hạn) | Tốt (giới hạn theo `uid`, theo không gian, dùng chung `users/{uid}/limits`) | Trung bình (Rules không đếm được tần suất) |
| Báo cho chủ dự án | Có sẵn (email tới) | Phải tự mở Console; muốn email thì thêm Function gửi thư/extension (tốn thêm) | Như B |
| Phù hợp Apple/Google | Chấp nhận được nhưng người dùng ra khỏi app; Google đòi "trong app" | Đạt: báo cáo trong app | Đạt |

**Đề xuất:** **B** làm đích chính (đã đi cùng Blaze và Functions Dev A đang làm), **C** là cách tạm nếu muốn báo cáo chạy trước khi có Function. Không chọn A làm đường chính vì Google đòi báo cáo trong app.

## 4. "Chặn" nghĩa là gì trong không gian chung
Không gian chung là tài liệu cùng sửa, nên **không thể ẩn một người khỏi ghi chú họ cùng viết** mà không làm hỏng nội dung của người khác. Đề xuất định nghĩa:
1. **Chặn (người dùng tự làm, theo từng người):** ẩn **bình luận, lời nhắc (@) và thông báo** từ người đó; tên hiển thị thành "Người đã chặn"; họ không mời được mình vào không gian mới (lời mời từ họ bị từ chối khi mở). **Không** xóa dữ liệu của họ, **không** báo cho họ, **không** ảnh hưởng người khác. Gỡ chặn bất cứ lúc nào trong Cài đặt.
2. **Khi cần cắt hẳn:** người dùng **rời không gian** (đã có) hoặc nhờ Chủ/Quản trị **xóa thành viên** (đã có). Chủ không gian không bị chặn được (muốn tránh thì rời).
3. **Nội dung vi phạm:** do Chủ/Quản trị xóa trong không gian; báo cáo gửi tới chủ dự án chỉ để xử lý tài khoản vi phạm (khóa) ở mức dự án.
Lưu chặn ở `users/{uid}/blocks/{blockedUid}` (Rules: chỉ chủ tài khoản đọc/ghi; đồng bộ giữa máy). Ngoại tuyến vẫn áp dụng từ bản lưu trên máy.

## 5. Chia lát triển khai (đề xuất, mỗi lát một PR nhỏ)
| Lát | Nội dung | Phụ thuộc |
|---|---|---|
| L1 | Rules `reports` + test Rules (C), hoặc Function `submitReport` + Rules + test (B) | Chủ dự án chốt phương án; B cần Blaze |
| L2 | Nối `reportGatewayProvider` ở release (bỏ `null`), thông báo thành công chỉ khi máy chủ nhận; mã báo cáo thật | L1 |
| L3 | Lối vào báo cáo: menu bình luận, hàng thành viên, menu ghi chú; điền sẵn gói (không nội dung) | L2 |
| L4 | Chặn cục bộ: ẩn bình luận/@/thông báo của người bị chặn; dòng "Người đã chặn" | L3 |
| L5 | Đồng bộ danh sách chặn + màn quản lý trong Cài đặt + gỡ chặn; chặn lời mời | L4, Rules `blocks` |
| L6 | Điều khoản thật: định nghĩa nội dung bị cấm, đồng ý trước khi tạo/đăng; email hỗ trợ thật | Chủ dự án + pháp lý |
| L7 | Quy trình xử lý: ai đọc `reports`, thời hạn nội bộ, cách khóa tài khoản, cách trả lời người báo | Chủ dự án |
Sau L2–L3, sửa lại chữ "chưa mở ở bản này" ở điều khoản/Cài đặt (đã đặt ở Q372) và thêm test.

## 6. Việc không làm trong tài liệu này
Không viết mã, không đổi Rules, không deploy, không gửi thông tin dự án ra ngoài. Dùng gói báo cáo hiện có làm cơ sở; không thêm trường nào chứa nội dung người dùng.

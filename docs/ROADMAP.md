# Lộ trình đưa Best Note từ giao diện sang ứng dụng chạy thật

> Trạng thái: **đã thống nhất với chủ dự án (2026-11-30)**, chỉnh khi có quyết định mới.
> Hiện tại: giao diện của ghi chú, lịch tháng, tìm kiếm, thư mục, thẻ, thùng rác, trình soạn thảo cơ bản đã có trên `main`, nhưng **mọi dữ liệu là bản giả** (`lib/data/fake`) và bản release chưa chạy được (provider ném `UnimplementedError`).

## 1. Quyết định đã chốt
| Mục | Quyết định |
|---|---|
| Lợi thế sản phẩm | Ghi chú họp và chốt ý tưởng chung (để ý tưởng không chỉ là lời nói), nhanh và offline-first, lịch và ghi chú là một, cộng tác thời gian thực, Việt–Nhật hàng đầu |
| Phạm vi 1.0 | **Ghi chú và Lịch phải hoàn chỉnh**, kèm tài khoản, không gian làm việc, thành viên và lời mời, thông báo, đồng bộ, gói |
| Họp trực tiếp (bảng vẽ, biên bản, phát lại, 12 màn `live-*`) | **Phiên bản 1.1** |
| Backend | Flutter + Firebase (Auth, Firestore, Storage, Functions 2nd gen, FCM, App Check, Remote Config, Crashlytics) |
| Vùng dữ liệu | `asia-east1` (Đài Loan) cho Firestore, Storage và Functions; cùng vùng để tránh độ trễ giữa các dịch vụ |
| Đăng nhập | Google và Apple (chủ dự án đã có tài khoản Apple Developer) |
| Lát cắt chạy thật đầu tiên | Đăng nhập + ghi chú offline-first |
| Chuyển động | Xây hệ `AppMotion` trước, chuyển có chọn lọc các hiệu ứng đặc trưng của prototype |

**Quyết định có điều kiện (cộng tác thời gian thực):** 1.0 hướng tới đồng sửa thời gian thực bằng Yjs. Nếu spike R3 không đạt (gõ tiếng Việt/Nhật bị lỗi, hoặc cộng tác không hội tụ), 1.0 phát hành với soạn thảo theo khối, phát hiện xung đột phiên bản (đã có), bình luận, phiên bản và hiện diện; đồng sửa thời gian thực chuyển sang 1.0.x. Quyết định này đưa ra ở cổng cuối R3, không đưa ra trước.

## 2. Các mốc
Mỗi mốc có điều kiện "xong" kiểm được bằng test hoặc thao tác thật, không chỉ "có màn hình".

### R0 — Nền (chạy thật được trên máy)
- [ ] Ba dự án Firebase: `best-note-dev`, `best-note-staging`, `best-note-prod`, vùng `asia-east1`, gói Blaze có ngưỡng cảnh báo chi phí (chủ dự án làm)
- [ ] Ba flavor (dev, staging, prod) với cấu hình Firebase riêng (`firebase_options_<env>.dart`)
- [ ] `AppMotion`: token thời lượng 120/220/340 ms, đường cong chuẩn và lò xo, tự về 0 khi hệ điều hành bật giảm chuyển động, phản hồi rung; chuyển trang
- [ ] CI: analyze, test, kiểm thử Security Rules bằng Firebase Emulator
- **Xong khi:** app bản dev, staging và release khởi động mà không còn `UnimplementedError`, và màn đầu vào dữ liệu thật hiện được trạng thái rỗng.

### R1 — Dữ liệu thật: đăng nhập và ghi chú offline-first
- [ ] Firebase Auth: Google, Apple; phiên, đăng xuất, hết phiên, xóa tài khoản (luồng đã có giao diện)
- [ ] Drift: ghi chú, thư mục, thẻ, thùng rác, mẫu; hàng đợi `outbox`; migration có test
- [ ] Đồng bộ ghi chú, thư mục, thẻ với Firestore (không gian, thành viên, vai trò)
- [ ] Security Rules thật theo vai trò (xem llại các ghi chú "phải do Security Rules thực thi" trong các giao diện repository), có ma trận test vai trò × thao tác
- [ ] Thay mọi repository giả bằng bản thật; bản giả chỉ còn trong test và debug
- **Xong khi:** tạo ghi chú khi tắt mạng, bật mạng thì hiện ở máy thứ hai; viewer không ghi được dù gọi trực tiếp; xóa ghi chú vào thùng rác và khôi phục hoạt động giữa hai máy.

### R2 — Lịch thật
- [ ] Sự kiện lưu thật (UTC + múi giờ cho sự kiện có giờ, ngày thuần cho cả ngày), lặp RRULE, ngoại lệ chuỗi lặp ("chỉ lần này / từ đây / tất cả")
- [ ] Tuần, ngày, danh sách, tạo nhanh, chỉnh đầy đủ, người tham gia, màu, địa điểm
- [ ] Nhắc hẹn (FCM + thông báo cục bộ), múi giờ thiết bị thật (thay `viewerTzProvider` cố định)
- [ ] Ghi chú gắn sự kiện (tờ họp), việc cần làm sinh từ ghi chú hiện trên lịch
- [ ] Lớp Google Calendar chỉ đọc (xác nhận phạm vi với chủ dự án)
- **Xong khi:** sự kiện lặp hiển thị đúng qua giờ mùa hè và đổi múi giờ; nhắc hẹn đến đúng giờ khi app đóng; mở tờ họp từ sự kiện và việc sinh ra hiện đúng ngày hạn.

### R3 — Cộng tác
- [ ] Spike (1–2 ttuần): AppFlowy Editor hoặc flutter_quill + y_crdt; thử Telex, VNI, IME tiếng Nhật, bình luận neo đoạn, đọc màn hình
- [ ] Cổng quyết định thư viện và quyết định có điều kiện ở mục 1
- [ ] Hiện diện, bình luận, phiên bản (xem, so sánh, khôi phục, đặt tên), gộp khi offline
- **Xong khi:** hai người gõ cùng lúc không mất chữ và hội tụ cùng nội dung; gõ tiếng Việt và Nhật không lỗi; khôi phục phiên bản không ghi đè lịch sử.

### R4 — Ghi chú họp để chốt ý tưởng
- [ ] Mẫu họp có khối "Quyết định" và "Việc cần làm" (người nhận, hạn)
- [ ] Việc cần làm sinh từ ghi chú hiện trong lịch và nhắc theo hạn
- [ ] Trang tóm tắt cuộc họp chia sẻ được qua liên kết
- **Xong khi:** từ một ghi chú họp, mỗi quyết định và việc có chủ, có hạn, tìm lại được và hiện trên lịch của người nhận.

### R5 — Hoàn thiện và phát hành thử
- [ ] i18n vi/en/ja thật (`intl` và ARB), ngày đầu tuần và định dạng theo vùng
- [ ] Hiệu năng, trợ năng (cỡ chữ 200%, đọc màn hình), pin và dung lượng
- [ ] Gói và thanh toán (phục hồi, giới hạn gói), quyền riêng tư và xóa dữ liệu 30 ngày
- [ ] TestFlight và bản thử nội bộ Google Play, Crashlytics, kill-switch
- **Xong khi:** nhóm người dùng thật dùng liên tục một tuần không mất dữ liệu.

### 1.1 — Họp trực tiếp
Bảng vẽ, biên bản theo làn, hiện diện thời gian thực, phát lại; xem `design/prototype/screens/11-live-meeting`. Có thể cần Realtime Database hoặc WebSocket (xem `docs/ARCHITECTURE.md` giả định 4).

## 3. Chỉ tiêu "tốt hơn Notion và Apple Calendar"
Các ngưỡng dưới đây là **đề xuất ban đầu**, chưa đo; phải đo trên máy thật rồi chỉnh.

| Chỉ tiêu | Ngưỡng đề xuất | Đo ở |
|---|---|---|
| Mở app đến khi thấy ghi chú gần nhất | < 1,5 giây, Android tầm trung | R1 |
| Gõ chữ đến khi lưu cục bộ xong | Không chặn giao diện (khung hình ≥ 55 fps khi gõ) | R1 |
| Ghi và đọc ghi chú, lịch khi không có mạng | 100% chức năng đọc/ghi dùng được | R1, R2 |
| Hội tụ khi hai người sửa cùng lúc | 0 lần mất chữ trong bộ test ngẫu nhiên | R3 |
| Sự kiện lặp qua giờ mùa hè | 100% đúng trong bộ test múi giờ | R2 |

## 4. Việc chủ dự án làm cho R0
1. Tạo ba dự án Firebase, chọn vùng `asia-east1` cho Firestore và Storage (không đổi được sau khi tạo), gói Blaze với ngưỡng cảnh báo chi phí.
2. Bật Authentication (Google, Apple), Firestore, Storage, Functions, App Check.
3. Apple: tạo App ID có Sign in with Apple, Services ID và khóa Sign in with Apple trong Apple Developer, rồi khai báo trong Firebase Auth.
4. Chạy `firebase login`, `dart pub global activate flutterfire_cli`, rồi `flutterfire configure` cho từng môi trường để sinh `firebase_options_<env>.dart`; commit các file này (đây là cấu hình dự án, không phải khóa bí mật).
5. Không gửi khóa dịch vụ, mật khẩu hay token cho bất kỳ ai; chỉ cần ghi tên ba dự án vào mô tả PR R0.

## 5. Rủi ro
- Yjs trên Dart còn non: R3 là đường găng, quyết định có điều kiện ở mục 1 để không chặn 1.0.
- Đăng nhập Apple: cấu hình Services ID dễ sai; làm sớm ở R0 để phát hiện.
- Vùng Đài Loan: gần Nhật và nhanh hơn Singapore cho người dùng Nhật; với người dùng Việt Nam độ trễ có thể cao hơn một chút, cần đo ở R1 và có thể bù bằng offline-first.
- Chi phí Firestore tăng nhanh nếu đồng bộ nhiều tài liệu nhỏ; đo ở R1 trước khi mở rộng.

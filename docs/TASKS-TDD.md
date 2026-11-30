# Quy trình làm theo test (TDD) và danh sách việc còn lại

> Phạm vi: hoàn thiện mọi chức năng của app 1.0 **không cần Firebase** (chủ dự án cài Firebase sau). Phần cần Firebase ghi ở mục 5.
> Đọc kèm: `CLAUDE.md`, `docs/ROADMAP.md`, `docs/APP-FLOW-AND-STRUCTURE.md`.

## 1. Quy trình bắt buộc cho MỌI task (test trước, code sau)

1. **Nhánh và PR:** tạo nhánh từ `main` mới nhất, một PR cho một task, **không xếp chồng PR**.
2. **Bước ĐỎ — commit chỉ chứa test** (`test: <việc> (red)`): viết test mô tả đúng đầu ra mong muốn, gồm cả các ca biên nêu trong task. Chạy `flutter test` và dán đoạn kết quả **fail** vào mô tả PR. Chưa sửa `app/lib`, trừ phần khai báo kiểu và chữ ký hàm tối thiểu để test biên dịch được (thân hàm ném `UnimplementedError`).
3. **Bước XANH — commit code** (`feat: ...`): viết mã vừa đủ để các test ở bước 2 qua.
4. **Bước DỌN** (`refactor: ...`): làm gọn khi test vẫn xanh.
5. **Test là bản đặc tả, không được hạ chuẩn:** sau bước 2, không xóa test và không nới điều kiện kiểm (`expect`) của test đã viết. Nếu một test sai thật, sửa trong commit riêng `test(fix): ...` và nêu lý do ở mục "Thay đổi test" trong PR. Người review sẽ so sánh các file test giữa commit đỏ và commit cuối; chỉ được thêm test, không được bớt hoặc nới.
6. **Cổng nghiệm thu cuối:** chạy lại nguyên các file test của bước 2 ở commit cuối (không sửa) cùng toàn bộ bộ test, `flutter analyze`, và hai lệnh `grep` trong skill `theme-consistency`. Dán kết quả vào PR.
7. **Chứng minh test có tác dụng** (cho logic quan trọng: múi giờ, RRULE, đồng bộ, phân quyền, bảo mật): tạm làm sai mã (ví dụ đổi một điều kiện) và cho thấy test fail, rồi hoàn lại. Ghi lại trong PR.
8. **Tính tất định:** đồng hồ, múi giờ, UUID, ngẫu nhiên, mạng đều đi qua provider thay được trong test; không dùng `DateTime.now()`, `Random()` hay `Future.delayed` thật trong logic.

### Các loại test bắt buộc theo từng loại việc
| Loại việc | Test phải có |
|---|---|
| Logic thuần (parser, RRULE, đổi múi giờ, bỏ dấu, quyền) | Test theo bảng (nhiều ca), ca biên, ca lỗi; với RRULE và múi giờ thêm test ngẫu nhiên có seed so với bản tham chiếu viết riêng trong test |
| Notifier | Thành công, lỗi repository (hoàn lại), quyền (editor, commenter, viewer), xung đột `revision`, thay đổi xen vào lúc chờ |
| Repository | **Bộ test hợp đồng dùng chung** `repositoryContract(factory)` chạy trên bản giả và bản thật (Drift, sau này Firestore) để hai bản cư xử giống nhau |
| Màn hình | Đủ trạng thái (default, loading, empty, error, offline, chỉ xem, không quyền), vùng chạm ≥ 44dp, cỡ chữ 200% không overflow, golden sáng/tối sau khi bố cục ổn định |
| Luồng | Test luồng nhiều màn (`test/flows/`) cho đường đi chính của mỗi nhóm chức năng |
| Phụ thuộc vào mạng | Mô phỏng mất mạng, chậm, trùng gói, sai thứ tự, thất bại giữa chừng |

### Việc đầu tiên (Z0): bảo vệ quy trình bằng CI
- Thêm `tool/tdd_guard.sh` và job `tdd-guard` trong `.github/workflows/ci.yml` cho PR: PR có sửa `app/lib/**` mà không có commit nào chạm `app/test/**` **trước** commit đầu tiên chạm `app/lib/**` (không tính tài liệu và file sinh tự động) thì fail. Script có test cho các ca: test trước (qua), code trước (fail), chỉ sửa tài liệu (qua).
- Thêm báo cáo độ phủ: `flutter test --coverage`; phần mã mới trong `app/lib/data/**` và `app/lib/core/utils/**` phải đạt ≥ 90% dòng, nếu không CI fail.
- Hạn chế đã biết: guard chỉ kiểm thứ tự commit, có thể bị lách (rebase, gộp commit). Người review vẫn kiểm tay bước 5 của quy trình ở trên.

## 2. Thứ tự thực hiện
Làm theo lô. Trong một lô có thể làm song song các task không phụ thuộc nhau. **Lô A là điều kiện để app chạy thật:** sau lô A, app dùng được trọn vẹn khi không có mạng, và mọi thứ chỉ còn chờ cổng Firebase.

| Lô | Mục tiêu | Task |
|---|---|---|
| Z | Nền quy trình | Z0 |
| A | Dữ liệu thật cục bộ và đồng bộ (không cần Firebase) | A1 → A2 → A3 → A4 |
| B | Lịch hoàn chỉnh | B1 → B2, B3, B4, B5, B6 |
| C | Ghi chú và trình soạn thảo | C1, C2 → C3, C4 |
| D | Không gian, thành viên, chia sẻ | D1, D2, D3 |
| E | Cài đặt, riêng tư, gói | E1 … E5 |
| F | Hoàn thiện | F1 (i18n), F2 (trợ năng), F3 (hiệu năng) |

## 3. Chi tiết task

### Lô A — Dữ liệu thật cục bộ và đồng bộ
**A1. Cơ sở dữ liệu Drift và migration.**
- Test trước: DAO cho ghi chú, thư mục, thẻ, thùng rác, mẫu, sự kiện, việc, thành viên (đọc, ghi, xóa, lọc theo khoảng ngày); test migration từ phiên bản 1 lên n giữ nguyên dữ liệu; ràng buộc (khóa ngoài `folderId`, `tagId`); chỉ mục theo ngày.
- Xong khi: DB chạy trong bộ nhớ trong test, schema có phiên bản và file schema lưu trong repo.

**A2. Repository thật cục bộ thay bản giả ở release.**
- Test trước: bộ hợp đồng `repositoryContract` cho từng repository (`Notes`, `Folders`, `Tags`, `Trash`, `Templates`, `Calendar`, `Tasks`, `NoteDocuments`, `Members`), chạy trên bản giả hiện có **trước**, rồi trên bản Drift. Gồm: tạo idempotent theo UUID, `revision` tăng đơn điệu, xung đột, xóa không tồn tại, thứ tự.
- Xong khi: provider ở release không còn ném `UnimplementedError`; bản giả chỉ còn trong test và debug; bản release chạy được mọi màn trên dữ liệu thật trong máy.

**A3. Hàng đợi gửi (outbox) và bộ đồng bộ với cổng từ xa trừu tượng.**
- Test trước: `RemoteGateway` (giao diện) có bản giả điều khiển được trong test. Ca kiểm: ghi vào DB và outbox trong một giao dịch; gửi lại sau lỗi với lùi thời gian; gửi trùng gói vẫn một kết quả; không đổi thứ tự thao tác cùng một bản ghi; xung đột `revision` đưa vào danh sách chờ xử lý; từ chối do mất quyền; mất mạng giữa chừng; khởi động lại app giữa chừng vẫn gửi tiếp.
- Màn hình nối vào trạng thái outbox: `SYNC-STATUS`, `PENDING`, `CONFLICT`, `REJECTED`, `NEEDNET`, `OFFLINE`, `LOADING`.
- Xong khi: khi chủ dự án cài Firebase, chỉ cần viết `FirestoreRemoteGateway` chạy cùng bộ test của cổng.

**A4. Trạng thái mạng thật và phiên đăng nhập trừu tượng.**
- Test trước: `connectivity_plus` bọc sau `ConnectivityService` có bản giả; `offlineProvider` đổi theo; `AuthRepository` (giao diện) có bản giả cho dev. Giữ nguyên `guards.dart` và test hiện có.
- Xong khi: `offlineProvider` không còn mặc định giả; luồng đăng nhập chạy được với `AuthRepository` giả ở flavor dev.

### Lô B — Lịch hoàn chỉnh
**B1. Bộ tính RRULE (logic thuần).**
- Test trước: ví dụ trong RFC 5545 làm bảng test; `DAILY`, `WEEKLY` + `BYDAY`, `MONTHLY` + `BYMONTHDAY`/`BYDAY`, `YEARLY`, `INTERVAL`, `COUNT`, `UNTIL`, `EXDATE`; lặp theo múi giờ của sự kiện qua giờ mùa hè (8/3 và 1/11/2026 New York) giữ đúng giờ tường; ngày 29/2, 31 hằng tháng; test ngẫu nhiên có seed so với bản tham chiếu viết đơn giản trong test.
- Xong khi: `EventIndex` trải sự kiện lặp trong khoảng đã tải với giới hạn số lần trải; test hiệu năng 1000 sự kiện.

**B2. Màn Lặp và hộp thoại phạm vi (`CAL-REPEAT`, `EVT-SCOPE`).**
- Test trước: sửa "chỉ lần này" tạo ngoại lệ, "từ đây" tách chuỗi (cắt `UNTIL` của chuỗi cũ), "tất cả" sửa gốc; xóa tương tự; xung đột `revision` trên chuỗi.

**B3. Màn Giờ, Múi giờ, Màu, Địa điểm, Người tham gia (`CAL-TIME`, `TZ`, `COLOR`, `LOCATION`, `INVITEES`).**
- Test trước: đổi múi giờ sự kiện giữ nguyên thời điểm; nhập giờ rơi vào khoảng nhảy giờ mùa hè; mời người tham gia chỉ trong danh sách thành viên.

**B4. Nhắc hẹn cục bộ (`NOTIF-REMINDER`, `PRIMER`, `DENIED`, `SETTINGS`, `OSPROMPT`).**
- Test trước: hàm tính các lần nhắc kế tiếp (có lặp, giờ mùa hè, "trước 10 phút"); bộ lập lịch bọc sau `ReminderScheduler` có bản giả; luồng xin quyền (chưa hỏi, từ chối, từ chối vĩnh viễn); hủy khi sửa hoặc xóa sự kiện.
- Dùng `flutter_local_notifications`. Đẩy từ máy chủ (FCM) để mục 5.

**B5. Ghi chú gắn sự kiện và việc cần làm (`EVN-*`, `DAY-DONE`, `DAY-ASSIGN`, `DAY-DUE`).**
- Test trước: tạo tờ họp từ sự kiện, sự kiện lặp mở được tờ của lần trước (`EVN-PREVIOUS`) và của cả chuỗi (`EVN-SERIES`); xóa sự kiện giữ ghi chú, gỡ liên kết; việc sinh từ ghi chú có người nhận và hạn, hiện đúng ngày theo múi giờ người xem; quyền đọc tờ họp theo vai trò (`EVN-ACCESS`).

**B6. Cử chỉ lịch (`CAL-OFFLINE`, kéo để tạo và dời, vuốt tuần).**
- Test trước: ánh xạ tọa độ kéo sang thời gian bước 15 phút (logic thuần, có giới hạn đầu và cuối ngày, ngày chuyển giờ); test cử chỉ bằng `WidgetTester`.

### Lô C — Ghi chú và trình soạn thảo
**C1. Menu hành động, ghi nhanh, đính kèm (`NOTE-ACTIONS`, `QUICK`, `ATTACH`, `IMAGE`).**
- Test trước: ghim, chuyển thư mục, gắn thẻ, nhân đôi (bản sao có UUID mới), xóa vào thùng rác; quyền theo vai trò; đính kèm tệp lưu cục bộ (giới hạn kích thước, loại tệp, tên tệp hợp lệ).

**C2. Spike chọn thư viện soạn thảo** (nhánh riêng, không merge vào `app/lib`): AppFlowy Editor so với flutter_quill cộng y_crdt. Test trước dưới dạng **tiêu chí chấp nhận có thể chạy**: gõ Telex, VNI, IME tiếng Nhật không mất chữ; neo bình luận bám đoạn khi chèn trước; hai tài liệu hội tụ khi áp dụng cập nhật sai thứ tự. Kết quả ghi ở `docs/spikes/editor.md`. Chủ dự án quyết định ở cổng cuối R3.

**C3. Bình luận, phiên bản, hiện diện (`CMT-*`, `VER-*`, `EDIT-PRESENCE`, `EDIT-OFFLINE`, `EDIT-LONG`, `EDIT-READONLY`).** Làm sau C2.
- Test trước: thuật toán neo bình luận (logic thuần), bình luận mồ côi khi đoạn bị xóa; chụp phiên bản, so sánh hai phiên bản (thuật toán khác biệt có test), khôi phục tạo bản mới không ghi đè lịch sử; ghi chú dài (10 000 khối) cuộn mượt (test hiệu năng).

**C4. Tìm kiếm toàn văn.**
- Test trước: chỉ mục FTS5 trong Drift; tiếng Việt không dấu và có dấu, tiếng Nhật, emoji; xếp hạng ổn định; xóa và khôi phục cập nhật chỉ mục; hiệu năng 5000 ghi chú.

### Lô D — Không gian, thành viên, chia sẻ
**D1. Cài đặt không gian và thành viên (`WS-SETTINGS`, `ROLES`, `MEMBER-DETAIL`, `SWITCHER`, `LEAVE`, `DELETE`, `TRANSFER`, `TRANSFER-CONFIRM`).**
- Test trước: chuyển quyền chủ sở hữu (người nhận phải là thành viên, chủ cũ thành quản trị viên, không để không gian không có chủ); rời không gian (chủ không rời được khi chưa chuyển); xóa không gian cần gõ lại tên; chuyển không gian giữ trạng thái.

**D2. Lời mời và liên kết chia sẻ (`WS-INVITE-LINKS`, `SHARE-INVITE`, `SHARE-NOTE`, `SHARE-EVENT`, `LINK-OPEN`, `LINK-PREVIEW`, `LINK-WEB`, `LINK-PUBLIC`).**
- Test trước: sinh token (ít nhất 128 bit ngẫu nhiên, không đoán được; test độ phân bố và độ dài); chỉ lưu băm của token; hạn dùng, số lần dùng, thu hồi; liên kết đã thu hồi hoặc hết hạn cho đúng trạng thái; liên kết công khai chỉ đọc, không lộ thông tin thành viên.

**D3. Ma trận quyền dùng chung giữa app và Security Rules.**
- Test trước: một file `permissions.json` mô tả vai trò × thao tác × bộ sưu tập; test Dart (`canEdit`, `canAssign`, các notifier) và test Security Rules (`firebase/rules-tests`) cùng đọc file này. Thêm một thao tác vào ma trận thì cả hai bên phải đổi, nếu không CI fail.

### Lô E — Cài đặt, riêng tư, gói
- **E1. Cỡ chữ và bố cục (`SET-TEXT`, `SET-LAYOUT`):** test cỡ chữ 85–200% áp dụng thật qua `textScaler`, mọi màn chính không overflow ở 200%, lưu bền.
- **E2. Riêng tư (`SET-PRIVACY`, `PRIV-MANAGE`, `PRIV-CRASH`, `PRIV-KILLSWITCH`, `SET-SCOPES`):** đồng ý và chính sách có phiên bản lưu bền; bật hoặc tắt đo lường theo lựa chọn; cờ kill-switch nằm sau `RemoteFlags` (giao diện, bản giả).
- **E3. Xuất dữ liệu (`SET-EXPORT`):** xuất JSON, Markdown cho ghi chú, ICS cho lịch; test vòng tròn (xuất rồi nhập lại bằng bộ đọc trong test cho kết quả giống ban đầu); ICS đúng múi giờ, RRULE, tiếng Nhật.
- **E4. Gói và giới hạn (`PLAN-*`):** mô hình gói và logic giới hạn thuần (số thành viên, dung lượng), chặn đúng khi chạm giới hạn mà không mất dữ liệu; thanh toán qua cửa hàng để mục 5.
- **E5. Khóa app và bảo mật (`SET-APPLOCK`, `SET-SECURITY`, `SET-DEVICES`, `SET-ACCOUNT`):** `local_auth` sau `AppLockService` có bản giả; khóa khi vào nền theo thời gian chờ; ẩn nội dung trong màn hình đa nhiệm.
- Phần còn lại của nhóm `SET-*` (trợ giúp, có gì mới, giới thiệu, báo lỗi, kho lưu trữ, vùng, đồng bộ, ngoại tuyến): mỗi màn một task nhỏ theo cùng quy trình.

### Lô F — Hoàn thiện
- **F1. i18n vi/en/ja:** `intl` và ARB; test không còn chuỗi tiếng Việt cứng trong `app/lib/features/**` ngoài các file ARB và chuỗi tạm có chú thích (quét ký tự có dấu trong chuỗi); test mỗi khóa có đủ ba ngôn ngữ; test định dạng ngày, số theo vùng.
- **F2. Trợ năng:** test nhãn `Semantics` cho mọi nút biểu tượng, thứ tự tiêu điểm, tương phản màu của token (bảng đo tỉ lệ tương phản sáng và tối ≥ 4.5:1 cho chữ thường).
- **F3. Hiệu năng:** bộ đo khởi động nguội đến khi thấy ghi chú gần nhất và độ mượt khi gõ; ngưỡng theo `docs/ROADMAP.md` mục 3; chạy trong CI trên bộ giả lập hoặc đo thủ công có số liệu ghi trong PR.

## 4. Không làm trong đợt này
Họp trực tiếp (nhóm `LIVE-*`, phiên bản 1.1). Việc cần Firebase xem mục 5.

## 5. Việc chờ Firebase (chủ dự án cài đặt sau)
- R0-B nối Firebase vào ba flavor (`firebase_options_<env>.dart`).
- `FirebaseAuthRepository` (Google, Apple), `FirestoreRemoteGateway` chạy cùng bộ test của cổng ở A3, bộ test hợp đồng của A2 chạy trên bản Firestore.
- Cloud Functions: tạo không gian, mời, chuyển quyền, xóa tài khoản, liên kết chia sẻ, gói.
- Security Rules đầy đủ theo `permissions.json` của D3, Storage rules.
- FCM (đẩy thông báo), Remote Config (kill-switch), Crashlytics, App Check.
- Lớp Google Calendar (`GCAL-*`), thanh toán trong cửa hàng (`PLAN-STORE`).

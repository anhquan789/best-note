# Kiểm đồng bộ trên Firebase thật (`best-note-cfce7`)

> Dành cho chủ dự án, không cần rành kỹ thuật. Làm lần lượt từ phần 0. Mỗi ca ở phần 2 có ô **Đạt / Không đạt**: điền `[x]` vào một ô. Gặp lỗi thì xem phần 3 rồi dùng mẫu ở phần 4 để báo.
> Tài liệu này chỉ hướng dẫn kiểm; **không** dán email, mật khẩu, mã tài khoản (uid) hay khóa nào vào đây hay vào báo lỗi (kho công khai).

**Chuẩn bị chung**
- Tài khoản thử riêng (một email không dùng cho việc thật), mật khẩu tự đặt. Không dùng tài khoản thật của khách hàng.
- iOS Simulator (iPhone 17 Pro) hoặc máy thật; nếu kiểm "hai máy" thì cần hai thiết bị (hoặc một Simulator + một máy thật).
- Chạy app bản dev nối Firebase thật (không chạy chế độ dữ liệu giả):
  ```bash
  cd app && flutter run --flavor dev -t lib/main_dev.dart
  ```
  (Bản dev/staging ở chế độ debug mặc định dùng dữ liệu thật, trừ khi thêm `--dart-define=FAKE_DATA=true`: **đừng thêm**.)
- Project là `best-note-cfce7` (Blaze, Firestore asia-east1, dùng chung cho dev và staging; project cũ `teamnotes-dev` đã bỏ vì chính sách tổ chức chặn quyền gọi Functions).

---

## 0. Triển khai Rules và cách biết đã đúng

Agent **không** tự deploy; chỉ chủ dự án chạy. Cần đã đăng nhập Firebase CLI (`firebase login`) bằng tài khoản có quyền trên `best-note-cfce7`.

```bash
cd "<thư mục gốc repo đã clone>"   # nơi có firebase.json
firebase deploy --only firestore:rules --project best-note-cfce7
```

Cách biết đã deploy đúng:
1. Lệnh kết thúc bằng dòng `Deploy complete!` (không có chữ `Error`).
2. Mở Firebase Console → dự án `best-note-cfce7` → **Firestore Database** → thẻ **Rules**: dòng "Published" ghi thời điểm vừa deploy, và nội dung có đoạn `function personalWid(uid) { return 'p_' + uid; }` cùng dòng `allow get: if signedIn() && wid == personalWid(request.auth.uid);` (đọc không gian cá nhân của chính mình).
3. Làm lại bước deploy mỗi khi có PR sửa `firebase/firestore.rules` (PR sẽ ghi rõ). PR #490 (sửa lỗi lần đồng bộ đầu `permission-denied`) **bắt buộc** phải deploy.

| Ca | Kết quả mong đợi | Đạt | Không đạt |
|---|---|:-:|:-:|
| 0.1 Deploy Rules | `Deploy complete!`, Console → Rules có `allow get ... personalWid` | [ ] | [ ] |

---

## 1. Đăng nhập và bật đồng bộ

1. Mở app. Ở màn "Chào mừng bạn" chọn đăng nhập bằng email: nhập email thử, mật khẩu, bấm **Tạo tài khoản** (lần đầu) hoặc **Đăng nhập**. (Đăng nhập Google chỉ dùng nếu đã cấu hình; không bắt buộc cho đợt kiểm này.)
2. Lần đầu app hỏi **"Đồng bộ lên tài khoản của bạn?"**: bấm **Bật đồng bộ**. (Chọn "Để sau, chỉ lưu trên máy" thì sẽ không đồng bộ: dùng để kiểm ca 2.0 bên dưới.)
3. Vào **Cài đặt → Đồng bộ → Trung tâm đồng bộ**. Đầu trang phải ghi **"Đã đồng bộ"** (hoặc "Đang gửi…" rồi "Đã đồng bộ"). Nếu ghi "Chưa đồng bộ được" hoặc có khung **"Chi tiết kỹ thuật"**, ghi lại dòng đó và xem phần 3.

| Ca | Kết quả mong đợi | Đạt | Không đạt |
|---|---|:-:|:-:|
| 1.1 Tạo tài khoản + bật đồng bộ | Trung tâm đồng bộ ghi "Đã đồng bộ", không có khung lỗi | [ ] | [ ] |
| 1.2 Firebase Console có không gian cá nhân | Console → Firestore → `workspaces` có đúng một tài liệu `p_…`, trong `members` có một thành viên vai trò `owner` | [ ] | [ ] |

---

## 2. Bảng ca kiểm

Sau mỗi ca, vào **Trung tâm đồng bộ → Đồng bộ ngay** nếu chưa tự gửi, và xem tài liệu ở Firebase Console (phần 3) khi ca yêu cầu.

| # | Việc làm | Kết quả mong đợi | Đạt | Không đạt |
|---|---|---|:-:|:-:|
| 2.0 | **Chưa bật đồng bộ**: dùng tài khoản mới, chọn "Để sau", tạo một ghi chú | Console **không** có `workspaces/p_…/notes` mới; Trung tâm đồng bộ ghi "Chưa bật đồng bộ" | [ ] | [ ] |
| 2.1 | **Ngoại tuyến rồi có mạng**: bật chế độ máy bay; tạo 1 ghi chú (tiêu đề "Thử 1"), 1 sự kiện, 1 việc; tắt chế độ máy bay | Trong lúc offline: Trung tâm đồng bộ ghi "Bạn đang ngoại tuyến" và số thay đổi chờ ≥ 3. Có mạng lại: tự gửi, ghi "Đã đồng bộ"; Console có đủ tài liệu ở `notes`, `events`, `tasks` | [ ] | [ ] |
| 2.2 | **Máy thứ hai kéo về**: đăng nhập cùng tài khoản trên máy 2 (bật đồng bộ) | Sau ít phút máy 2 có đủ ghi chú, sự kiện, việc của ca 2.1, nội dung đúng | [ ] | [ ] |
| 2.3 | **Hai máy sửa cùng ghi chú (xung đột)**: cả hai máy ngoại tuyến; máy 1 sửa dòng A của ghi chú "Thử 1", máy 2 sửa **cùng dòng** thành nội dung khác; bật mạng máy 1 rồi máy 2 | Máy 2 báo "1 xung đột" ở Trung tâm đồng bộ; mở ra thấy hai bản để chọn/gộp; chọn xong thì hai máy hội tụ về cùng nội dung, không mất chữ nào mà người dùng đã chọn giữ | [ ] | [ ] |
| 2.4 | **Sửa khác dòng** (không xung đột): hai máy sửa hai dòng khác nhau của một ghi chú | Tự gộp, không hỏi; cả hai thay đổi đều còn | [ ] | [ ] |
| 2.5 | **Xóa / khôi phục thùng rác**: xóa ghi chú "Thử 1" ở máy 1 (vào thùng rác), đồng bộ, rồi khôi phục | Máy 2 thấy ghi chú vào thùng rác rồi trở lại sau khi khôi phục | [ ] | [ ] |
| 2.6 | **Ghi chú khóa KHÔNG lên máy chủ**: tạo ghi chú tên "Bí mật" rồi khóa nó; đồng bộ | Console **không** có tài liệu có tiêu đề/nội dung "Bí mật" trong `notes` (tìm cả theo nội dung); máy 2 không thấy ghi chú này | [ ] | [ ] |
| 2.7 | **Ghi chú hằng ngày**: ở Lịch, mở một ngày → ô "Ghi chú hằng ngày" → Tạo ghi chú, gõ vài dòng; sang máy 2 mở đúng ngày đó | Console có tài liệu `notes/daily-YYYY-MM-DD` (mã theo ngày); máy 2 thấy cùng nội dung, mỗi ngày chỉ một ghi chú | [ ] | [ ] |
| 2.8 | **Chữ có emoji, tiếng Nhật, tiếng Việt có dấu**: tạo ghi chú tiêu đề `😀 Thử あいう ệ ữ` và nội dung nhiều dòng gồm emoji (😀👍), kana, chữ Hán (𠮷), dấu tiếng Việt; tạo thêm một việc và một sự kiện có tiêu đề tương tự; đồng bộ | Không có lỗi `permission-denied`; máy 2 và Console hiển thị đúng từng ký tự (không vỡ ô vuông, không mất emoji). Ghi chú: tên không gian cá nhân hiện là chữ mặc định của app, người dùng không tự nhập được nên giới hạn 80 ký tự của tên được kiểm bằng test tự động (PR #502), không cần kiểm tay | [ ] | [ ] |
| 2.9 | **Đăng xuất rồi tài khoản khác**: đăng xuất tài khoản 1 (Cài đặt → Đăng xuất; nếu còn thay đổi chưa gửi, đồng bộ trước); đăng nhập tài khoản thử thứ hai | Tài khoản 2 **không** thấy ghi chú/sự kiện/việc của tài khoản 1 (danh sách trống), kể cả sau khi đồng bộ | [ ] | [ ] |
| 2.10 | **Đăng nhập lại tài khoản 1** | Dữ liệu của tài khoản 1 trở lại đầy đủ (từ máy chủ) | [ ] | [ ] |
| 2.11 | **Xóa tài khoản** (tài khoản thử số 2): Cài đặt → Xóa tài khoản, làm đủ các bước xác minh/giữ nút | Tài khoản bị xóa, không đăng nhập lại được; Console không còn dữ liệu của không gian cá nhân đó (có thể mất vài phút) | [ ] | [ ] |

Ghi chú về dữ liệu tạo **trước khi đăng nhập** ("Dùng trên máy này"): hiện **không** chuyển sang tài khoản khi đăng nhập lần đầu (tài khoản mới thấy trống). Đây là hành vi đã biết và đang chờ quyết định, không phải lỗi cần báo ở đợt này.

## 2R. R3 — không gian chung với hai tài khoản thật

Làm **sau** khi chủ dự án đã deploy Rules R3 và đủ Functions (xem 2R.0). Cần hai tài khoản thử (gọi là **A** và **B**) trên hai máy hoặc đăng xuất/đăng nhập đổi qua lại. Test tự động tương ứng (Emulator, Functions và Rules thật) là `app/test/data/firebase/r3_journey_emulator_test.dart`; phần dưới là bản chạy tay trên `best-note-cfce7`.

**2R.0 Biết Functions đã deploy đủ 17 hàm.** Agent không deploy; chủ dự án chạy:
```bash
firebase functions:list --project best-note-cfce7
```
Phải thấy đủ **17** hàm, vùng `asia-east1`, thế hệ `v2`. 14 hàm kiểu `callable`: `createWorkspace`, `setMemberRole`, `removeMember`, `leaveWorkspace`, `createInvite`, `previewInvite`, `acceptInvite`, `revokeInvite`, `transferOwnership`, `scheduleDeleteWorkspace`, `undoDeleteWorkspace`, `syncMemberProfile`, `leaveAllWorkspaces`, `updateWorkspaceInfo`. 2 hàm chạy theo lịch (`scheduled`): `purgeWorkspace`, `purgeAudit`. 1 hàm chạy khi ghi chú đổi (Firestore `document.written`): `purgeNoteChildren`. Thiếu hàm `callable` nào thì ca liên quan báo lỗi "Chưa dùng được, thử lại sau"; thiếu ba hàm còn lại thì app không báo gì nhưng dữ liệu đã xóa không được dọn; ghi tên hàm thiếu vào báo lỗi. (Danh sách khớp `functions/src/index.ts`.)

| # | Việc làm | Kết quả mong đợi | Đạt | Không đạt |
|---|---|---|:-:|:-:|
| 2R.1 | **A tạo không gian chung** "Nhóm thử", viết ghi chú "Chung 1"; đồng bộ | Console có `workspaces/<mã>` với `memberCount` 1 và `members/<uid A>` vai chủ; ghi chú nằm dưới `notes` | [ ] | [ ] |
| 2R.2 | **A mời B**: Thành viên → Mời, vai Biên tập, tạo mã (hoặc liên kết `<scheme>://join/<mã>` nếu mở được); B vào Tham gia, nhập mã, xem trước rồi kéo để tham gia | B thấy tên không gian và vai đúng **trước** khi tham gia; sau khi tham gia, B có không gian "Nhóm thử" và ghi chú "Chung 1"; `memberCount` là 2 | [ ] | [ ] |
| 2R.3 | **Cùng sửa**: B sửa tiêu đề "Chung 1"; A tạo thêm "Chung 2"; đồng bộ cả hai | Mỗi bên thấy thay đổi của bên kia sau khi đồng bộ | [ ] | [ ] |
| 2R.4 | **Đổi vai thành Người xem**: A đổi vai B; B tạo ghi chú "Thử ghi" trong không gian chung rồi đồng bộ | Ghi của B bị từ chối (Trung tâm đồng bộ báo bị từ chối), ghi chú vẫn còn trên máy B để B quyết định; Console không có "Thử ghi" | [ ] | [ ] |
| 2R.5 | **Đuổi**: A đuổi B | Đồng bộ trên máy B: dữ liệu của "Nhóm thử" biến mất khỏi máy B, kèm thông báo; dữ liệu **cá nhân** của B còn nguyên; máy A không đổi | [ ] | [ ] |
| 2R.6 | **Chuyển quyền**: A mời lại B (vai Quản trị); chờ hơn 5 phút từ lúc A đăng nhập, rồi A chuyển quyền chủ cho B; app mở bảng "Xác minh lại để tiếp tục", A xác minh | Xác minh xong app chuyển luôn, không phải bấm lại, không bị đăng xuất; B là chủ, A là quản trị; A không còn nút xóa không gian | [ ] | [ ] |
| 2R.7 | **Hẹn xóa rồi hoàn tác**: B (chủ) hẹn xóa, gõ **sai** tên thì bị từ chối, gõ đúng thì được; A thấy "đang chờ xóa"; B hoàn tác trong hạn | Sau khi hoàn tác cả hai thấy không gian bình thường, `deleteAt` trong Console đã gỡ | [ ] | [ ] |
| 2R.8 | **Xóa tài khoản**: A xóa tài khoản (A chỉ còn là quản trị); thử cùng việc với B khi B còn làm chủ | A xóa được, B thấy A không còn trong thành viên; B còn là chủ thì app yêu cầu chuyển quyền hoặc hẹn xóa trước | [ ] | [ ] |

## 2M. Đưa dữ liệu dùng thử trên máy vào tài khoản (MIGRATION-DESIGN M4)

Test tự động tương ứng (Firestore Emulator, Rules thật): `app/test/data/firebase/local_migration_journey_emulator_test.dart`. Bản chạy tay trên `best-note-cfce7`, dùng một tài khoản thử mới (**A**) và một tài khoản thử khác (**B**).

| # | Việc làm | Kết quả mong đợi | Đạt | Không đạt |
|---|---|---|:-:|:-:|
| 2M.1 | **Chuẩn bị**: cài app mới, chọn "Dùng trên máy này", tạo vài ghi chú (có thư mục, thẻ, một ghi chú **khóa**, một ghi chú đã xóa vào thùng rác), một sự kiện, một việc | Mọi thứ hiện bình thường, chưa có gì lên Console | [ ] | [ ] |
| 2M.2 | **Đăng nhập A lần đầu** | Hộp hỏi "Đưa dữ liệu trên máy này vào tài khoản?" nêu đúng số ghi chú (không tính thùng rác), việc, sự kiện | [ ] | [ ] |
| 2M.3 | **Ngắt giữa chừng**: bấm "Đưa vào", ngay khi đang chạy bật chế độ máy bay hoặc đóng hẳn app; mở lại, có mạng, chọn tiếp tục | Chạy tiếp được, không có ghi chú/việc/sự kiện nào bị nhân đôi; Console đếm đúng từng loại | [ ] | [ ] |
| 2M.4 | **Kiểm Console** | Có thư mục, thẻ, ghi chú, sự kiện, việc; **không** có ghi chú khóa, **không** có ghi chú trong thùng rác; ghi chú khóa vẫn mở được trên máy này | [ ] | [ ] |
| 2M.5 | **Máy thứ hai** đăng nhập A | Thấy đủ dữ liệu vừa đưa (trừ ghi chú khóa) | [ ] | [ ] |
| 2M.6 | **Hoàn tác** (Cài đặt → Dữ liệu trên máy này → Hoàn tác, trong 7 ngày): trước đó sửa nội dung một ghi chú đã đưa | Bản chưa sửa biến mất khỏi tài khoản và máy 2; bản đã sửa còn; dữ liệu trên máy (chế độ dùng thử) không đổi. Đã biết: ghi chú **có gắn thẻ** có thể bị giữ lại dù chưa sửa | [ ] | [ ] |
| 2M.7 | **Tài khoản khác**: đăng xuất A, đăng nhập B trên cùng máy | Không hỏi đưa dữ liệu (dữ liệu trên máy có thể của người khác); B không thấy gì của A | [ ] | [ ] |

---

## 3. Xem dữ liệu trong Firebase Console và dấu hiệu lỗi thường gặp

**Xem tài liệu**: Console → dự án `best-note-cfce7` → **Firestore Database** → **Data**. Đường dẫn: `workspaces` → `p_<mã tài khoản>` → các nhóm `notes`, `events`, `tasks`, `tags`, `templates`, `eventNotes`, `members`. Mỗi ghi chú có `title`, `revision`, `updatedAt`, `blocks`. Chỉ xem, **đừng sửa hay xóa tay** (làm lệch revision).

**Lỗi thường gặp**

| Dấu hiệu | Nguyên nhân thường gặp | Cách xử |
|---|---|---|
| Trung tâm đồng bộ ghi "Chưa đồng bộ được", Chi tiết kỹ thuật có `DocPermissionDenied` / `permission-denied` | **Rules chưa deploy** (hoặc deploy bản cũ) | Làm lại phần 0, kiểm Console → Rules có dòng `allow get ... personalWid` |
| "Máy chủ chưa cho phép đồng bộ (cấu hình phía máy chủ chưa sẵn sàng)" | Giống trên | Giống trên |
| "Firebase chưa khởi tạo được…", "Chưa có tài khoản thật" | Thiếu cấu hình Firebase trong bản chạy (tệp `google-services.json`/`GoogleService-Info.plist` hoặc `firebase_options_*`) hoặc chạy chế độ dữ liệu giả | Chạy đúng lệnh ở phần "Chuẩn bị chung"; xem Chi tiết kỹ thuật |
| "Bạn đang ngoại tuyến" dù có mạng | Simulator mất mạng, hoặc chọn "Chỉ đồng bộ qua Wi-Fi" trên mạng di động | Cài đặt → Đồng bộ: kiểm "Chỉ đồng bộ qua Wi-Fi" và "Tạm dừng" |
| Lỗi `resource-exhausted` / `quota` / "đã vượt hạn mức" | **Hạn mức Spark** (mỗi ngày khoảng 50.000 lần đọc, 20.000 lần ghi) đã hết | Chờ sang ngày mới (hạn mức đặt lại), không nâng Blaze khi chưa có quyết định |
| Đăng nhập báo "Mật khẩu quá yếu" / "email đã tồn tại" | Dữ liệu nhập | Đặt mật khẩu ≥ 6 ký tự; dùng email khác |
| Mất dữ liệu sau đăng xuất | Đăng xuất khi còn thay đổi chưa gửi | Luôn đồng bộ xong ("Đã đồng bộ") trước khi đăng xuất |

---

## 4. Mẫu báo lỗi (dán vào GitHub issue)

Không ghi email, uid, mật khẩu, tên khách hàng thật. Có thể chụp màn hình nhưng che các thông tin đó.

```
**Ca kiểm**: (ví dụ 2.3)
**Thiết bị**: iOS Simulator iPhone 17 Pro / iPhone thật, iOS (số bản)
**Bản app**: dev, nhánh/commit (nếu biết)
**Rules đã deploy lúc (giờ)**: ...
**Việc đã làm** (từng bước):
1. ...
2. ...
**Kết quả mong đợi**: ...
**Kết quả thực tế**: ...
**Trung tâm đồng bộ ghi**: (chép dòng đầu, ví dụ "Chưa đồng bộ được")
**Chi tiết kỹ thuật** (nếu có khung này): (chép nguyên dòng; mã dài đã được app tự thay bằng …)
**Ảnh chụp**: (đã che email/mã)
**Mức độ**: Chặn việc dùng / Làm phiền / Nhỏ
```

---

## Tổng kết

| Phần | Số ca | Đạt | Không đạt |
|---|:-:|:-:|:-:|
| 0 Deploy Rules | 1 | | |
| 1 Đăng nhập và bật đồng bộ | 2 | | |
| 2 Bảng ca kiểm | 12 | | |
| 2R R3: không gian chung | 8 | | |
| 2M Đưa dữ liệu dùng thử | 7 | | |

Ngày kiểm: ____ · Người kiểm: ____ · Thiết bị: ____

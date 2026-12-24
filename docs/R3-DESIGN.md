# Thiết kế R3: không gian chung nhiều người (Q171)

> Chỉ tài liệu, **không có mã**. Nhánh `docs/r3-design` · 2026-12-23. Nối tiếp `docs/SYNC-DESIGN.md` (R2 = không gian cá nhân, Spark). R3 = không gian chia sẻ + vai trò + mời, **trên Blaze** (chủ dự án chốt 20/12/2026; agent không nâng gói, không deploy: chủ dự án làm ở Console và CLI). Cuối tài liệu có bảng **"Cần chủ dự án quyết"** (mục 10).

## 1. Phạm vi và nguyên tắc

**Trong R3:** tạo không gian chung; vai trò `owner/admin/editor/commenter/viewer`; mời qua liên kết/mã; tham gia; đổi vai trò; chuyển quyền owner; rời; đuổi; xóa không gian chung (đặt hạn hoàn tác); đồng bộ nhiều không gian trong app.
**Ngoài R3:** Yjs/soạn thảo đồng thời (R4), thông báo đẩy (R5), liên kết công khai/thanh toán (R5, R6), tệp đính kèm (Storage, quyết riêng).

Nguyên tắc (giữ từ R2):
1. **`p_<uid>` giữ nguyên, không di cư.** Không gian cá nhân vẫn do client tự tạo theo Rules hiện hành; R3 chỉ **thêm** không gian chung. Không đụng dữ liệu đã đồng bộ.
2. **Mọi thay đổi quyền chỉ qua Cloud Functions** (Admin SDK bỏ qua Rules). Client không bao giờ ghi `members/` hay `invites/` của không gian chung. Rules vẫn là chốt chặn đọc/ghi dữ liệu theo vai trò.
3. **Chốt chặn nằm ở máy chủ**, không ở giao diện: ẩn nút chỉ là tiện ích.
4. Dữ liệu của người dùng không bao giờ lên máy chủ khi chưa đăng nhập thật/đồng ý (SYNC-DESIGN §6); ghi chú khóa vẫn không đồng bộ ở không gian chung.

## 2. Hiện trạng đã kiểm (đọc mã)

| Thành phần | Hiện trạng |
|---|---|
| Callable | `functions/src/workspace.ts`: chỉ `createWorkspace` (đặt owner), **chưa deploy**; vùng `asia-southeast1` trong `index.ts` (Q172 đổi về `asia-east1`). Chưa có kiểm giới hạn số không gian của một người, chưa có `kind` |
| Rules `workspaces/{wid}` | Không gian `p_<uid>`: client tự tạo/đổi tên/xóa (khi xóa tài khoản). Không gian khác: `update/delete: if false` (chỉ Functions); `read` cho thành viên |
| Rules `members` | `read` thành viên; `create` chỉ owner của `p_<uid>`; `update: false`; `delete` chỉ khi xóa tài khoản. **Không gian chung: mọi ghi đều chỉ Functions (đã đúng)** |
| Rules `invites` | `read, write: false` (`permissions.json` ô `invites` = none hết). **Hệ quả: client không liệt kê được lời mời để thu hồi** |
| Dữ liệu (`notes/events/tasks/...`) | Rules theo `role(wid)` bằng `get()` vào `members/{uid}`: **đuổi thành viên có hiệu lực ngay ở lần ghi/đọc kế tiếp** (không cần đợi token hết hạn) |
| App: cổng từ xa | `FirestoreRemoteGateway.workspaceId` = `personalWorkspaceId(uid)` **cứng**; bảng Drift **không có cột không gian** (`tables.dart`). **Đồng bộ đa không gian cần đổi lược đồ DB** (mục 6) |
| App: giao diện | Đã có màn: tạo, tham gia (`/join/<token>`), mời bằng liên kết (`InviteLinkPage`: vai trò viewer/commenter/editor, hạn 1/7/30 ngày, băm token SHA-256, chỉ hiện một lần), thành viên, vai trò, chuyển quyền, rời, xóa, giới hạn gói. Hiện chạy trên **bản giả**; chưa nối Functions |
| Mã tham gia | Token ≥ `secureCodeLength` ký tự; kho chỉ giữ **băm** (`share_links.dart`) |

## 3. Mô hình dữ liệu (thêm, không đổi cái có)

```
workspaces/{wid}                 # wid = id tự sinh; không bắt đầu bằng "p_"
  name, ownerUid, plan:'free'|'pro'.., kind:'shared', createdAt,
  memberCount (int, Functions cập nhật), deletionRequestedAt?, deleteAt?
  members/{uid}   role, joinedAt, invitedBy?, joinedVia?:'link'|'owner'
  invites/{inviteId}   tokenHash, role (viewer|commenter|editor), createdBy, createdAt,
                       expiresAt, maxUses?, uses, revokedAt?, lastUsedAt?
users/{uid}/memberships/{wid}    # chỉ mục ngược: wid, role, joinedAt (Functions ghi, chủ đọc)
```

- `kind` chia `personal` và `shared`. Không gian chung **không có** cờ `p_`; Rules cá nhân hiện hành không áp dụng (vì `wid == personalWid(uid)`).
- **`users/{uid}/memberships/{wid}`**: để liệt kê "các không gian của tôi" không phải truy vấn nhóm `collectionGroup('members')` (cần chỉ mục + Rules phức tạp). Chủ `read`; ghi chỉ Functions. Nguồn sự thật vẫn là `members/{uid}`; chỉ mục sai lệch thì Function đối chiếu lại (hàm `reconcileMembership`, tùy chọn, mục 5).
- `memberCount` giữ trong tài liệu không gian để kiểm giới hạn gói trong **cùng giao dịch** với thêm thành viên (không đếm lại bằng truy vấn).
- Token mời **không** lưu: chỉ lưu `tokenHash` (SHA-256). Id lời mời = 16 ký tự đầu của băm (tra theo băm, không quét).

## 4. Vai trò (nguồn duy nhất: `firebase/permissions.json`)

| Khả năng | owner | admin | editor | commenter | viewer |
|---|:-:|:-:|:-:|:-:|:-:|
| Đọc dữ liệu | ✓ | ✓ | ✓ | ✓ | ✓ |
| Bình luận | ✓ | ✓ | ✓ | ✓ | |
| Sửa nội dung | ✓ | ✓ | ✓ | | |
| Mời (editor/commenter/viewer) | ✓ | ✓ | | | |
| Đổi vai trò, đuổi (trừ owner; admin chỉ tác động vai thấp hơn admin) | ✓ | ✓* | | | |
| Đổi tên/màu không gian | ✓ | ✓ | | | |
| Chuyển quyền owner, xóa không gian, đổi gói | ✓ | | | | |

*admin **không** tác động admin khác hay owner, **không** tạo admin (chặn leo quyền; chỉ owner đặt admin).
Quy tắc bất biến (Functions kiểm, có test): luôn có **đúng một owner**; owner không rời được khi còn thành viên khác (phải chuyển quyền trước, `ownerMustTransfer`); thành viên cuối cùng rời = đề nghị xóa; không ai tự nâng vai của mình; liên kết mời **không bao giờ** cấp admin/owner (khớp `inviteLinkRoles`).

## 5. Danh sách Cloud Functions (v2 callable, vùng `asia-east1`)

Mọi hàm: bắt buộc `request.auth`; kiểm vai trò **bằng đọc `members/{uid}` trong giao dịch**, không tin dữ liệu từ client; trả mã lỗi chuẩn (`unauthenticated`, `permission-denied`, `failed-precondition`, `resource-exhausted`, `not-found`, `invalid-argument`); ghi nhật ký kiểm toán (mục 7).

| Hàm | Ai gọi được | Việc làm (một giao dịch/batch) | Kiểm |
|---|---|---|---|
| `createWorkspace` (có) | người đã đăng nhập | tạo `workspaces/{id}` `kind:'shared'`, `members/{uid}` owner, `memberships` | tên 1–80 (UTF-16, như Rules cá nhân); **giới hạn số không gian chủ sở hữu theo gói** (đếm `memberships` role owner) |
| `createInvite` | owner, admin | tạo `invites/{id}` từ `tokenHash` do client sinh token và băm (hoặc Function sinh token, trả **một lần**) | vai ∈ {viewer, commenter, editor}; hạn ≤ 30 ngày; `maxUses` ≤ 100; **tối đa N lời mời còn hiệu lực/không gian**; tần suất tạo |
| `previewInvite` | bất kỳ đã đăng nhập | trả tên không gian, vai, tên người mời (không lộ danh sách thành viên) khi token hợp lệ | **không lộ gì khi token sai** (cùng một thông báo cho sai/hết hạn/thu hồi); giới hạn tần suất theo uid |
| `acceptInvite` | đã đăng nhập | kiểm băm, hạn, lượt, thu hồi; thêm `members/{uid}`; `uses+1`; `memberCount+1`; `memberships` | **idempotent** (đã là thành viên thì trả thành công, không nâng/hạ vai); giới hạn thành viên theo gói; không cho người đang có vai cao hơn bị hạ |
| `revokeInvite` | owner, admin | đặt `revokedAt` | — |
| `listInvites` | owner, admin | trả danh sách (không có token) | hoặc mở `read` Rules cho `canAdmin` (khuyến nghị, mục 6.2) |
| `setMemberRole` | owner (đặt admin); admin (chỉ editor/commenter/viewer cho người thấp hơn) | cập nhật `members/{target}.role`, `memberships` | bất biến mục 4 |
| `removeMember` | owner, admin (theo thứ bậc) | xóa `members/{target}`, `memberships`, `memberCount-1` | không xóa owner; không tự xóa mình (dùng `leaveWorkspace`) |
| `leaveWorkspace` | thành viên | như trên cho chính mình | owner phải chuyển quyền trước |
| `transferOwnership` | owner | giao dịch: owner cũ → admin, người nhận → owner, `ownerUid` đổi | người nhận phải là thành viên; cần **xác nhận lại đăng nhập gần đây** (`auth_time` ≤ 5 phút) |
| `scheduleDeleteWorkspace` / `undoDeleteWorkspace` | owner | đặt/xóa `deletionRequestedAt`, `deleteAt` (hạn hoàn tác 14 ngày); chặn ghi khi đang chờ xóa | nhập đúng tên (như màn hiện có, `nameMismatch`) |
| `purgeWorkspace` (lịch, hằng ngày) | hệ thống | xóa dữ liệu không gian đã quá hạn (phân lô 500, như `accountDelete.batchSize`) | chỉ khi `deleteAt` đã qua |
| `reconcileMemberships` (lịch, tùy chọn) | hệ thống | đối chiếu `memberships` ↔ `members` | giai đoạn sau |

Số lượng ~9 hàm gọi theo yêu cầu + 1–2 hàm lịch. Mỗi hàm một tệp, có test đơn vị với giả lập Firestore/Emulator.

## 6. Thay đổi Security Rules

### 6.1 Không đổi (đã đúng cho không gian chung)
`workspaces/{wid}` không phải `p_<uid>`: `update/delete: false`; `members` `update: false`, `delete` chỉ khi xóa tài khoản của chính mình; dữ liệu theo `role(wid)`.

### 6.2 Đề xuất đổi (nhỏ, kèm test Node và cập nhật `permissions.json`)
1. **`invites`: `read` cho `canAdmin`** (admin/owner xem danh sách; tài liệu chỉ có băm, không có token) thay vì chặn hết, để màn "Liên kết đang dùng" đọc trực tiếp (tiết kiệm lần gọi Function); **ghi vẫn `false`**. Cập nhật ô `invites` trong `permissions.json` (`get/list: canAdmin`).
2. **`users/{uid}/memberships/{wid}`: `read` cho chính chủ, ghi `false`.**
3. **Chặn ghi khi đang chờ xóa** (Q182, Tech Lead quyết 24/12/2026, thay khuyến nghị cũ là không làm trong Rules): Rules từ chối mọi thao tác ghi dữ liệu con khi không gian chung có `deleteAt`; đọc giữ nguyên. Lý do: dữ liệu ghi trong thời gian chờ sẽ bị `purgeWorkspace` xóa, người dùng mất mà không biết. Chi phí: thêm **một** lượt đọc tài liệu cho mỗi lần ghi vào không gian chung; `p_<uid>` không tốn thêm. Muốn bỏ thì gỡ `notPendingDelete` khỏi `firestore.rules`. Storage làm cùng lát đính kèm.
4. **`members` `read`**: giữ cho mọi thành viên (cần để hiện tên và vai). Không thêm trường nhạy cảm vào `members` (email, số điện thoại). Hồ sơ hiển thị (`users/{uid}`) chỉ đọc được bởi chính chủ nên **tên hiển thị/ảnh của thành viên** cần đặt vào `members/{uid}` do Functions ghi khi tham gia/đổi tên (`displayName`, `photoUrl`; **không email**). Cần chủ dự án duyệt trường này (mục 10, câu 7).
5. `p_<uid>` **không đổi**.

Mỗi thay đổi Rules **phải deploy lại bởi chủ dự án** (lệnh trong `firebase/README.md`); PR ghi rõ.

### 6.3 Đổi lược đồ ứng dụng (điều kiện của đồng bộ đa không gian)
Hiện bảng Drift không có cột không gian và cổng cố định `p_<uid>`. Hai cách:
- **(a) Thêm cột `workspace_id` vào bảng đồng bộ** (ghi chú, khối, sự kiện, việc, thẻ, mẫu, thư mục, liên kết); outbox/con trỏ/trì hoãn theo `(workspace_id, ...)`. Một DB mỗi tài khoản. Cần migration (Drift v15) và mọi truy vấn lọc theo không gian đang chọn.
- **(b) Một tệp DB mỗi cặp (uid, wid)**: cô lập mạnh hơn, đơn giản về truy vấn; tốn mở nhiều DB, tìm kiếm toàn cục khó hơn.
**Khuyến nghị (a)** vì app đã có khái niệm "không gian đang chọn" và tìm kiếm/lịch gộp; migration đặt `workspace_id = 'p_<uid>'` cho mọi hàng hiện có (không đổi hành vi R2). Đây là **lát lớn nhất** (L2 ở mục 8), cần test migration riêng.

## 7. Bảo mật, lạm dụng và kiểm toán

| Rủi ro | Giảm thiểu |
|---|---|
| **Leo quyền** (admin tự thành owner; liên kết mời cấp admin) | Bất biến mục 4 ở Function trong giao dịch; vai trong lời mời giới hạn viewer/commenter/editor ở **Rules lẫn Function**; test "mọi vai × mọi hàm" bảng ma trận |
| **Dò token mời** | Token ≥ 128 bit ngẫu nhiên; chỉ lưu băm; `previewInvite` không phân biệt lý do lỗi; giới hạn tần suất theo uid (bộ đếm trong `users/{uid}/limits`) |
| **Lạm dụng mời** (tạo hàng nghìn lời mời, spam thành viên) | Tối đa số lời mời còn hiệu lực/không gian, `maxUses`, hạn ≤ 30 ngày, giới hạn thành viên theo gói, thu hồi một chạm |
| **Chạy đua** (hai người dùng chung token `maxUses=1`; hai lần chuyển quyền) | Mọi hàm dùng **giao dịch Firestore** có kiểm lại điều kiện bên trong; test đồng thời |
| **Người bị đuổi còn dữ liệu trên máy** | Sau khi mất quyền, app nhận `permission-denied`/`removed`, hiện "Bạn đã không còn trong không gian", **xóa dữ liệu không gian đó khỏi DB máy** (đã có `wipeLocal` ở màn rời) |
| **Chi phí do vòng lặp/Function bị gọi dồn** | `maxInstances` (đã 10), hạn mức ngân sách có cảnh báo (mục 9), kiểm tần suất |
| **App Check** | Bật cho callable khi phát hành rộng (chủ dự án cấu hình Console, SYNC-DESIGN §7.9); trước đó dựa vào Auth + giới hạn tần suất |
| **Lộ dữ liệu cá nhân** | Không email/số điện thoại trong tài liệu không gian; thông báo mời không nêu tên không gian (đã có `messageLeaks`); nhật ký không chứa token |
| **Kiểm toán** | Mỗi hàm ghi `workspaces/{wid}/audit/{id}` (`actor`, `action`, `target`, `at`, không nội dung); Rules `read` cho owner/admin, ghi `false`; giữ 90 ngày (hàm lịch dọn) |

## 8. Lát PR (nhỏ, có phụ thuộc, test Emulator chạy Functions + Rules cùng nhau)

Mỗi lát ≤ ~400 dòng đổi chính; có test đi kèm (`test:` trước `feat:`). Cột "Chủ dự án" là việc **chỉ chủ dự án làm** (agent không deploy).

| Lát | Nhánh gợi ý | Nội dung | Phụ thuộc | Chủ dự án |
|---|---|---|---|---|
| F0 | `chore/functions-region-asia-east1` (Q172) | Vùng `asia-east1`, `BLAZE-SETUP.md` | — | Nâng Blaze, đặt cảnh báo ngân sách, deploy |
| F1 | `feat/functions-emulator-harness` | Bộ test Emulator **Functions + Firestore + Rules** cùng chạy (job CI mới `functions-emulator`), tiện ích tạo người dùng/giả lập `request.auth` | F0 | — |
| F2 | `feat/functions-workspace-core` | Cập nhật `createWorkspace` (kind, giới hạn gói, `memberships`, `memberCount`); `setMemberRole`, `removeMember`, `leaveWorkspace`; bất biến mục 4; test ma trận vai × hàm | F1 | deploy Functions |
| F3 | `feat/functions-invites` | `createInvite`, `previewInvite`, `acceptInvite`, `revokeInvite`; giới hạn tần suất; test đồng thời, hết hạn/thu hồi/hết lượt, idempotent | F2 | deploy |
| F4 | `feat/functions-ownership-delete` | `transferOwnership`, `scheduleDeleteWorkspace`, `undoDeleteWorkspace`, `purgeWorkspace` (lịch); kiểm đăng nhập gần đây | F2 | deploy |
| R1 | `feat/rules-r3` | Thay đổi Rules mục 6.2 + `permissions.json` + test Node | F2 | **deploy Rules** |
| A1 | `feat/app-workspace-id-schema` | Migration Drift v15 (`workspace_id`), outbox/con trỏ theo không gian, mọi truy vấn lọc theo không gian; **không đổi hành vi** (chỉ `p_<uid>`) | — (song song được với F*) | — |
| A2 | `feat/app-multi-workspace-sync` | Cổng và `SyncCoordinator` theo danh sách không gian (từ `memberships`); chuyển không gian đang chọn; xử lý mất quyền (xóa dữ liệu máy) | A1, R1 | — |
| A3 | `feat/app-workspace-real-admin` | Nối `WorkspaceAdminRepository` thật qua callable (tạo, đổi vai, đuổi, rời, chuyển quyền, xóa/hoàn tác) | F2, F4, A2 | — |
| A4 | `feat/app-invite-real` | Nối `InviteLinkPage`/`JoinPage`/liên kết sâu `/join/<token>` với `createInvite/previewInvite/acceptInvite` | F3, A2 | cấu hình liên kết sâu (iOS/Android) |
| T1 | `test/r3-journey` | Hành trình Emulator hai người dùng: tạo → mời → tham gia → sửa chung → đổi vai → đuổi → dữ liệu máy bị xóa; cập nhật `docs/qa/REAL-SYNC-CHECKLIST.md` cho R3 | A4 | thử thật trên `best-note-cfce7` |

Thứ tự đề xuất: F0 → F1 → (F2 ‖ A1) → (F3 ‖ F4 ‖ R1) → A2 → (A3 ‖ A4) → T1. Số PR ≈ 11.

**Nghiệm thu từng lát:** CI xanh (analyze, test, rules, emulator, functions); ma trận vai × hàm đủ (mỗi cặp có test cho phép/từ chối); không có `firebase deploy` trong PR; chủ dự án xác nhận bằng checklist QA sau mỗi lần deploy.

## 9. Số liệu và chi phí dự kiến (Blaze; ước lượng để lập kế hoạch, **chưa đo**)

Giả định một nhóm 10 người, mỗi người 100 lần ghi/ngày và 1.000 lần đọc/ngày (đồng bộ + kéo):
- Firestore: 10 × (100 ghi + 1.000 đọc) = 1.000 ghi + 10.000 đọc/ngày, nằm **trong hạn mức miễn phí hằng ngày** của Firestore (20.000 ghi, 50.000 đọc). Lưu ý: hạn mức tính **theo project**; nhiều nhóm sẽ vượt.
- Mỗi lần ghi/đọc qua Rules có `get(members)` tính thêm 1 lần đọc (Rules `isMember` + `role`: tối đa 2 lần/thao tác). **Nhân đôi lượng đọc** khi ước tính; đây là lý do giữ ma trận quyền gọn, và nên cân nhắc ghi vai trò vào custom claims nếu chi phí đọc trở thành vấn đề (đổi lớn, chưa làm).
- Functions: vài chục lời gọi/ngày/nhóm; Blaze có hạn mức miễn phí hằng tháng (2 triệu lời gọi); đủ cho giai đoạn đầu. **Bắt buộc gắn thẻ thanh toán.**
- Khi vượt miễn phí: đơn giá theo bảng giá hiện hành của Google (chủ dự án xem ở Console); **phải đặt cảnh báo ngân sách trước khi deploy Functions** (cảnh báo, không tự chặn chi tiêu, SYNC-DESIGN §7.2).
Đo thật sau lát T1 (Console → Usage) rồi cập nhật bảng này.

## 10. Cần chủ dự án quyết

| # | Câu hỏi | Khuyến nghị | Hệ quả nếu khác |
|---|---|---|---|
| 1 | **Ngân sách cảnh báo Blaze** (mốc USD/tháng; ví dụ 10, 25, 50% ngưỡng) | Đặt cảnh báo **thấp** lúc đầu (ví dụ 5 USD) và nâng dần; chỉ cảnh báo, không chặn | Không đặt: chi phí bất ngờ nếu có lỗi lặp hoặc lạm dụng |
| 2 | **Giới hạn số thành viên theo gói** (free/pro) | free: tối đa **5** thành viên/không gian, **3** không gian do mình làm chủ; pro: số lớn hơn. Số cụ thể do chủ dự án chọn; hằng số nằm một chỗ (Function + hằng Dart + `permissions.json`) | Không giới hạn: dễ lạm dụng hạn mức; giới hạn quá thấp: người dùng chạm trần sớm |
| 3 | **Mời người chưa có tài khoản** | Liên kết mời mở app/đăng nhập rồi tự tham gia (`/join/<token>`), **không** mời qua email ở R3 (tránh lưu email, cần dịch vụ gửi thư) | Mời theo email: cần lưu email (quyền riêng tư), dịch vụ gửi thư, chống thư rác |
| 4 | **Hạn liên kết mời mặc định** | 7 ngày, tối đa 30, `maxUses` mặc định 1 cho vai editor | Hạn dài/không giới hạn: rủi ro liên kết bị chuyển tiếp |
| 5 | **Admin có được mời không?** | Có (editor/commenter/viewer); **chỉ owner đặt admin** | Admin đặt admin: leo quyền dây chuyền |
| 6 | **Hạn hoàn tác khi xóa không gian** | 14 ngày | Ngắn hơn: giảm lưu trữ nhưng dễ xóa nhầm không cứu được |
| 7 | **Tên hiển thị/ảnh thành viên** lưu trong `members` (do Functions ghi, không email) | Đồng ý (cần để hiện "ai làm gì") | Không lưu: thành viên chỉ thấy mã; hoặc phải mở `users/{uid}` cho nhau (lộ nhiều hơn) |
| 8 | **Kiểm toán** (nhật ký 90 ngày) | Bật, chỉ owner/admin đọc | Không có: khó điều tra "ai đuổi ai/ai đổi vai" |
| 9 | **Đổi lược đồ app (cột `workspace_id`)** | Cách (a), một DB mỗi tài khoản | Cách (b): cô lập mạnh hơn nhưng tìm kiếm/lịch gộp khó |
| 10 | **App Check** cho callable | Bật trước khi phát hành rộng (chủ dự án cấu hình) | Không bật: lạm dụng Functions qua khóa API công khai |

## Quyết định của chủ dự án (24/12/2026)

Chủ dự án chốt **cả 10 câu ở mục 10 theo cột "Khuyến nghị"**: cảnh báo ngân sách thấp (ví dụ 5 USD, chỉ cảnh báo, không chặn); free tối đa 5 thành viên và 3 không gian do mình làm chủ (hằng số một chỗ); mời bằng liên kết `/join/<token>`, không mời qua email; liên kết hạn 7 ngày (tối đa 30), `maxUses` mặc định 1 cho editor; admin được mời nhưng chỉ owner đặt admin; hoàn tác xóa không gian 14 ngày; lưu tên hiển thị/ảnh trong `members`; bật kiểm toán 90 ngày (chỉ owner/admin đọc); lược đồ cách (a), một DB mỗi tài khoản; App Check bật trước khi phát hành rộng (chủ dự án cấu hình). Chủ dự án quyết nâng Blaze và đang tự thực hiện theo `firebase/BLAZE-SETUP.md`; agent không nâng gói, không deploy. Mã R3 (F2 trở đi) được phép làm sau khi chủ dự án xác nhận đã nâng Blaze và đặt cảnh báo ngân sách; F1 (Q173) và A1 không cần Blaze nên làm ngay.

## 11. Ngoài phạm vi (để khỏi quên)
Yjs (R4); FCM, liên kết công khai (R5); thanh toán và nâng gói thật (R6); đồng bộ tệp đính kèm; di chuyển dữ liệu từ `p_<uid>` sang không gian chung (người dùng tự sao chép ghi chú, tính năng riêng); mời theo email; SSO/tổ chức.

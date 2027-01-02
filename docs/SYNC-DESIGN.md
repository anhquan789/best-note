# Thiết kế đồng bộ: một người dùng, nhiều máy (R2)

> Tài liệu thiết kế, **chưa có mã**. Lát L3a của ticket `docs/tickets/LOGIC-FIRST.md` (= Q154). Ngày: 2026-12-15.
> Căn cứ đã đọc: `app/lib/data/db/outbox_op.dart`, `app/lib/data/sync/*` (`remote_gateway.dart`, `sync_engine.dart`, `three_way_merge.dart`, `payloads.dart`), các `Drift*Repository` (nơi ghi outbox), `firebase/firestore.rules`, `firebase/permissions.json`, `functions/src`, `docs/ARCHITECTURE.md` §4–§7, `docs/REALITY-CHECK.md`, `docs/features/firebase-config/README.md`.
> Phạm vi: R2 = **một người, nhiều máy**, không có người thứ hai, không soạn chung (Yjs), không mời. Mọi mốc sau (R3+) được ghi chú nhưng không thiết kế ở đây.
> Điểm dừng: mục 7 "Cần chủ dự án quyết". **Không viết mã L3b trước khi chủ dự án trả lời.**

## 0. Tóm tắt (đọc mục này trước)

1. App đã **ghi sẵn** hàng đợi (outbox) cho mọi thao tác, và đã có `SyncEngine` + cổng `RemoteGateway` + gộp ba bên. Thiếu đúng một mảnh: **`FirestoreRemoteGateway`** (đẩy) và **bộ kéo về** (pull). Hai thứ này, cộng một bước tạo không gian cá nhân, là toàn bộ R2.
2. **Khuyến nghị: Phương án B** (nới Rules để client tự tạo đúng một không gian cá nhân có id cố định `p_<uid>`) cho R2, vì chủ dự án đang ở Spark và không muốn nạp trước; Phương án A (Blaze + `createWorkspace`) để dành cho R3 (mời người khác thì bắt buộc cần Functions). B an toàn nếu id không gian gắn với `uid` và Rules chặn mọi cách đổi chủ/gói (mục 2).
3. Chống ghi đè giữa hai máy bằng **so sánh-và-đặt có Rules kiểm tra**: `revision` mới phải đúng bằng `revision` cũ + 1. Idempotent theo `opId` bằng mảng `opIds` (20 mã gần nhất) nằm ngay trong tài liệu, không cần tài liệu phụ.
4. Kéo về bằng **con trỏ `updatedAt` (giờ máy chủ)** theo từng bộ sưu tập, phân trang 200, sau đó mở listener chỉ nhận phần thay đổi. Xóa bằng **tombstone** (không xóa cứng) để máy ngoại tuyến lâu vẫn biết.
5. Tệp đính kèm **hoãn** (Cloud Storage cần Blaze cho bucket mới; xác minh trên Console). Ghi chú khóa: **không đồng bộ** ở các lát đầu (mục 4).
6. 9 lát PR nhỏ (mục 6), mỗi lát có test hợp đồng chạy chung giữa bản giả và bản Firestore trên Emulator.

## 1. Ánh xạ outbox → Firestore

### 1.1 Hàng đợi hiện có
`OutboxOp` (`outbox_op.dart`): `opId` (UUID máy khách, khóa idempotent), `entity`, `entityId`, `kind` (`create|update|delete`), `payload` (JSON), `baseRevision` (số revision người dùng đã thấy; **`< 0` nghĩa là thực thể không có revision, người ghi sau thắng**), `baseDoc` (bản gốc chung của ghi chú để gộp ba bên), `seq` (thứ tự tăng dần), `status` (`pending|conflict|rejected`). `SyncEngine.syncOnce` đi theo `seq`, gọi `gateway.push(op)` và xử lý `PushOk | PushConflict | PushRejected | RemoteUnavailable` (lùi dần 5 giây → 15 phút, có nhiễu). Điều đó đã đủ; thiết kế này **không đổi hợp đồng** của `RemoteGateway`.

Revision có trong Drift: `NoteRows`, `EventRows`, `TaskRows` (`revision`, mặc định 0). Thư mục, thẻ, mẫu, liên kết sự kiện–ghi chú, tệp đính kèm, thành viên: không có revision (`baseRevision = -1`).

### 1.2 Bảng ánh xạ

Tiền tố: `workspaces/{wid}/` với `wid = p_<uid>` (mục 2). "Doc" là một tài liệu Firestore.

| `entity` | `kind` | Đường dẫn Firestore | Trường / cách áp dụng | Revision |
|---|---|---|---|---|
| `note` | create | `notes/{id}` | `documentPayload`: `title`, `folderId`, `blocks[]` (mảng khối, định dạng `blocksV1`); thêm `revision=0`, `updatedAt`=serverTimestamp, `updatedBy`=uid, `opIds=[opId]`, `trashedAt=null` | CAS |
| `note` | update | `notes/{id}` | gộp trường có trong payload: nội dung (`title/folderId/blocks`) **hoặc** thuộc tính (`tagIds`, `colorIndex`, `icon`, `pinned`, `deletedAt`→`trashedAt`); `revision+1` | CAS theo `baseRevision` |
| `note` | update, payload `{deletedAt: …}` | `notes/{id}.trashedAt` | xóa mềm / khôi phục (thùng rác): chỉ đặt hoặc bỏ `trashedAt` | CAS |
| `note` | delete (xóa hẳn khỏi thùng rác) | `notes/{id}` | **tombstone**: đặt `purged=true`, xóa `blocks/title`, giữ `updatedAt`; không xóa cứng | CAS |
| `folder` | create / update | `folders/{id}` | `name`, `colorIndex` (+ `sortIndex`, xem dưới) | không (người ghi sau thắng) |
| `folder` | delete | `folders/{id}` | tombstone `purged=true`. Payload `notesToTrash` (ghi chú đi kèm) đã được app tách thành các op `note` riêng khi ghi outbox hay không: **kiểm khi viết lát 1**; nếu chưa, cổng áp dụng đúng thứ tự trong cùng batch |
| `folders` (`entityId='order'`) | update | trường `sortIndex` trên từng `folders/{id}` | payload là danh sách id theo thứ tự → ghi `sortIndex` cho mỗi thư mục, một batch |
| `tag` | create / update / delete | `tags/{id}` (**bộ sưu tập mới**) | `name`, `colorIndex`; delete = tombstone; `mergeInto` = ghi `mergedInto`, các ghi chú đã có op `setTags` riêng | không |
| `template` | create / update / delete | `templates/{id}` (**mới**) | theo `templatePayload` (`index` là vị trí) | không |
| `event` | create / update | `events/{id}` | `eventPayload`: ngày thuần `yyyy-MM-dd`, thời điểm ISO UTC, `tz`, `rrule`, `exdates[]`, `reminders[]`, `attendees[]`… | CAS |
| `event` | delete | `events/{id}` | tombstone | CAS |
| `task` | create / update | `tasks/{id}` | `taskPayload` | CAS |
| `event_note` | create / update / delete | `eventNotes/{key}` (**mới**), `key = eventNoteKey` ("sự kiện\|mili giây UTC" hoặc "sự kiện\|series") đã mã hóa an toàn cho id | liên kết sự kiện–ghi chú; delete = tombstone | không |
| `attachment` | create / delete | **hoãn** (mục 1.6) | | |
| `member` | update (`role`, `name`) | **R2: không đồng bộ**. Tên hiển thị → `users/{uid}.displayName` (Rules đã cho chủ sở hữu); `role` chỉ R3 qua Functions | | |

Ghi chú:
- Rules hiện chỉ cho phép 4 bộ sưu tập (`folders, notes, events, tasks`). `tags`, `templates`, `eventNotes` cần **thêm vào `firebase/permissions.json` và `firestore.rules` cùng lúc** (file ma trận là nguồn duy nhất, CI kiểm lệch). Việc này nằm ở lát tương ứng, kèm test ma trận.
- Tài liệu ghi chú chứa `blocks[]` **nội tuyến** (không phải Yjs). Giới hạn 1 MiB/tài liệu của Firestore: ghi chú dài bất thường (gần ~900 KB sau mã hóa JSON) sẽ bị cổng báo `PushRejected('quá lớn')` thay vì thử lại vô hạn; app cần chặn ở trình soạn (kiểm kích thước). Khi làm R4 (Yjs) chuyển sang `updates/` và dùng trường `format` (`blocksV1` → `yjsV1`) để di cư; vì vậy **thêm trường `format` ngay từ đầu**.
- `updatedAt` luôn là `FieldValue.serverTimestamp()` do máy chủ đặt (đồng hồ máy khách không đáng tin), dùng làm con trỏ kéo về.

### 1.3 Idempotent theo `opId`
Hợp đồng: gửi trùng cùng `opId` cho cùng kết quả, chỉ áp dụng một lần. Cách làm **không cần tài liệu phụ**: mỗi tài liệu có `opIds` (mảng tối đa 20 mã gần nhất, thêm vào cuối, cắt đầu khi vượt).
- Giao dịch (`runTransaction`) đọc tài liệu; nếu `opIds` đã chứa `op.opId` → trả `PushOk(revision hiện tại)` mà không ghi.
- Ngược lại kiểm `revision == baseRevision` (xem 1.4) rồi ghi `revision+1`, `opIds += opId`, `updatedAt`.
- Vì hàng đợi đi tuần tự theo `seq`, 20 mã dư sức che trường hợp gửi lại do mất mạng giữa chừng. Nếu `opId` cũ hơn 20 thao tác mà vẫn gửi lại (cực hiếm), kết quả là coi như thao tác mới và bị CAS từ chối (`PushConflict`), không làm hỏng dữ liệu; người dùng thấy xung đột và gộp.
- Với thực thể không revision (`baseRevision < 0`): dùng `set(merge)` — tự nhiên idempotent (cùng nội dung), không cần `opIds`.

### 1.4 So sánh-và-đặt (CAS) do Rules kiểm
Giao dịch ở máy khách là nơi quyết định, **Rules là chốt chặn thật** (một client lỗi/độc hại không thể ghi đè):
```
// tài liệu có revision: cập nhật
allow update: if canWrite(wid) && coll in ['notes','events','tasks']
  && request.resource.data.revision == resource.data.revision + 1
  && request.resource.data.opIds.size() <= 20
  && request.resource.data.updatedAt == request.time;
allow create: if canWrite(wid) && coll in [...] && request.resource.data.revision == 0 && request.resource.data.updatedAt == request.time;
```
`baseRevision` khớp → ghi; không khớp → cổng đọc bản hiện có và trả `PushConflict(remoteJson)` (JSON **bắt buộc có `revision`** theo `remote_gateway.dart`). Tạo trùng id đã có (cùng `opId` trong `opIds` → `PushOk`; khác → `PushConflict`).

### 1.5 Thứ tự áp dụng và xóa
- Thứ tự = `seq` của outbox (đã có). Một thao tác lỗi tạm thời dừng cả lượt (`stoppedOffline`) nên **thứ tự không bị đảo**: thư mục được tạo trước ghi chú tham chiếu nó. Rules không ép toàn vẹn tham chiếu; app đã chịu được ghi chú trỏ tới thư mục chưa có (hiện "không thư mục").
- **Thùng rác** = `trashedAt` trên ghi chú (đồng bộ như một thuộc tính; mọi máy thấy ghi chú vào thùng rác). Dọn thùng rác 30 ngày: máy khách làm lúc mở app (R2), Function `emptyTrash` để R7.
- **Xóa hẳn** = tombstone (`purged=true`, nội dung bị xóa). Lý do: máy ngoại tuyến lâu cần biết "đã xóa". Tombstone được dọn bởi máy khách sau 90 ngày (R2) hoặc job (R7).
- **Xóa gặp sửa đổi vừa tới từ máy khác (Q377):** sự kiện và việc thì lệnh xóa thắng (xếp lại trên revision máy chủ vừa thấy; không có màn gỡ xung đột cho hai loại này). Ghi chú thì giữ bản máy chủ trong thùng rác, vì có thể có chữ mà người xóa chưa từng thấy; xóa hẳn lại được.
- Xóa thư mục kèm ghi chú (`notesToTrash`): đưa các ghi chú đó vào thùng rác bằng các ghi chú `trashedAt`, thư mục thành tombstone, **cùng một batch** để máy khác không thấy thư mục mất mà ghi chú vẫn trỏ vào.

### 1.6 Tệp đính kèm: hoãn
Metadata đính kèm nằm trong Drift (`NoteAttachmentRows`, `localPath`), nội dung trên đĩa máy. Đưa lên cần **Cloud Storage**; theo chính sách Firebase hiện hành bucket mặc định của project mới yêu cầu gói Blaze (**cần chủ dự án xác minh trên Console, tôi không kiểm được**). Vì vậy: lát đồng bộ đính kèm **chờ quyết định Blaze**. Trong lúc chờ, máy thứ hai thấy ghi chú nhưng không thấy tệp; giao diện đã có trạng thái "chưa tải" (`editor-not-downloaded`) nên cần thêm nhãn "Tệp ở máy khác" thay vì lỗi.

### 1.7 Hai bản app khác nhau cùng đồng bộ (Q388)

Rules của ghi chú, sự kiện, việc, thẻ, mẫu và liên kết sự kiện–ghi chú dùng `keys().hasOnly([...])` trên **tài liệu sau khi ghi**. Vì vậy, khi một bản app mới thêm trường:

- **Phải thêm trường vào Rules và deploy TRƯỚC khi phát hành bản app đó.** Không thì bản mới bị từ chối ghi.
- Sau khi Rules đã nhận trường mới, bản cũ sửa tài liệu vẫn được (ghi gộp, trường lạ còn nguyên và nằm trong danh sách cho phép).
- Nếu Rules bị hạ về bản không biết trường đó, mọi lần sửa tài liệu đang mang trường ấy bị từ chối, kể cả từ bản cũ.

Thư mục dùng luật chung nên không bị ràng buộc trường. Bản app chỉ gửi trường người dùng đã đổi, để giá trị nó đọc không hết không bị ghi đè.

## 2. Khởi tạo không gian cá nhân

### 2.1 Vấn đề
`firebase/firestore.rules` đặt `workspaces/{wid}` và `members/{uid}`: `allow write: if false` ("chỉ Functions"). Nhưng `functions/` mới có `createWorkspace` chưa deploy, và deploy Functions cần **Blaze**; dự án ở **Spark** và chủ dự án không muốn nạp trước. Không có không gian thì không có chỗ ghi dữ liệu (`isMember(wid)` thất bại).

### 2.2 Phương án A: nâng Blaze, dùng `createWorkspace`
- **Làm gì:** nâng project `best-note-cfce7` lên Blaze; deploy `createWorkspace` (đã có 25 dòng); app gọi callable lúc đăng nhập lần đầu. Rules giữ nguyên.
- **Chi phí:** Blaze vẫn miễn phí trong hạn mức Spark của Firestore/Auth; Functions có hạn mức miễn phí hàng tháng nhưng **bắt buộc gắn thẻ thanh toán**; vượt hạn mức thì trả theo mức dùng. Đặt cảnh báo ngân sách (cảnh báo, **không** tự chặn chi tiêu). Cần bật Artifact Registry/Cloud Build cho deploy.
- **Rủi ro:** (1) cần thẻ + quyết định tiền; (2) **lệch vùng**: Firestore ở `asia-east1` (Đài Loan) nhưng `functions/src/index.ts` đặt `asia-southeast1` và `ARCHITECTURE.md` ghi Singapore → độ trễ chéo vùng và phải sửa tài liệu/mã; (3) callable thêm một điểm lỗi lúc onboarding (offline lần đầu không tạo được không gian); (4) cold start vài giây.
- **Lợi:** đúng kiến trúc đích; R3 (mời, vai trò, chuyển quyền) dùng chung hạ tầng.

### 2.3 Phương án B: nới Rules cho client tạo đúng một không gian cá nhân
Ý tưởng: **id không gian cố định `p_<uid>`**, nên mỗi người chỉ có thể tạo đúng một, và **không ai tạo được không gian mang id của người khác** vì id phải khớp `request.auth.uid`.

Đề xuất Rules (thay cho `allow write: if false` của hai khối trên, giữ nguyên mọi thứ còn lại):
```
function personalWid(uid) { return 'p_' + uid; }

match /workspaces/{wid} {
  allow read: if isMember(wid);
  // Tạo một lần, chỉ cho chính mình, chỉ gói free, chỉ các trường cho phép.
  allow create: if signedIn()
    && wid == personalWid(request.auth.uid)
    && request.resource.data.keys().hasOnly(['name', 'ownerUid', 'plan', 'kind', 'createdAt'])
    && request.resource.data.ownerUid == request.auth.uid
    && request.resource.data.plan == 'free'
    && request.resource.data.kind == 'personal'
    && request.resource.data.name is string && request.resource.data.name.size() >= 1 && request.resource.data.name.size() <= 80
    && request.resource.data.createdAt == request.time
    && existsAfter(/databases/$(database)/documents/workspaces/$(wid)/members/$(request.auth.uid));  // phải kèm thành viên owner trong cùng batch
  allow update: if signedIn() && wid == personalWid(request.auth.uid)
    && request.resource.data.diff(resource.data).affectedKeys().hasOnly(['name'])  // chỉ đổi tên
    && request.resource.data.name is string && request.resource.data.name.size() >= 1 && request.resource.data.name.size() <= 80;
  allow delete: if false;

  match /members/{uid} {
    allow read: if isMember(wid);
    allow create: if signedIn() && uid == request.auth.uid && wid == personalWid(request.auth.uid)
      && !exists(/databases/$(database)/documents/workspaces/$(wid))            // chưa có không gian (trước batch)
      && request.resource.data.keys().hasOnly(['role', 'joinedAt'])
      && request.resource.data.role == 'owner'
      && request.resource.data.joinedAt == request.time;
    allow update, delete: if false;   // đổi vai trò/xóa thành viên: chỉ Functions (R3)
  }
}
```
Cách dùng: một `WriteBatch` tạo `workspaces/p_<uid>` + `members/<uid>` (owner). `existsAfter` ràng buộc hai bản ghi đi cùng nhau; `!exists` đảm bảo **chỉ một lần**.

**Vì sao không mở lỗ hổng leo quyền** (phải được test ở Emulator, mục 5):
1. *Không tạo được không gian của người khác:* `wid == 'p_' + request.auth.uid`. Người dùng B không thể tạo `p_A`. Tương tự không thể tự thêm mình vào `p_A` (`members/B` đòi `wid == p_B`).
2. *Không tạo được không gian thường (chia sẻ) hay đặt gói trả phí:* `plan == 'free'`, `kind == 'personal'` cố định; `update` chỉ cho `name`, nên không đổi `plan`, `ownerUid`, `kind` được.
3. *Không tự nâng vai trò hay thêm người:* `members` chỉ `create` được `role == 'owner'` cho **chính mình** và **một lần**; không `update/delete`. Không có đường mời → R3 vẫn bắt buộc Functions.
4. *Không đoạt không gian đã có:* `!exists(workspace)` chặn tạo lại; sau khi tồn tại, `create` bị từ chối.
5. *Không xóa không gian để tạo lại đặt lại dữ liệu người khác:* `delete: false`.
6. *Ma trận quyền:* `permissions.json` (nguồn duy nhất) phải đổi `workspace.create` và `members.create` từ `none` sang một khả năng mới `selfPersonal`, và test ma trận mới kiểm các trường hợp trên; nếu không CI báo lệch.

- **Chi phí:** 0 (Spark). **Rủi ro còn lại:** (a) **lạm dụng hạn mức**: Rules không giới hạn số tài liệu; một tài khoản độc hại có thể ghi tràn hạn mức Spark (50 nghìn đọc / 20 nghìn ghi mỗi ngày) và làm dịch vụ ngừng cho mọi người tới hết ngày (Spark chặn cứng, không tính phí). Giảm: App Check (cần chứng thực Play Integrity/App Attest, mục 7), giới hạn kích thước/kiểu trường trong Rules, theo dõi mức dùng. (b) **không có chỗ cho logic phía máy chủ** (xóa tài khoản, dọn thùng rác, kiểm gói) nên các việc đó làm ở máy khách và kém tin cậy hơn. (c) **Phải đổi lại khi lên A:** `p_<uid>` giữ nguyên làm không gian cá nhân; không gian chia sẻ (R3) dùng id Firestore ngẫu nhiên do Functions tạo, **không đụng** dữ liệu `p_<uid>` nên không phải di cư.
- **Quyền riêng tư:** không có thành viên thứ hai nên không có ai khác đọc được (`isMember`).

### 2.4 Khuyến nghị
**B cho R2, A khi bắt đầu R3.** Lý do: R2 không cần người thứ hai nên không cần Functions; B không tốn tiền và đảo ngược được; mọi mối nguy leo quyền bị chặn bằng id gắn `uid` + `create` một lần + không có `update/delete` của thành viên. Nếu chủ dự án muốn tránh **bất kỳ** nới Rules nào (ưu tiên an toàn hơn chi phí), chọn A ngay và chấp nhận chuyển sang Blaze; nội dung còn lại của tài liệu này không đổi.

## 3. Kéo dữ liệu về, xung đột, ghi đè giữa hai máy

### 3.1 Kéo về (pull)
- **Con trỏ** theo từng bộ sưu tập: giá trị `updatedAt` lớn nhất đã áp dụng (lưu ở bảng Drift mới `sync_cursors(entity, updatedAt, docId)`; `docId` để phá hòa khi nhiều tài liệu cùng thời điểm).
- **Lần đầu trên máy mới:** truy vấn `orderBy('updatedAt').orderBy(FieldPath.documentId)` không điều kiện, phân trang `limit(200)` + `startAfter(cursor)` đến hết; áp dụng trong **một giao dịch Drift mỗi trang** để giao diện không thấy trạng thái nửa vời; hiện tiến độ ở màn trạng thái đồng bộ. Chi phí: mỗi tài liệu 1 lần đọc (1.000 ghi chú ≈ 1.000 đọc; hạn mức 50.000/ngày).
- **Sau đó:** mở listener `snapshots()` trên `where updatedAt > cursor` (chỉ nhận phần thay đổi, không đọc lại toàn bộ). Mất mạng rồi có lại: listener tự nối lại; lỡ hẳn thì lượt `pull` theo con trỏ bù (cũng chạy khi mở app và khi nhấn "Đồng bộ ngay").
- **Áp dụng một tài liệu từ xa:** nếu bản ghi cục bộ **không** có thao tác đang chờ trong outbox → ghi đè bằng bản từ xa (nâng `revision`). Nếu **có** thao tác chờ → giữ nguyên, để thao tác đó đẩy lên và để CAS quyết định (nếu từ xa đã đổi thì ra `PushConflict` và đi đường gộp có sẵn). Tombstone (`purged=true`) → xóa hẳn bản cục bộ.
- **Tiếng vọng của chính mình:** tài liệu vừa đẩy sẽ quay lại qua listener; áp dụng lại là vô hại (cùng nội dung/revision; có `opIds` để nhận ra).
- **Thứ tự phụ thuộc:** kéo `folders`, `tags` trước `notes` (một lượt tuần tự), không ép toàn vẹn.

### 3.2 Xung đột
- Hai máy cùng sửa một ghi chú khi ngoại tuyến: máy đẩy sau gặp `revision` đã tăng → cổng trả `PushConflict(remote)`.
- `SyncEngine` đã gọi `autoMerge` cho `note`: gộp ba bên (`mergeThreeWay(baseDoc, mine, theirs)`): khối nào chỉ một bên sửa thì lấy, hai bên sửa khác nhau cùng khối thì thành xung đột chờ người dùng chọn (màn xung đột có sẵn), một bên xóa khối bên kia sửa thì **giữ** (không bao giờ mất chữ). Gộp xong xếp lại thao tác với `baseRevision` mới và đẩy lại.
- Thuộc tính của ghi chú (ghim, màu, thẻ, thư mục, thùng rác) cũng đi qua CAS cùng `revision`: hai máy đổi thuộc tính khác nhau trên cùng ghi chú sẽ ra xung đột dù không đụng nội dung. **Đề xuất** gộp tự động cho thuộc tính (hai máy sửa khác trường → gộp theo trường; cùng trường → bản đẩy sau thắng, trừ `trashedAt` thì "đã xóa" thắng) trong lát xung đột; không bắt người dùng chọn cho việc ghim.
- Sự kiện và việc: CAS theo `revision`; chưa có gộp ba bên (không có `baseDoc`) nên rơi về gộp hai bên theo trường (đề xuất: theo trường, bản đẩy sau thắng) và ghi vào nhật ký đồng bộ để người dùng thấy.
- Thực thể không revision (thư mục, thẻ, mẫu…): người ghi sau thắng theo `updatedAt` máy chủ; chấp nhận được cho một người dùng.
- **Ghi đè giữa hai máy:** đồng hồ máy khách không dùng để phân thắng bại; chỉ `revision` (CAS) và `updatedAt` máy chủ.

### 3.3 Hiệu năng và chi phí (Spark)
Hạn mức Spark (số liệu tại thời điểm viết, **cần chủ dự án xác minh trên Console**): 1 GiB lưu trữ, 50.000 đọc/ngày, 20.000 ghi/ngày, 20.000 xóa/ngày, 10 GiB truyền ra/tháng.
- **Cần gộp outbox:** hiện mỗi lần lưu ghi chú tạo một thao tác `update`; gõ liên tục sinh rất nhiều lần ghi. Thêm bước **gộp các thao tác `update` liên tiếp cùng thực thể chưa gửi** thành một (giữ `baseRevision`/`baseDoc` của thao tác đầu) trước khi đẩy. Không có bước này, một phiên soạn dài có thể đốt phần lớn 20.000 ghi/ngày. Đây là lát riêng (mục 6, lát 7).
- Ước tính sau khi gộp: một người, ~200 ghi/ngày, ~2.000 đọc/ngày (kéo về khi mở nhiều máy). Rất dưới hạn mức; rủi ro hạn mức đến từ lạm dụng (mục 2.3a), không từ dùng bình thường.

## 4. Quyền riêng tư

| Vấn đề | Thiết kế |
|---|---|
| Khi nào được đồng bộ | **Chỉ khi** (1) đăng nhập thật (`FirebaseAuthRepository`, không phải phiên cục bộ/bản giả), (2) đã qua bước đồng ý (`session.consented`), (3) người dùng **bật đồng bộ** (cài đặt mới "Đồng bộ lên tài khoản", mặc định **tắt**, hỏi một lần sau lần đăng nhập đầu tiên với câu giải thích). Thiếu một điều kiện → `SyncCoordinator` không chạy, outbox vẫn tích lũy cục bộ và hiện trạng thái "chưa bật đồng bộ". |
| Nội dung đồng ý hiện có | Màn đồng ý hiện chỉ nói về đo lường/báo lỗi (`privacyProvider`). Đồng bộ lưu **nội dung ghi chú, lịch, việc trên Google Cloud (Firebase, Đài Loan)**: cần **cập nhật chính sách quyền riêng tư và điều khoản** (luật sư duyệt các chuỗi pháp lý) trước khi bật cho người dùng thật. |
| Ghi chú khóa / ẩn xem trước | Khóa là **chặn mở trên máy** (`app_lock`/`note_lock`), **không phải mã hóa**. Đồng bộ nguyên văn lên máy chủ sẽ trái với kỳ vọng "riêng tư". **Khuyến nghị cho R2: không đồng bộ ghi chú đang khóa** (thêm cờ cục bộ `syncExcluded`; chúng hiện nhãn "Chỉ ở máy này"); đồng bộ chúng cần mã hóa đầu-cuối (ngoài R2). Khi mở khóa/tắt khóa: ghi chú đưa vào/ra khỏi đồng bộ có thông báo rõ. |
| Nhật ký và đo lường | Không ghi email, nội dung, tiêu đề vào nhật ký lỗi/analytics (đã có test cho đăng nhập; cổng đồng bộ cũng phải có test quét tương tự). Mã lỗi chỉ gồm loại, không có dữ liệu người dùng. |
| Dữ liệu kỹ thuật hiển thị cho chủ dự án (Q166) | Khung "Chi tiết kỹ thuật" ở Trung tâm đồng bộ, lý do Firebase chưa khởi tạo và dòng console `[sync] sync error:` chỉ chứa kiểu lỗi, thao tác (`get`/`set`/`commit`…) và tên bộ sưu tập. **Bản debug/profile** hiện nguyên văn (kể cả đường dẫn có uid) để chẩn đoán. **Bản release** cắt uid, mã tài liệu dài và email thành `…` (`describeSyncError`, `redact`) và **không in gì ra console** (`syncErrorLogLine`). Khi chốt chính sách riêng tư, ghi: đây là dữ liệu kỹ thuật cục bộ, không gửi đi. |
| Đổi tài khoản trên cùng máy | DB Drift **chưa tách theo người dùng**. Phải chốt: đăng xuất → (a) giữ dữ liệu cục bộ cho phiên sau (rủi ro lộ giữa hai người dùng chung máy) hay (b) tách cơ sở dữ liệu theo `uid` / xóa khi đăng xuất. **Khuyến nghị: (b) tách theo `uid` trước khi bật đồng bộ** (lát 0). |
| Xóa tài khoản | Không có Functions (Spark): xóa **ở máy khách**, theo thứ tự: bật cờ `deletionRequestedAt` ở `users/{uid}` → xóa từng tài liệu trong `p_<uid>` (batch 500) bao gồm tombstone → xóa `members/<uid>` và `workspaces/p_<uid>` (Rules đang `delete: false` cho hai nơi này: cần thêm quyền xóa **chỉ cho `p_<uid>` của chính mình và chỉ khi `users/{uid}.deletionRequestedAt` đã đặt**) → xóa `users/{uid}` → `FirebaseAuth.deleteUser` (cần đăng nhập lại gần đây). Không nguyên tử; nếu dừng giữa chừng thì lần mở sau tiếp tục từ cờ. Xóa phía máy chủ đầy đủ (`processAccountDeletion` 30 ngày) cần Blaze (R7). |
| Truyền tải và lưu trữ | TLS; mã hóa lưu trữ do Google; **không** mã hóa đầu-cuối. Nói rõ trong chính sách. |
| Quyền của cổng | Rules vẫn là chốt chặn thật: không dựa vào trạng thái đăng nhập ở máy khách. |

## 5. Kế hoạch kiểm thử

1. **Test Rules bằng Emulator** (`firebase/rules-tests`, đã chạy được ở L0: 422 test): thêm (a) ma trận mới cho `selfPersonal` từ `permissions.json`; (b) kịch bản tấn công của mục 2.3: B tạo `p_A`; tạo không gian thường; `plan: 'pro'`; `ownerUid` khác; thêm trường lạ; tạo lần hai; sửa `members` vai trò; xóa không gian; đọc/ghi `p_A` bởi B; (c) CAS: `revision` nhảy cóc, lùi, trùng, thiếu; `opIds` > 20; `updatedAt` giả; (d) bộ sưu tập mới (`tags`, `templates`, `eventNotes`) đúng ma trận; (e) tombstone vẫn đọc được, đúng quyền.
2. **Bộ test hợp đồng cổng dùng chung**: một tệp test tham số hóa chạy cho `FakeRemoteGateway` **và** `FirestoreRemoteGateway` (Emulator): idempotent theo `opId` (gửi hai lần = một lần áp dụng), CAS thành công/thất bại + `PushConflict` có `revision`, thực thể không revision (người ghi sau thắng), tombstone, từ chối khi mất quyền → `PushRejected`, mất mạng → `RemoteUnavailable`. Đã có hợp đồng của bản giả; lát 1 tách nó thành bộ dùng chung.
3. **Chạy Dart với Emulator:** gói `cloud_firestore` + `firebase_auth` nối Emulator qua `--dart-define=FIREBASE_EMULATOR=host:port` (công tắc mới, **không bao giờ bật ở release**); bộ test này gắn nhãn `emulator`, chạy bằng `firebase emulators:exec --only auth,firestore "flutter test --tags emulator"` trong một job CI mới (cache Emulator như job `rules`). Ngoài CI thường, test thuần Dart vẫn dùng cổng giả (không cần Emulator).
4. **Hai máy giả lập:** một test với hai `AppDatabase` trong bộ nhớ + một Emulator: máy 1 tạo ghi chú ngoại tuyến → bật mạng → đẩy; máy 2 kéo lần đầu thấy ghi chú; cùng sửa một ghi chú ở hai máy → xung đột → gộp tự động (khác khối) và xung đột thật (cùng khối) → giải quyết → hai máy hội tụ.
5. **Ngoại tuyến → trực tuyến:** cổng giả ném `RemoteUnavailable` giữa chừng; hàng đợi giữ nguyên thứ tự, lùi dần, không gửi lặp.
6. **Riêng tư:** không đồng bộ khi chưa đăng nhập thật / chưa đồng ý / chưa bật; ghi chú khóa không bao giờ xuất hiện trong payload; không có email/nội dung trong thông báo lỗi.
7. **Hiệu năng:** đo kéo về 5.000 ghi chú (phân trang 200, giao dịch từng trang) không làm giao diện giật (dùng cách đo của `docs/features/perf-search-5000`).
8. **Không kiểm được ở agent:** chạy thật trên `best-note-cfce7` (cần deploy Rules, ngoài quyền) và hai thiết bị thật; ghi vào mô tả mỗi PR là "chưa kiểm".

## 6. Các lát PR kế tiếp (đề xuất, sau khi chủ dự án trả lời)

Mỗi lát nhỏ, test trước, README + ảnh (nếu có giao diện), ghi "đã/chưa kiểm". Thứ tự phụ thuộc quyết định ở mục 7.

| # | Lát | Nội dung | Phụ thuộc |
|---|---|---|---|
| 0 | `feat/db-per-user` | Tách DB Drift theo `uid` (hoặc xóa khi đăng xuất), test đổi tài khoản không lộ dữ liệu | quyết định 8 |
| 1 | `feat/sync-gateway-contract` | Tách hợp đồng cổng thành bộ test dùng chung; thêm công tắc Emulator, job CI `emulator`; `FirestoreRemoteGateway` đẩy **thư mục** (`folders`), kèm `ensurePersonalWorkspace` | A/B |
| 2 | `feat/sync-rules-personal` | Rules + `permissions.json` + test tấn công cho B (nếu chọn B) hoặc dùng `createWorkspace` (nếu A: cần deploy, chủ dự án làm) | quyết định 1 |
| 3 | `feat/sync-notes` | Đẩy ghi chú: CAS bằng `revision`, `opIds`, thùng rác, tombstone; Rules CAS | 1, 2 |
| 4 | `feat/sync-calendar-tasks` | Sự kiện, việc, thẻ, mẫu, liên kết sự kiện–ghi chú; bộ sưu tập mới trong Rules | 3 |
| 5 | `feat/sync-pull` | Con trỏ `sync_cursors`, kéo lần đầu phân trang, listener, áp dụng + tombstone | 3 |
| 6 | `feat/sync-conflicts` | Xung đột hai máy trên Emulator, gộp thuộc tính, ghi nhật ký | 3, 5 |
| 7 | `feat/outbox-coalesce` | Gộp các `update` liên tiếp chưa gửi (tiết kiệm ghi) | độc lập, nên trước 3 |
| 8 | `feat/sync-status-real` | Trạng thái đồng bộ thật trên giao diện, cài đặt bật/tắt đồng bộ + hỏi lần đầu, chặn khi chưa đủ điều kiện (mục 4), chính sách ghi chú khóa | 5; quyết định 4, 5 |
| 9 | `feat/account-delete-client` | Xóa dữ liệu đám mây phía máy khách (mục 4) | 3; quyết định 1 |
| — | Đính kèm | Cloud Storage + `attachments` | sau quyết định 6 (Blaze) |

Mỗi lát hoàn thành khi: test hợp đồng xanh cho cả bản giả và Emulator, test Rules xanh, ca ngoại tuyến → trực tuyến, ca hai máy (từ lát 6), và không lộ dữ liệu không gian khác (đúng nghiệm thu của ticket).

## 7. Cần chủ dự án quyết

| # | Câu hỏi | Khuyến nghị | Hệ quả nếu khác |
|---|---|---|---|
| 1 | **Blaze hay không** (quyết định phương án khởi tạo, mục 2) | **Không nâng ngay: dùng B cho R2**, nâng Blaze khi bắt đầu R3 | Chọn A ngay: cần thẻ, deploy Functions, sửa lệch vùng; R2 bị chặn tới khi nâng |
| 2 | **Ngân sách Firestore** | R2 ở Spark (miễn phí, hạn mức ở 3.3). Khi lên Blaze: đặt cảnh báo ngân sách ở mức chủ dự án chọn (cảnh báo, **không** tự chặn chi tiêu) | Cần con số để đặt cảnh báo |
| 3 | **Vùng** | Giữ `asia-east1` (Đài Loan) của Firestore đã tạo (không đổi được sau khi tạo). Sửa `ARCHITECTURE.md` (đang ghi Singapore) và vùng Functions về `asia-east1` khi tới A | Đổi vùng = tạo project/database mới và di cư |
| 4 | **Ghi chú khóa**: có đồng bộ không | **Không đồng bộ** trong R2 (nhãn "Chỉ ở máy này"); đồng bộ khóa cần mã hóa đầu-cuối | Đồng bộ nguyên văn: cần cảnh báo rõ và duyệt pháp lý |
| 5 | **Đồng bộ mặc định tắt và hỏi một lần**; cập nhật chính sách quyền riêng tư/điều khoản trước khi bật cho người dùng thật | Đồng ý | Mặc định bật: cần đồng ý rõ ràng hơn ở màn đồng ý |
| 6 | **Tệp đính kèm** khi nào | Hoãn tới khi có quyết định Blaze (Storage cần Blaze, xác minh Console) | Làm ngay cần Blaze |
| 7 | **Project prod** | Tạo sau khi R2 chạy ổn trên dev; tách project, tách Rules | Chưa có prod thì bản prod vẫn dùng phiên cục bộ |
| 8 | **Tách DB theo tài khoản** trên cùng máy | Tách theo `uid` (lát 0) trước khi bật đồng bộ | Không tách: người dùng thứ hai trên cùng máy thấy dữ liệu của người trước |
| 9 | **App Check** (Play Integrity/App Attest) để giảm lạm dụng hạn mức khi dùng B | Bật khi chuẩn bị phát hành rộng (cần cấu hình Console, chủ dự án làm) | Không bật: rủi ro lạm dụng hạn mức Spark (mục 2.3a) |
| 10 | **Cho phép agent deploy Rules lên `best-note-cfce7`** hay chủ dự án tự chạy | Chủ dự án tự chạy (lệnh trong `firebase/README.md`); agent chỉ kiểm bằng Emulator | Cho phép agent: cần cho phép bằng lời, theo ticket |

**Điểm dừng:** tôi (agent developer) dừng ở đây, không viết mã L3b. Khi chủ dự án trả lời mục 7, Tech Lead đưa các lát ở mục 6 vào hàng đợi.

### Quyết định của chủ dự án (16/12/2026)

Chủ dự án **chốt cả 10 mục trên theo đúng cột "Khuyến nghị"**. Không còn câu hỏi mở ở mục 7; Tech Lead đưa các lát mục 6 vào hàng đợi. Điểm cần nhớ khi làm:

- Phương án B (không Blaze, không Functions) cho R2; nâng Blaze chỉ khi bắt đầu R3. Vùng giữ `asia-east1`.
- Ghi chú khóa không đồng bộ ("Chỉ ở máy này"); đồng bộ mặc định tắt, hỏi một lần; DB cục bộ tách theo `uid` trước khi bật đồng bộ (lát 0).
- Tệp đính kèm và project prod hoãn.
- **Agent không deploy Rules lên `best-note-cfce7`**: chủ dự án tự chạy lệnh trong `firebase/README.md`; agent chỉ kiểm bằng Emulator. App Check do chủ dự án cấu hình khi chuẩn bị phát hành rộng.

### Quyết định Blaze (20/12/2026)

Chủ dự án **nâng Blaze để làm R3 trở đi** (Q171). Đây là thay đổi so với mục 7.1 ("không nâng ngay, nâng khi bắt đầu R3": nay là lúc bắt đầu R3). Giữ nguyên: agent **không** nâng gói, **không** deploy; chủ dự án làm ở Console/CLI. **Đặt cảnh báo ngân sách TRƯỚC khi deploy Functions** (mục 7.2). R2 (không gian cá nhân `p_<uid>`) giữ nguyên, không di cư. Thiết kế R3 và các lát PR: `docs/R3-DESIGN.md`; chuẩn bị hạ tầng: Q172 (vùng Functions `asia-east1`, `firebase/BLAZE-SETUP.md`).

## 8. Ngoài phạm vi (ghi để khỏi quên)
R3 (mời, vai trò, chuyển quyền: cần Functions), R4 (Yjs; `format: yjsV1`, `updates/`), R5 (FCM, liên kết công khai), R6 (thanh toán, Lịch Google), R7 (xóa tài khoản đầy đủ, xuất, `emptyTrash`). Hồ sơ `users/{uid}` (tên hiển thị) đọc/ghi ở lát 8 hoặc lát riêng sau L2.

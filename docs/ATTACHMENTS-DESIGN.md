# Thiết kế tệp đính kèm (Q218)

> Chỉ tài liệu, **không có mã**. Nhánh `docs/attachments-design`. Nối tiếp `docs/SYNC-DESIGN.md` §1.6 (đính kèm hoãn chờ Blaze) và `docs/R3-DESIGN.md` mục 6 (Q182: Storage chặn ghi khi chờ xóa, làm cùng lát đính kèm).
> Các con số chi phí và giá là **ước lượng thô, chưa đo**, và giá Firebase thay đổi: chủ dự án đối chiếu lại trên trang giá hiện hành trước khi quyết.

## 1. Vấn đề và hiện trạng (đã đọc mã)

Người dùng đính kèm ảnh/tệp vào ghi chú, nhưng **tệp chỉ ở máy tạo ra nó**:

| Thành phần | Hiện trạng |
|---|---|
| Bản ghi | Bảng Drift `note_attachments` (`id`, `noteId`, `name`, `sizeBytes`, `addedBy`, `addedAt`, `status`, `localPath`). `status`: `local` / `failed` / `uploaded`; **chưa chuyển sang `uploaded` ở đâu cả** (TODO M2 trong `note_attachment.dart`). |
| Đồng bộ | `attachment` và `member` nằm trong `localOnlyEntities` (`outbox_recorder.dart`): thao tác đính kèm vẫn vào outbox nhưng `SyncEngine` dọn đi trước mỗi lượt. Cổng Firestore không có đường cho `attachment`. |
| Hệ quả | Máy thứ hai của cùng người và mọi thành viên khác thấy ghi chú nhưng **không thấy, không mở được tệp**. Giao diện đã có trạng thái "chưa tải" (`editor-not-downloaded`). |
| Luật tệp | `attachment_rules.dart`: tối đa **25 MB**/tệp, tên ≤120 ký tự, danh sách loại cho phép theo phần mở rộng (ảnh, pdf, văn bản, bảng tính, trình chiếu, txt/md…), tên duy nhất trong ghi chú. |
| Storage Rules | `firebase/storage.rules` đã có khung: `workspaces/{wid}/notes/{nid}/{file}`, đọc = thành viên, ghi = owner/admin/editor và `size < 25 MB`. **Chưa** chặn khi không gian chờ xóa, chưa kiểm loại tệp, chưa có test. |
| Dọn tệp | Xóa hẳn ghi chú: `AttachmentCleanup` xóa bản ghi + tệp cục bộ trong cùng giao dịch (Q216/Q232 lo phần mồ côi). **Chưa có gì** dọn tệp trên Storage. `purgeWorkspace`/`purgeNoteChildren` chỉ xóa Firestore. |
| Ghi chú khóa | Khóa là chặn mở trên máy, không phải mã hóa; nội dung ghi chú khóa **không rời máy** (`syncExcludedProvider`). Tệp của ghi chú khóa cũng không được rời máy. |
| Chọn tệp | `filePickerProvider` thật chỉ ở bản release qua `LocalFilePickerService` (sao chép vào kho cục bộ của app). |

**Điều kiện cần:** Cloud Storage cho bucket mới yêu cầu Blaze (`best-note-cfce7` đã lên, Q172), nhưng `firebase/BLAZE-SETUP.md` hiện dặn **KHÔNG** bật Storage. Vì vậy vẫn **chờ chủ dự án** đồng ý (câu hỏi 1), rồi mới sửa dòng đó và bật trên Console. Khi tạo bucket phải chọn vùng **`asia-east1`**, cùng vùng Functions: vùng của bucket **không đổi được** sau khi tạo, và trigger Storage phải cùng vùng với bucket. Đặt cảnh báo ngân sách riêng cho Storage.

## 2. Nguyên tắc

1. **Tệp không đi qua Firestore.** Firestore giữ *siêu dữ liệu*; nội dung nằm ở Storage.
2. **Ghi chú không bao giờ phải chờ tệp.** Lên mạng chậm hay hỏng thì ghi chú vẫn đồng bộ bình thường; tệp lên sau, độc lập.
3. **Máy chủ là nơi chốt**: vai trò, hạn mức, chờ xóa đều kiểm ở Rules/Functions; giao diện chỉ là tiện ích.
4. **Không mất tệp của người dùng âm thầm**: tải lên hỏng thì giữ bản cục bộ và nói rõ (đã có trạng thái `failed` + thử lại).
5. **Ghi chú khóa: tệp không lên máy chủ.** Giữ nguyên quy ước hiện có.

## 3. Mô hình dữ liệu

**Storage:** `workspaces/{wid}/notes/{nid}/{attachmentId}` (khớp `storage.rules` hiện có; tên đối tượng là mã đính kèm, **không** là tên tệp để tránh ký tự lạ và va chạm). Không gian cá nhân dùng `wid = p_<uid>` như mọi dữ liệu.

**Firestore:** tài liệu siêu dữ liệu `workspaces/{wid}/notes/{nid}/attachments/{aid}` (tập con mới; Rules hiện chỉ cho `updates/snapshots/comments`, cần thêm):

| Trường | Ghi chú |
|---|---|
| `name`, `sizeBytes`, `contentType` (suy từ phần mở rộng, không tin client), `addedBy`, `addedAt` | `addedBy` phải bằng `request.auth.uid`; `addedAt` = `request.time` |
| `state` | `pending` (đã giữ chỗ, chưa có tệp) → `ready` (tệp đã có). Chỉ `ready` mới hiện nút tải. **Chỉ máy chủ ghi** (mục 6): client đọc, không bao giờ ghi tài liệu này |
| `purged` | tombstone như các thực thể khác (máy ngoại tuyến lâu biết "đã xóa") |

Lý do chọn tài liệu riêng thay vì nhét vào ghi chú: không đụng revision/CAS của ghi chú, không tăng kích thước tài liệu ghi chú (giới hạn 900 KB), và pull theo ghi chú dễ.

**Trong app:** thêm trạng thái `uploading` (đang gửi, có tiến độ) và `remote` (có trên máy chủ, **chưa tải về máy này**, `localPath` rỗng). `uploaded` = có ở cả hai nơi.

## 4. Luồng tải lên (kể cả mất mạng và chạy tiếp)

```
Thêm tệp ──► sao chép vào kho cục bộ ──► bản ghi `local` + thao tác outbox `attachment/create`
                                              │ (có mạng, ghi chú đã lên máy chủ, không khóa)
                                              ▼
   (1) callable reserveAttachment(aid do máy sinh) → máy chủ ghi state=pending
   (2) putFile (tải lên có thể tiếp tục)
   (3) trigger onFinalize → máy chủ ghi state=ready, cộng dung lượng
```

- **Chỉ đẩy khi ghi chú đã có trên máy chủ** (thao tác tạo ghi chú xong trước). Nếu chưa, đính kèm đợi trong outbox; thứ tự outbox theo `seq` đã bảo đảm.
- **Tải lên có thể tiếp tục:** dùng SDK Storage (tải lên theo phiên có thể tiếp tục). Phiên đứt vì mất mạng/tắt app thì lần đồng bộ sau mở lại cùng mã đính kèm: nếu siêu dữ liệu đã `ready` thì xong, không gửi gì; nếu còn `pending` thì tải lại từ đầu (tệp ≤ 25 MB nên chấp nhận được; chưa cần lưu mã phiên).
- **Lùi dần** theo cơ chế `backoffDelay` sẵn có của outbox; lỗi mạng ⇒ `local` (thử lại), lỗi bị từ chối (quyền, quá hạn mức, đang chờ xóa) ⇒ `failed` kèm lý do, **giữ tệp cục bộ**, người dùng thấy nút "Thử lại" (đã có `retry`).
- **Chỉ Wi-Fi?** Mặc định tải lên cả mạng di động nhưng **dừng khi bật Chế độ tiết kiệm dữ liệu của hệ điều hành**; có công tắc "Chỉ tải tệp bằng Wi-Fi" ở Cài đặt → Đồng bộ (câu hỏi 4).
- **Tải lên chạy một lúc tối đa 2 tệp**, không chặn đồng bộ ghi chú (hàng đợi riêng cho tệp, hoặc outbox có "làn" tệp xếp sau).
- **Ghi chú khóa / không gian chờ xóa:** bỏ qua hoàn toàn (không xếp lên, giữ `local`); mở khóa thì mới đẩy.
- **Idempotent:** mã đính kèm do máy sinh, gọi `reserveAttachment` lại cùng mã, cùng người, cùng cỡ thì trả thành công, không giữ chỗ lần hai (khác người hoặc khác cỡ thì từ chối); gửi lại sau mất phản hồi không nhân đôi.

## 5. Luồng tải xuống

- Kéo siêu dữ liệu cùng lúc kéo ghi chú (PullEngine thêm tập con `attachments`). Tệp ở trạng thái `remote`: hiện tên, cỡ, nút "Tải về" (đã có chỗ giao diện "chưa tải").
- **Tải theo yêu cầu** khi người dùng mở/chạm (ảnh nhỏ ≤ 1 MB có thể tải trước khi mở ghi chú). Không tự tải mọi thứ ngầm để khỏi tốn dung lượng và băng thông của người dùng.
- Tải xuống cũng có thể tiếp tục; xong ghi vào kho cục bộ rồi `localPath` + `uploaded`. Mất mạng giữa chừng thì giữ nút "Tải về" (không để tệp dở).
- **Không dùng `getDownloadURL()`**: liên kết đó mang mã truy cập riêng, bỏ qua Rules, nên người đã bị đuổi hay người nhặt được liên kết vẫn mở được tệp. Chỉ tải bằng SDK có xác thực (`writeToFile`); có test quét cấm gọi hàm này.
- **Quyền đọc:** mọi thành viên (kể cả người xem). Người đã bị đuổi: Rules chặn ngay và app xóa dữ liệu không gian đó (cơ chế `purgeWorkspace` phía máy, cần thêm xóa tệp cục bộ, đã có `removeFiles`).
- **Dọn bộ nhớ đệm:** mục "Dung lượng" (storage-usage) cho xóa tệp đã tải của máy này mà không xóa trên máy chủ (trở về `remote`).

## 6. Giới hạn dung lượng

| Giới hạn | Giá trị đề xuất | Nơi kiểm |
|---|---|---|
| Mỗi tệp | 25 MB (giữ nguyên) | app + `storage.rules` |
| Số tệp/ghi chú | 20 | app + Rules siêu dữ liệu (đếm bằng trường `attachmentCount` ở ghi chú không khả thi; kiểm bằng Function, xem dưới) |
| Tổng dung lượng/không gian (gói free) | 1 GB cho không gian chung, 500 MB cho `p_<uid>` | Cloud Function (không kiểm được trong Rules) |
| Loại tệp | danh sách của `attachment_rules.dart`, **lặp lại trong Storage Rules** theo `contentType` | `storage.rules` |

Storage Rules **không cộng dồn** được dung lượng nên hạn mức tổng cần máy chủ: đề xuất callable `reserveAttachment(wid, nid, aid, name, sizeBytes)` (kiểm vai, chờ xóa, hạn mức, số tệp; tạo tài liệu `state=pending`) thay vì để client tự ghi siêu dữ liệu; kèm trigger Storage `onFinalize` đặt `state=ready` và cộng `workspaces/{wid}.attachmentBytes` (và `onDelete` trừ). Trigger có thể chạy **hơn một lần** cho cùng sự kiện: chỉ cộng khi chuyển `pending → ready` và chỉ trừ khi tài liệu chưa đánh dấu đã trừ, cùng trong một transaction. Hạn mức tính cả phần `pending` để hai máy giữ chỗ cùng lúc không vượt trần. Như vậy client **không bao giờ ghi trực tiếp** siêu dữ liệu (Rules `attachments`: `read` thành viên, `write: false`), cùng triết lý "thay đổi quyền/hạn mức chỉ qua Functions" của R3. Số liệu dung lượng đã dùng hiện ở màn Thành viên/Không gian ("đã dùng 120 MB / 1 GB").

## 7. `storage.rules` theo vai và trạng thái

> **Giới hạn phải thiết kế quanh:** một lần xét Storage Rules chỉ được đọc **tối đa hai tài liệu Firestore** ([tài liệu Firebase](https://firebase.google.com/docs/storage/security/rules-conditions)). Không thể kiểm vai, chờ xóa, tài khoản đang xóa và giữ chỗ cùng lúc trong Rules. Vì vậy `reserveAttachment` kiểm tất cả, Rules chỉ kiểm hai thứ: tư cách thành viên và tài liệu giữ chỗ.

| Thao tác | Ai được | Kiểm ở đâu |
|---|---|---|
| Đọc | mọi thành viên, kể cả khi không gian đang chờ xóa | Rules: `members/{uid}` tồn tại (1 lượt đọc) |
| Tạo tệp | owner, admin, editor; không khi chờ xóa (Q182) hoặc tài khoản đang xóa; trong hạn mức | `reserveAttachment` kiểm hết rồi ghi `pending`; Rules: vai ở `members/{uid}` còn quyền sửa **và** `attachments/{aid}` có `state == 'pending'`, `addedBy == auth.uid`, `sizeBytes == request.resource.size`, `contentType` khớp (2 lượt đọc) |
| Ghi đè | không ai | Rules: chỉ `create`, không `update`; tệp `ready` không còn giữ chỗ |
| Xóa | owner, admin: mọi tệp; editor: tệp do mình thêm | Rules: `delete: false`; chỉ qua callable `removeAttachment` và các hàm dọn (Admin SDK) |

Khe hở chấp nhận: không gian chuyển sang chờ xóa **sau khi** đã giữ chỗ thì lần tải đó vẫn lên được. `scheduleDeleteWorkspace` nên hủy các giữ chỗ `pending`; tệp lọt qua vẫn bị `purgeWorkspace` dọn.

**Ghi chú khóa:** Rules không biết ghi chú nào khóa (khóa chỉ ở máy), nên đây là ràng buộc phía app; rủi ro nêu ở mục 9.

Lần deploy đầu, Rules đọc chéo Firestore cần cấp quyền cho tài khoản dịch vụ của Storage (CLI hỏi, chủ dự án đồng ý). Khung `storage.rules` hiện tại cho người sửa ghi đè và xóa mọi tệp: **không bật Storage trước khi T1 được deploy**.

Cần kèm: test ma trận quyền sinh từ `permissions.json` (thêm mục `storage`) chạy trên Storage Emulator (cổng 9199 đã khai báo trong `firebase.json`) như đã làm với Firestore, một job CI.

## 8. Dọn tệp

| Sự kiện | Việc dọn |
|---|---|
| Gỡ một đính kèm | Client xếp `attachment/delete`; callable `removeAttachment` xóa đối tượng + tombstone siêu dữ liệu (client không xóa trực tiếp) |
| Xóa hẳn ghi chú | Mở rộng `purgeNoteChildren` (đã chạy khi tài liệu ghi chú thành tombstone): `bucket.deleteFiles({prefix: 'workspaces/{wid}/notes/{nid}/'})` + xóa tập con `attachments` + trừ `attachmentBytes` |
| Xóa không gian (`purgeWorkspace`) | Thêm `deleteFiles({prefix: 'workspaces/{wid}/'})` **trước** khi xóa tài liệu gốc (đứt giữa chừng thì lượt sau tìm thấy, như thứ tự hiện có) |
| Xóa tài khoản | `p_<uid>`: app xóa Firestore như hiện nay; Storage: `leaveAllWorkspaces`/bước xóa tài khoản gọi Function dọn `workspaces/p_<uid>/`; tệp người đó đã thêm vào không gian chung **ở lại** với không gian (thuộc về nhóm; `addedBy` giữ nguyên mã đã ẩn danh khi xóa tài khoản) |
| Thùng rác ghi chú | Tệp **giữ nguyên** khi ghi chú vào thùng rác (khôi phục phải còn); chỉ dọn khi xóa hẳn |
| Mồ côi (tải lên dở, `pending` quá 24 giờ) | Lịch hằng ngày xóa `pending` quá hạn và đối tượng không có siêu dữ liệu |
| Phía máy | Đã có `AttachmentCleanup` + Q232; thêm: khi bị mất quyền/đuổi, xóa kho tệp cục bộ của không gian đó |

## 9. Rủi ro và cách giảm

- **Ghi chú khóa:** tệp bị chặn ở app; nếu client lỗi đẩy nhầm thì Rules không cản được. Giảm: kiểm `isSyncExcluded` ngay trước bước (1) và có test; chấp nhận rủi ro còn lại, ghi rõ trong màn khóa ("khóa không phải mã hóa").
- **Lạm dụng:** App Check bắt buộc cho Storage (ARCHITECTURE mục 7), hạn mức theo không gian và theo người (Functions), tần suất `reserveAttachment` có giới hạn như `RATE_LIMITS`.
- **Nội dung độc hại / riêng tư:** chỉ xác thực loại theo phần mở rộng và `contentType` khai báo; **không quét virus** (ngoài phạm vi, nêu rõ cho người dùng khi mở tệp lạ). Tên tệp hiển thị luôn qua `cleanAttachmentName`.
- **Khóa ghi chú sau khi tệp đã lên:** tệp đã ở máy chủ không tự biến mất. Cần quyết (câu hỏi 9).
- **Chi phí đọc Rules:** mỗi lần ghi Storage tốn `firestore.get` (tối đa 2 lượt đọc Firestore tính phí); chấp nhận được ở quy mô tệp (ít hơn ghi chú rất nhiều).
- **Hai máy cùng thêm tên trùng:** tên hiển thị duy nhất theo ghi chú hiện xử lý ở máy; đồng bộ hai tên trùng thì hậu tố số (`uniqueAttachmentName`) áp ở máy kéo về, không đổi tên đối tượng Storage (đặt theo mã).

## 10. Chi phí ước tính (⚠ rất thô, cần đo)

Giả định 2.000 người dùng hoạt động, mỗi người trung bình 50 MB tệp, 1 GB tải xuống/tháng:

- Lưu trữ ≈ 100 GB × ~0,02–0,03 USD/GB/tháng ≈ **2–3 USD/tháng** (tăng tuyến tính theo dữ liệu).
- Băng thông ra ≈ 2 TB × ~0,12 USD/GB ≈ **~240 USD/tháng nếu không có đệm**: đây mới là khoản đáng kể, nên **tải theo yêu cầu + lưu đệm cục bộ** (mục 5) là quyết định về chi phí, không chỉ về trải nghiệm. Ước tính thực tế sau đệm thấp hơn nhiều (một tệp thường chỉ tải một lần mỗi máy).
- Thao tác (A/B class) và `firestore.get` trong Rules: nhỏ so với hai khoản trên.
- Ước lượng này **không chắc**; đặt cảnh báo ngân sách riêng cho Storage (ví dụ 20/50/100 USD) và đo lại sau lát đầu bằng dữ liệu thật của chủ dự án.

## 11. Các lát PR đề xuất (mỗi lát ≤ ~400 dòng đổi chính, `test:` trước `feat:`)

| Lát | Nhánh gợi ý | Nội dung | Chủ dự án |
|---|---|---|---|
| T1 | `feat/storage-rules-attachments` | `storage.rules` theo mục 7 + `permissions.json` mục `storage` + test ma trận trên Storage Emulator (job CI) | Đồng ý bật Storage; tạo bucket ở `asia-east1`; **deploy Storage Rules ngay khi bật** |
| T2 | `feat/functions-attachments` | Callable `reserveAttachment`, `removeAttachment`; trigger `onFinalize/onDelete`; hạn mức; Rules Firestore tập con `attachments` | deploy Functions |
| T3 | `feat/attachment-sync-model` | Siêu dữ liệu vào đồng bộ: PullEngine kéo `attachments`; cổng Firestore bỏ `attachment` khỏi `localOnlyEntities`; trạng thái `remote`/`uploading`; migration Drift nếu cần | — |
| T4 | `feat/attachment-upload` | Cổng Storage (thật + giả cho test), hàng đợi tải lên có thể tiếp tục, lùi dần, bỏ qua ghi chú khóa/chờ xóa, giao diện tiến độ và thử lại | — |
| T5 | `feat/attachment-download` | Tải theo yêu cầu, đệm cục bộ, dọn đệm, "Tệp ở máy khác" thay cho lỗi | — |
| T6 | `feat/attachment-cleanup-server` | Mở rộng `purgeNoteChildren`, `purgeWorkspace`, dọn tài khoản, lịch dọn mồ côi; test Emulator | deploy Functions |
| T7 | `test/attachment-journey` | Hành trình Emulator hai người dùng (tải lên, máy 2 tải về, viewer bị từ chối, chờ xóa chặn ghi, xóa ghi chú/không gian dọn tệp, mất mạng giữa chừng) + phần checklist QA | thử thật |
| T8 | `feat/attachment-quota-ui` | Hiện dung lượng đã dùng/giới hạn, công tắc chỉ-Wi-Fi | — |

Thứ tự: T1 → T2 → T3 → T4 → T5 ‖ T6 → T7 → T8. Mọi lát: không có `firebase deploy` trong PR; chủ dự án deploy và xác nhận bằng checklist.

## 12. Câu hỏi chờ chủ dự án quyết

| # | Câu hỏi | Khuyến nghị | Nếu chọn khác |
|---|---|---|---|
| 1 | Làm tệp đính kèm lên máy chủ ngay hay hoãn tiếp? | Làm sau khi R3 ổn định (T1/T2 trước), vì Blaze đã bật | Hoãn: giữ nguyên "chỉ ở máy này" và nói rõ trong app |
| 2 | Hạn mức dung lượng gói free | 1 GB không gian chung, 500 MB cá nhân, 20 tệp/ghi chú | Cao hơn: chi phí lưu trữ tăng tuyến tính, băng thông là rủi ro chính |
| 3 | Tải về theo yêu cầu (khuyến nghị) hay tự tải mọi tệp? | Theo yêu cầu, ảnh ≤ 1 MB tải trước | Tự tải: trải nghiệm "luôn có" nhưng tốn băng thông, dung lượng máy và tiền |
| 4 | Công tắc "chỉ Wi-Fi" mặc định bật hay tắt? | Tắt (tải lên mọi mạng), tôn trọng chế độ tiết kiệm dữ liệu | Bật: ít tốn dữ liệu di động, nhưng tệp lên chậm |
| 5 | Tệp người đã xóa tài khoản đã thêm vào không gian chung | Ở lại với không gian | Xóa theo người: mất tệp của nhóm |
| 6 | Có quét virus / giới hạn loại tệp chặt hơn không? | Không quét; giữ danh sách loại hiện có | Quét: cần dịch vụ thứ ba hoặc Extension, thêm chi phí |
| 7 | Ghi chú khóa có tệp: giữ nguyên "không rời máy" | Giữ nguyên (khớp ghi chú khóa) | Mã hóa phía client rồi mới tải lên: phức tạp, ngoài phạm vi |
| 8 | Ngân sách cảnh báo riêng cho Storage | 20 / 50 / 100 USD | Khác theo ngân sách |
| 9 | Khóa một ghi chú mà tệp của nó đã lên máy chủ thì làm gì? | Như nội dung ghi chú đã đồng bộ trước đó: giữ trên máy chủ, ngừng gửi thay đổi mới, và nói rõ ở màn khóa | Gỡ tệp khỏi máy chủ: các máy khác và thành viên khác mất tệp |

## 13. Ngoài phạm vi

Xem trước/chỉnh sửa tệp trong app, nén/đổi cỡ ảnh phía client (có thể là cải tiến sau: giảm cỡ ảnh cũng giảm băng thông), chia sẻ tệp ra ngoài app bằng liên kết công khai, quét nội dung, mã hóa đầu cuối.

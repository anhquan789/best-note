# Thiết kế R4: cùng sửa thời gian thực, bình luận, phiên bản, hiện diện (Q195)

> Chỉ tài liệu, **không có mã**. Nhánh `docs/r4-design` · 2026-12-25. Nối tiếp `docs/SYNC-DESIGN.md` (R2) và `docs/R3-DESIGN.md` (R3). Chủ dự án tự deploy Rules/Functions; agent không deploy. Chỗ ghi **"chờ Q196"** chỉ chốt được sau khi spike có số đo. Cuối tài liệu có bảng **"Cần chủ dự án quyết"** (mục 13).

## 1. Phạm vi và nguyên tắc

**Trong R4:** hai người trở lên sửa cùng một ghi chú và thấy chữ của nhau; ngoại tuyến rồi gộp; hiện diện; bình luận neo; lịch sử phiên bản; chuyển ghi chú `blocks[]` sang dạng mới và quay lui được.
**Ngoài R4:** con trỏ từng ký tự của người khác, đồng sửa lịch/việc/thư mục/mẫu (vẫn CAS như R2), đồng sửa ghi chú đang khóa, tệp đính kèm, thông báo đẩy (R5), mã hóa đầu-cuối.

Nguyên tắc:
1. **Drift vẫn là nguồn dữ liệu cục bộ.** Mất mạng vẫn soạn được; không phụ thuộc bộ đệm ngoại tuyến của Firestore.
2. **Không mất chữ.** Mọi đường lỗi (bị từ chối, mất quyền, dữ liệu hỏng, quay lui) đều giữ được nội dung ở máy.
3. **Rules là chốt chặn**, giao diện chỉ là tiện ích. Vai trò lấy từ `firebase/permissions.json`.
4. **Đổi dạng theo từng ghi chú, bật theo từng không gian**, không di cư hàng loạt.
5. **Thư viện CRDT nằm sau một giao diện trong app**, để đổi phương án (mục 2) mà không viết lại lưu trữ, Rules hay giao diện.

## 2. Hiện trạng đã kiểm (đọc mã trên `staging`)

| Thành phần | Hiện trạng | Hệ quả cho R4 |
|---|---|---|
| Nội dung ghi chú | `notes/{id}.blocks[]`, `format: blocksV1`, CAS theo `revision` | Cần dạng mới và đường lên/xuống |
| Rules `noteShape` | `format` chỉ nhận `blocksV1` | Phải mở thêm `yjsV1`; đồng thời cấm hạ dạng |
| Cổng đẩy | Tem `format: blocksV1` được ghi khi tạo và khi sửa **nội dung**; sửa thuộc tính (ghim, màu, thẻ) không ghi tem | App cũ sửa nội dung ghi chú đã lên `yjsV1` sẽ bị chặn đúng chỗ cần chặn (mục 9.3) |
| Kéo về | `pull_engine.dart` hỏi theo con trỏ `updatedAt`, giãn tối thiểu 1 phút; **không có listener** | Cùng sửa cần listener cho **ghi chú đang mở** |
| Gộp | `mergeThreeWay` theo khối; trùng khối thì người dùng chọn | Giữ cho `blocksV1` |
| Trình soạn | Tự viết, mỗi khối một `TextField` (không dùng flutter_quill/AppFlowy) | Ánh xạ tự nhiên: mỗi khối một văn bản CRDT |
| Rules `notes/{nid}/{sub}` | `updates` tạo nếu được sửa; `snapshots` chỉ đọc; `comments` ai không phải viewer cũng **tạo và sửa, kể cả bình luận của người khác** | Siết trước khi bật bình luận thật (mục 5) |
| Bình luận, phiên bản, hiện diện | Đã có mô hình thuần và màn hình, cổng thật chưa có | Nối cổng, không làm lại màn |

## 3. Mô hình bản cập nhật nhị phân trong Firestore

### 3.1 Cấu trúc tài liệu
```
workspaces/{wid}/notes/{nid}
    title, folderId, tags…            như cũ (CAS)
    format: 'blocksV1' | 'yjsV1'
    blocks[]                          với yjsV1 là BẢN CHIẾU để liệt kê, tìm, xuất, app cũ đọc
  state/base                          {data: bytes, v: int, updatedAt}       chỉ Functions ghi
  updates/{uid_clientId_seq}              {u: bytes, by: uid, at: serverTimestamp}  chỉ tạo, không sửa
  presence/{uid_clientId}             {s: 'viewing'|'typing', blockId?, at}
  comments/{commentId}                {threadId, blockId, quote, by, body, at, editedAt?, deleted?, resolvedBy?, resolvedAt?}
  snapshots/{sid}                     {blocks[], title, by, at, name?, kind: 'auto'|'named'|'preUpgrade'}
```

### 3.2 Nội dung trong tài liệu CRDT
Một mảng khối; mỗi khối là map `{id, kind, done, highlight, headerRow, cells}` cộng **văn bản CRDT** cho `text`, định dạng B/I/U là thuộc tính trên văn bản. Id khối giữ nguyên như `DocBlock.id` để bình luận và việc đang neo theo khối không đứt. Bảng ở R4 là **một giá trị, người ghi sau thắng** (gộp từng ô để sau). Tiêu đề không vào CRDT, giữ CAS.

### 3.3 Ghi và đọc
- **Ghi:** thay đổi cục bộ được gom rồi gộp thành **một** bản cập nhật: khi ngừng gõ ngắn hoặc tối đa `T` giây khi gõ liên tục (mặc định đề xuất `T = 2`; mục 12 cho thấy `T` quyết định phần lớn chi phí). Không ghi từng phím.
- **Id `uid_clientId_seq`:** gửi lại cùng bản không tạo bản thứ hai. Vì Rules cấm sửa, lần gửi lại sẽ bị từ chối; client đọc lại tài liệu đó và chỉ coi là thành công khi `u` **trùng từng byte** với bản mình gửi. Khác nội dung (trùng `clientId`, ví dụ khôi phục máy từ bản sao lưu) thì gửi lại với `clientId` mới, không bỏ bản chờ. Id gắn `uid` để người khác không chiếm trước id làm mất chữ của mình.
- **Đọc khi mở ghi chú:** nghe `updates/` và `state/base`. Áp một bản hai lần là vô hại (CRDT). Nghe cả hai để không hụt chữ khi đang tải mà Function vừa nén.
- **Đóng ghi chú:** gỡ listener. Danh sách ghi chú vẫn dùng đường kéo theo phút như hiện nay.
- **Giới hạn:** một bản cập nhật ≤ 200 KB (Rules kiểm; lớn hơn thì tách); `state/base` phải dưới 1 MiB (giới hạn tài liệu Firestore), app chặn ở ~700 KB và báo người dùng. Cỡ thực của trạng thái sau nhiều lần sửa: **chờ Q196**.

### 3.4 Bản chiếu `blocks[]`
Người đang sửa ghi lại `blocks[]` giãn cách (đề xuất 30 giây và khi đóng), qua đường CAS hiện có. Gặp xung đột thì **không** hỏi người dùng: đọc lại `revision` rồi ghi bản chiếu từ CRDT đã gộp. Bản chiếu có thể trễ vài chục giây; nguồn sự thật của ghi chú `yjsV1` là `state/base` + `updates/`.

## 4. Gộp/nén (`compactUpdates`)

| Cách kích hoạt | Ưu | Nhược |
|---|---|---|
| Trigger mỗi lần tạo `updates` | Tự động | Một lượt gọi mỗi bản cập nhật, cần thêm bộ đếm (thêm ghi) |
| Lịch quét định kỳ | Đơn giản | Đọc cả khi không cần; trễ |
| **Callable do client gọi khi thấy ≥ 100 bản hoặc ≥ 256 KB, cộng một lịch hằng ngày dọn sót** (đề xuất) | Chỉ chạy khi cần | Client độc hại gọi dồn: Function kiểm vai, kiểm ngưỡng thật, từ chối sớm |

Trong **một giao dịch**: đọc `state/base` và tối đa 400 bản cập nhật **hoặc 4 MB, tùy cái nào tới trước** (giữ giao dịch và bộ nhớ Function trong giới hạn), gộp bằng thư viện Node (`yjs`), ghi `state/base` (`v+1`), xóa **đúng những bản đã gộp**. Còn thừa thì lượt sau làm tiếp. Bản không giải mã được: chuyển sang `quarantine/` (chỉ Functions), ghi cảnh báo, không làm hỏng trạng thái. Đúng đắn không phụ thuộc thứ tự vì CRDT giao hoán và lũy đẳng; test phải chạy hai lượt nén đồng thời và client ghi xen giữa. Tương thích giữa thư viện ở app và `yjs` ở Function: **chờ Q196** (phương án 3 thì không cần thư viện này).

## 5. Quyền theo vai trong Rules

| Dữ liệu | Đọc | Ghi |
|---|---|---|
| `updates/{id}` | thành viên | tạo: owner/admin/editor (`canWrite`), đúng khóa `{u, by, at}`, `by == uid`, `at == request.time`, `u` là bytes ≤ 200 KB, id bắt đầu bằng `uid_` của chính người gửi; sửa: không; xóa: Functions |
| `state/base`, `quarantine` | `state`: thành viên; `quarantine`: không | chỉ Functions |
| `presence/{id}` | thành viên | tạo/sửa/xóa **của mình** (id bắt đầu bằng `uid_`), kể cả viewer (hiện "đang xem") |
| `comments/{id}` | thành viên | tạo: `canComment` và `by == uid`; sửa `body/deleted`: chỉ tác giả; sửa `resolvedBy/At`: mọi `canComment`; xóa cứng: không |
| `snapshots/{id}` | thành viên | tạo: `canWrite`, `by == uid`; sửa: chỉ `name` bởi người được sửa; xóa: Functions |
| `notes/{nid}.format` | | client không tự đổi `blocksV1` ⇄ `yjsV1`; ghi chú `yjsV1` chỉ nhận ghi giữ nguyên `yjsV1` hoặc không động tới nội dung |

Không gian đang chờ xóa (`deleteAt`): mọi ghi trên đều bị chặn như R3. Commenter và viewer **không** tạo được `updates`, nên không sửa được chữ dù app bị sửa đổi. Rules không đọc được nội dung nhị phân: một editor cố ý ghi rác vẫn qua được; app và Function phải bỏ qua bản lỗi thay vì sập.

Việc đi kèm: thêm các ô vào `permissions.json` và test ma trận; `purgeWorkspace` đã `recursiveDelete` nên bao cả nhánh con; **xóa hẳn một ghi chú** (tombstone) và **xóa tài khoản** phải dọn các nhánh con này (hiện Rules không cho client xóa chúng, nên cần Function).

## 6. Ngoại tuyến

- Bảng Drift mới: `collab_docs(workspace_id, note_id, state, base_version)` và `collab_pending(seq, workspace_id, note_id, update)`.
- Gõ ngoại tuyến: ghi vào hai bảng này và cập nhật khối trong DB để danh sách, tìm kiếm thấy ngay.
- Có mạng lại: gộp mọi bản chờ của một ghi chú thành một (hoặc vài bản ≤ 200 KB), đẩy, rồi nghe tiếp. Không có màn xung đột cho ghi chú `yjsV1`.
- **Bị hạ vai hoặc đuổi khi còn bản chờ:** đẩy nhận `permission-denied`; bản chờ **không bị xóa**, hiện ở Trung tâm đồng bộ với lựa chọn "Lưu thành ghi chú riêng". Việc gỡ dữ liệu nhóm khi bị đuổi (R3) phải chừa phần chờ này cho tới khi người dùng chọn. **Đây là điểm cần chủ dự án quyết** (mục 13 câu 6).
- Hai bên sửa cùng một chỗ: CRDT giữ cả hai đoạn chèn, có thể ra chữ xen nhau khó đọc; phiên bản tự động (mục 8) là đường lấy lại.

## 7. Hiện diện

`presence/{uid_clientId}`: nhịp 30 giây khi ghi chú đang mở và app ở tiền cảnh; đổi "đang gõ"/"đang xem" ghi ngay nhưng không quá 1 lần/10 giây; rời màn thì xóa. Người đọc bỏ mục cũ hơn 75 giây (dựa `at` của máy chủ). Chính sách TTL của Firestore dọn mục sót (chủ dự án bật ở Console; xóa TTL có tính phí). Dùng lại `presence.dart` (ngoại tuyến hoặc ghi chú khóa thì không hiện ai).

Realtime Database có `onDisconnect` và tính theo dung lượng tải thay vì số lượt đọc, hợp với ghi dày; đổi lại thêm một dịch vụ, một bộ Rules và một Emulator. Đề xuất: **Firestore trước**, đo, chỉ chuyển khi nhóm lớn làm hiện diện chiếm phần lớn chi phí.

## 8. Bình luận neo và lịch sử phiên bản

**Bình luận.** Giữ neo theo `blockId` + trích dẫn như `comments.dart` (khối bị xóa thì thành "mồ côi", đã có). Mỗi bình luận là **một tài liệu** (không gói cả luồng vào một mảng) để Rules chặn được việc sửa lời người khác. Neo tới đoạn chữ trong khối (vị trí tương đối CRDT) là việc sau, **chờ Q196**.

**Phiên bản.** Lưu `blocks[]` (không lưu trạng thái CRDT) nên đọc được bằng màn so sánh/khôi phục hiện có và không phụ thuộc thư viện.
- Tự động: người đang sửa tạo khi đóng ghi chú và mỗi 10 phút soạn, chỉ khi nội dung đổi; giữ 50 bản tự động gần nhất, bản đặt tên tối đa 20.
- Khôi phục: **tạo thay đổi CRDT mới** đưa nội dung về bản cũ (không viết lại lịch sử), đúng như `restoreVersion` hiện nay.
- Hai người cùng đóng có thể tạo hai bản giống nhau: bỏ qua nếu trùng nội dung bản mới nhất.

## 9. Chuyển `blocks[]` sang dạng mới, quay lui, sống chung

### 9.1 Nâng dạng
Nếu hai máy tự dựng tài liệu CRDT từ cùng `blocks[]`, nội dung sẽ **bị nhân đôi**. Vì vậy chỉ một nơi nâng: callable `upgradeNote(wid, nid)`, trong giao dịch: kiểm `format == blocksV1` và vai sửa, ghi `snapshots` loại `preUpgrade`, ghi `state/base` dựng từ `blocks[]`, đặt `format: yjsV1`, tăng `revision`. Gọi lại là không làm gì. Kích hoạt khi một người **mở để sửa** ghi chú trong không gian đã bật cộng tác; ngoại tuyến thì cứ sửa theo `blocksV1`.

**Thay đổi `blocksV1` còn chờ lúc ghi chú đã được nâng:** không đẩy đè. App so `baseDoc` với bản của mình theo khối (cùng logic `mergeThreeWay`), áp **phần khác** thành thay đổi CRDT. Khối hai bên cùng sửa thì giữ cả hai đoạn, không mất chữ.

### 9.2 Quay lui
Callable `downgradeNote`: dựng `blocks[]` từ `state/base` + `updates/` (không tin bản chiếu vì có thể trễ), đặt `format: blocksV1`, lưu một phiên bản, rồi xóa `state/` và `updates/`. Máy đang giữ bản chờ CRDT: đổi thành khối và đi đường gộp ba bên. `preUpgrade` là đường lui cuối cùng nếu bộ chuyển đổi có lỗi. Test bắt buộc: `blocks → CRDT → blocks` giữ nguyên mọi trường, với dữ liệu ngẫu nhiên seed cố định.

### 9.3 Sống chung
| Tình huống | Kết quả |
|---|---|
| Ghi chú `blocksV1` (mọi ghi chú cũ, không gian cá nhân, ghi chú khóa) | Như hiện nay, gồm gộp ba bên và màn xung đột |
| Ghi chú `yjsV1`, app mới | CRDT; không qua màn xung đột |
| App cũ đọc ghi chú `yjsV1` | Đọc bản chiếu `blocks[]` |
| App cũ sửa **nội dung** ghi chú `yjsV1` | Rules từ chối vì tem `blocksV1`; app cũ giữ chữ ở máy, báo bị từ chối |
| App cũ sửa **thuộc tính** (ghim, màu, thẻ, thùng rác) | Vẫn được (không mang tem) |

Công tắc: trường `collab: true` trên không gian, chỉ Function đổi (owner). Phát hành app hỗ trợ `yjsV1` **trước**, bật công tắc **sau**.

## 10. Phần chờ số đo của Q196

| Câu hỏi | Ảnh hưởng |
|---|---|
| Thư viện nào: `y_crdt`/FFI, Yjs trong WebView, hay Firestore + OT | Mục 3.2, 4, 6; lát L1, L2, L5 |
| IME Telex/VNI và tiếng Nhật khi có thay đổi từ xa chèn vào khối đang gõ | Cách nối `TextField`; có thể phải hoãn áp thay đổi từ xa tới khi hết `composing` |
| Cỡ bản cập nhật, cỡ trạng thái sau nhiều lần sửa | Ngưỡng nén, `T`, giới hạn 700 KB, chi phí lưu trữ |
| Tương thích trạng thái giữa thư viện app và `yjs` ở Function | `compactUpdates`, `upgradeNote` |
| Cỡ app tăng thêm, giấy phép, bảo trì | Quyết định chọn phương án |

**Phương án dự phòng (3, OT đơn giản):** `updates/` chứa danh sách thao tác theo khối với số thứ tự do giao dịch cấp; quyền, hiện diện, bình luận, phiên bản và chuyển dạng ở trên giữ nguyên, `format` đổi tên thành `opsV1`. Đổi lại: mỗi lần ghi cần giao dịch (thêm đọc), và phải tự viết hàm biến đổi.

## 11. Rủi ro

| Rủi ro | Mức | Giảm thiểu |
|---|---|---|
| Thư viện CRDT trên Dart chưa chín (hỏng dữ liệu, bỏ bảo trì) | Cao | Q196 đo trước; giao diện `CollabDoc` để thay; phiên bản lưu `blocks[]`; quay lui được |
| IME mất/lặp chữ khi áp thay đổi từ xa | Cao | Đo trên máy thật; không thay `TextEditingValue` khi đang `composing` |
| Nhân đôi nội dung khi nâng dạng | Cao | Chỉ Function nâng, giao dịch kiểm `format` |
| Chi phí đọc tăng theo số người mở | Trung bình | `T`, ngưỡng nén, chỉ nghe ghi chú đang mở, giới hạn số người sửa đồng thời (đề xuất 10), cảnh báo ngân sách |
| Editor ghi rác nhị phân hoặc gọi Function dồn | Trung bình | Rules giới hạn cỡ; cách ly bản lỗi; kiểm ngưỡng; giới hạn tần suất |
| Nén chạy đua làm hụt chữ | Trung bình | Giao dịch, xóa đúng bản đã gộp, nghe cả `base`; test đồng thời |
| Mất chữ khi bị đuổi lúc ngoại tuyến | Trung bình | Giữ bản chờ, cho lưu riêng |
| Bình luận/phiên bản lộ chữ đã xóa | Thấp | Nói rõ trong chính sách riêng tư; xóa hẳn ghi chú thì xóa nhánh con |
| Ghi chú lớn chạm 1 MiB | Thấp | Chặn ở 700 KB; chia khúc nếu số đo đòi hỏi |

## 12. Chi phí đọc/ghi trên Blaze

### 12.1 Giá dùng để tính
Nguồn: [Firestore pricing](https://cloud.google.com/firestore/pricing), đọc ngày 2026-12-25, **cột mặc định** của trang. Bản đọc được không ghi cột đó thuộc vùng nào, nên **chưa xác nhận là giá asia-east1**; chủ dự án chọn "Taiwan (asia-east1)" trên trang để đối chiếu. Nếu đơn giá gấp đôi thì mọi số tiền dưới đây gấp đôi.

| Mục | Giá (USD) | Miễn phí mỗi ngày |
|---|---|---|
| Đọc | 0,03 / 100.000 | 50.000 |
| Ghi | 0,09 / 100.000 | 20.000 |
| Xóa | 0,01 / 100.000 | 20.000 |

Theo cùng trang: listener tính một lượt đọc cho mỗi tài liệu mới/đổi; `get()` trong Rules tính thêm một lượt đọc cho mỗi tài liệu phụ thuộc mỗi yêu cầu, và listener bị tính lại khi kết quả cập nhật; listener nối lại sau hơn 30 phút (hoặc mỗi lần nối lại nếu tắt bộ đệm ngoại tuyến) tính như truy vấn mới.

### 12.2 Giả định cho một giờ cùng sửa (chưa đo)
3 người mở một ghi chú, cả 3 được sửa, mỗi người gõ 50% thời gian; `T = 2` giây; nhịp hiện diện 30 giây; bản chiếu 30 giây khi gõ; nén khi đủ 100 bản; 10 lượt mở ghi chú; Rules cần `get(members)` + `get(workspace)` cho mỗi lần ghi và (ước dè) 1 `get` cho mỗi lần listener nhận bản mới.

| Khoản | Phép tính | Đọc | Ghi | Xóa |
|---|---|---:|---:|---:|
| Ghi `updates` | 3 × (1800 s ÷ 2 s) = 2.700 bản; Rules 2 × 2.700 | 5.400 | 2.700 | |
| Người khác nhận | 2.700 × 2; Rules thêm 2.700 × 2 | 10.800 | | |
| Hiện diện | ghi 3 × 120 = 360; Rules 720; nhận 720 + Rules 720 | 2.160 | 360 | |
| Bản chiếu | 180 giao dịch (đọc 180, Rules 360), người khác kéo ≤ 180 | 720 | 180 | |
| Nén | 27 lượt × (101 đọc + 3 người nhận `base`) | 2.808 | 27 | 2.700 |
| Mở ghi chú | 10 × ≤ 101 | 1.010 | | |
| **Tổng** | | **22.898** | **3.267** | **2.700** |

Tiền: 22.898 × 0,03 ÷ 100.000 = 0,0069; 3.267 × 0,09 ÷ 100.000 = 0,0029; 2.700 × 0,01 ÷ 100.000 = 0,0003. **Tổng ≈ 0,010 USD/giờ-phiên** (chưa trừ hạn mức miễn phí).

### 12.3 Độ nhạy

| Kịch bản | Đọc / Ghi mỗi giờ | USD mỗi giờ-phiên |
|---|---|---|
| Gốc (3 người, `T`=2) | 22.898 / 3.267 | 0,010 |
| `T` = 5 giây | ≈ 11.500 / 1.630 | 0,005 |
| 10 người mở, 3 người gõ, `T`=2 | ≈ 83.000 / 4.100 | 0,029 |

Quy mô (30 ngày, kịch bản gốc; 3 người/phiên): 200 người cùng sửa 30 phút/ngày ≈ 33 giờ-phiên/ngày ≈ **10 USD/tháng**; 2.000 người mỗi người 1 giờ/ngày ≈ 667 giờ-phiên/ngày ≈ **200 USD/tháng**. Hạn mức miễn phí (tính theo project) chỉ đủ khoảng **2 giờ-phiên/ngày** vì lượt đọc.

Ngoài Firestore: Function nén vài chục lượt/giờ-phiên, nằm trong mức miễn phí của Cloud Run ở quy mô nhỏ; lưu trữ phiên bản 50 bản × 20 KB ≈ 1 MB mỗi ghi chú sửa nhiều; dữ liệu truyền ra vài MB mỗi giờ-phiên (10 GiB/tháng đầu miễn phí). Sau lát L9 phải **đo thật** ở Console → Usage và sửa bảng này.

## 13. Cần chủ dự án quyết

| # | Câu hỏi (phương án) | Khuyến nghị | Hệ quả nếu khác |
|---|---|---|---|
| 1 | Thư viện: Yjs Dart/FFI, Yjs trong WebView, hay Firestore + OT | **Quyết sau báo cáo Q196** | Chọn trước khi đo: nguy cơ viết lại lát soạn thảo |
| 2 | Phạm vi: chỉ không gian chung, hay cả không gian cá nhân | **Chỉ không gian chung** | Cả cá nhân: nhiều máy của một người gộp mượt hơn nhưng tốn đọc/ghi cho mọi người dùng |
| 3 | `T` (độ trễ gom trước khi ghi) | **2 giây**, xem lại sau khi đo | 5 giây: chi phí giảm khoảng một nửa, người kia thấy chữ chậm hơn |
| 4 | Số người sửa đồng thời tối đa mỗi ghi chú | **10** (người thêm vào chỉ xem) | Không giới hạn: chi phí đọc tăng theo số người nhân số bản |
| 5 | Hiện diện trên Firestore hay Realtime Database | **Firestore** | RTDB: rẻ hơn khi đông, thêm một dịch vụ phải cấu hình và kiểm |
| 6 | Bị đuổi khi còn chữ chưa đẩy | **Cho lưu thành ghi chú riêng** | Xóa luôn: kín hơn cho nhóm, mất chữ người dùng đã gõ. Cho lưu: người bị đuổi giữ được một bản nội dung nhóm |
| 7 | Giữ bao nhiêu phiên bản tự động | **50** | Ít hơn: rẻ, khó lấy lại; nhiều hơn: tốn lưu trữ |
| 8 | Bật cộng tác | **Theo từng không gian, owner bật** | Bật hết: app cũ trong nhóm bị chặn sửa nội dung ngay |

## 14. Chia lát PR

Mỗi lát có test đỏ trước; `feat/*` sửa `app/lib` kèm `docs/features/<tên>/`.

| Lát | Nhánh gợi ý | Nội dung | Phụ thuộc | Chủ dự án |
|---|---|---|---|---|
| S | `test/r4-editor-spike` (nháp) | Q196: ba phương án, số đo, khuyến nghị | — | Thử IME trên máy thật, chọn phương án |
| L1 | `feat/r4-collab-core` | Giao diện `CollabDoc`, ánh xạ khối, `blocks ⇄ CRDT`, áp khác biệt của bản chờ cũ; thuần Dart | S | — |
| L2 | `feat/r4-collab-store` | Bảng Drift, bản chờ, gom/gộp | L1 | — |
| L3 | `feat/r4-rules` | Rules + `permissions.json` mục 5, cấm hạ dạng, siết bình luận | S | **deploy Rules** |
| L4 | `feat/r4-functions` | `upgradeNote`, `downgradeNote`, `compactUpdates`, dọn nhánh con, bật `collab` | L1, L3 | **deploy Functions** |
| L5 | `feat/r4-live-editing` | `DocStore.watch`, đẩy/nhận, nối trình soạn và IME, bản chiếu (sau công tắc, mặc định tắt) | L2, L4 | — |
| L6 | `feat/r4-presence` | Cổng hiện diện thật | L3 | bật TTL |
| L7 | `feat/r4-comments` | Cổng bình luận thật (làm được cả với `blocksV1`) | L3 | — |
| L8 | `feat/r4-versions` | Cổng phiên bản thật (làm được cả với `blocksV1`) | L3 | — |
| L9 | `test/r4-journey` | Emulator hai người: cùng sửa, ngoại tuyến, đổi vai, nâng rồi quay lui; checklist máy thật; đo chi phí | L5–L8 | thử thật, bật công tắc |

L7 và L8 không phụ thuộc thư viện CRDT nên làm trước được nếu Q196 kéo dài.

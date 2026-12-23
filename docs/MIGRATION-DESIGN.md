# Thiết kế: dữ liệu tạo khi chưa đăng nhập, khi đăng nhập lần đầu (Q170)

> Chỉ tài liệu, **không có mã**. Nhánh `docs/local-data-migration-design` · 2026-12-21. Nối tiếp `docs/SYNC-DESIGN.md` (mục 4, 7). Điểm cuối tài liệu có bảng **"Cần chủ dự án quyết"**.

## 1. Vấn đề và hiện trạng

Người dùng có thể dùng app **chưa đăng nhập** ("Dùng trên máy này"): dữ liệu nằm trong tệp SQLite `best_note.sqlite` (DB `local`). Khi đăng nhập, app mở DB **riêng của tài khoản** `best_note_<uid mã hóa>.sqlite` (SYNC-DESIGN lát 0, quyết định mục 7.8). Hệ quả đã kiểm bằng đọc mã:

| Sự kiện | Hiện trạng | Nơi trong mã |
|---|---|---|
| Chưa đăng nhập | `currentUserIdProvider` = `'local'`, mở `best_note.sqlite` | `database_providers.dart`, `database_file_name.dart` |
| Đăng nhập lần đầu | Mở DB mới (rỗng) của tài khoản; **dữ liệu `local` nằm nguyên ở tệp cũ, không chuyển, không hỏi, không có cách mở lại** từ giao diện | như trên |
| Đồng bộ | Mặc định tắt, hỏi một lần; chỉ chạy khi đăng nhập thật + đồng ý + bật (`syncBlockProvider`) | `sync_providers.dart` |
| Ghi chú khóa | Không bao giờ lên máy chủ (`syncExcludedProvider` tra theo mã ghi chú trong cài đặt khóa trên máy) | `sync_providers.dart` |
| Đăng xuất | Chưa thấy mã xóa tệp DB của tài khoản (DB theo `uid` vẫn còn trên máy). **Chuỗi "Dữ liệu trên máy sẽ được xóa khỏi thiết bị này" ở màn đăng xuất có thể không đúng thực tế: cần kiểm** (xem mục 7, câu hỏi 6) | `logout*` trong ARB; không thấy lệnh xóa |

Người dùng thật sẽ thấy: "tôi dùng app một tuần rồi đăng nhập, mọi ghi chú biến mất" (thực ra còn ở tệp `local`). Đây là rủi ro mất niềm tin lớn nhất trước khi phát hành.

## 2. Ràng buộc đã chốt (SYNC-DESIGN §7, 16/12/2026)

Không Blaze/Functions (phương án B, Spark); ghi chú khóa **không** đồng bộ; đồng bộ mặc định **tắt và hỏi một lần**; DB tách theo `uid`; vùng `asia-east1`; tệp đính kèm hoãn; agent không deploy Rules.

## 3. Dữ liệu cần xét và các điểm kỹ thuật chung

**Bảng dữ liệu của DB `local`** (`tables.dart`): thư mục, thẻ, ghi chú + khối + liên kết thẻ, mẫu, sự kiện, liên kết sự kiện–ghi chú, **tệp đính kèm (tệp cục bộ)**, việc; ngoài ra hàng đợi `outbox`, con trỏ kéo, nhật ký đồng bộ (không chuyển). Thành viên (`members`) không chuyển (phía tài khoản tự có chủ sở hữu).

**3.1 Mã (id).** Mọi bản ghi dùng UUID do máy khách cấp, và đường dẫn trên máy chủ là `workspaces/p_<uid>/<bộ>/<id>` nên **cùng một mã ở hai tài khoản khác nhau không bao giờ đụng nhau trên máy chủ**. Hai cách:
- *Giữ mã*: tạo bằng `create` với mã cũ. `create` của repository đã **idempotent theo mã** (gặp mã có rồi thì không ghi đè), nên chuyển lại sau khi bị ngắt giữa chừng **không tạo trùng**; mọi liên kết (`noteId` của việc, liên kết sự kiện–ghi chú, thẻ, thư mục, cài đặt khóa, nhắc giờ) **giữ nguyên, không phải ánh xạ lại**.
- *Mã mới*: phải ánh xạ lại mọi liên kết trên (dễ sót, nhất là `noteId` trong việc và cài đặt khóa theo mã ghi chú); chuyển lại sau khi ngắt sẽ **tạo bản sao thứ hai**, trừ khi lưu bảng ánh xạ bền.
Khuyến nghị: **giữ mã** (khác gợi ý "mã mới" trong ticket; lý do trên). Rủi ro "trùng mã" khi giữ mã chỉ xảy ra trong **cùng một tài khoản** khi hai máy cùng chuyển dữ liệu `local` của riêng mình: UUID khác nhau nên **không trùng mã, chỉ có thể trùng nội dung** (mục 4.A, rủi ro R3). Riêng ghi chú hằng ngày có mã theo ngày (`daily-<ngày>`), hai máy cùng có thì đi vào luồng xung đột ghi chú sẵn có (đã có test, PR #504).

**3.2 Ghi chú khóa.** Phải **bị bỏ qua** khi chuyển (không gửi nội dung lên máy chủ) và **ở lại máy này** với nhãn "Chỉ ở máy này". Vì DB tài khoản là tệp khác, ghi chú khóa phải được **sao sang DB tài khoản dạng cục bộ không gửi** (cùng mã, cài đặt khóa giữ nguyên) hoặc ở lại DB `local` (khi đó người dùng không thấy nó trong tài khoản). Cần quyết (câu hỏi 3).

**3.3 Tệp đính kèm.** Chưa đồng bộ (cần Storage/Blaze, hoãn). Phải nói rõ với người dùng: ảnh/tệp **chỉ ở máy này**; bản ghi đính kèm và tệp cục bộ nên sao cùng ghi chú nhưng không gửi.

**3.4 Trường "tác giả".** Dữ liệu `local` ghi `authorId`/`deletedBy`/`createdBy` = `'local'` (và `assigneeId`). Khi chuyển phải đổi thành `uid` tài khoản (Rules ép `updatedBy == request.auth.uid`, do máy chủ đóng dấu; các trường trong nội dung nên là `uid` để người khác thấy đúng tác giả).

**3.5 Hạn mức Spark** (≈ 20.000 lần ghi/ngày, 50.000 lần đọc/ngày cho cả project dev). Mỗi bản ghi ≈ 1 lần ghi (ghi chú = 1 tài liệu chứa khối). Người dùng có 500 ghi chú + 2.000 việc + 300 sự kiện ≈ 2.800 lần ghi: chiếm ~14% hạn mức ngày của **toàn project**. Hậu quả: (a) chuyển **theo lô nhỏ** và có thể dừng khi chạm hạn mức rồi tiếp ngày sau (outbox đã có thử lại/backoff); (b) với dev (một project cho mọi người thử) cần giới hạn lượt chuyển/người; (c) không có số liệu thật của người dùng, ước lượng trên chỉ để lập kế hoạch.

**3.6 Cơ chế sẵn có để dùng lại.** Chuyển = với mỗi bản ghi trong DB `local`, gọi đúng các repository hiện có của **DB tài khoản** (để bản ghi vào Drift **và** vào outbox như thao tác bình thường), chứ **không** ghi thẳng Firestore: nhờ vậy mọi bảo đảm hiện có giữ nguyên (CAS theo revision, idempotent theo `opId`, Rules, xung đột, thử lại, tắt/bật đồng bộ). Nếu đồng bộ đang tắt, bản ghi vẫn vào DB tài khoản và nằm trong outbox chờ (đúng ý "dữ liệu luôn an toàn trên máy").

## 4. Các phương án

### A. Hỏi một lần: "Đưa dữ liệu trên máy này vào tài khoản?" rồi sao chép qua outbox (khuyến nghị, kèm một phần của C)
**Luồng:** đăng nhập lần đầu trên máy, DB `local` có dữ liệu → hộp hỏi: *"Trên máy này có N ghi chú, M việc, K sự kiện tạo khi chưa đăng nhập. Đưa vào tài khoản của bạn?"* với **Đưa vào** / **Để sau** / **Không đưa** (mô tả hệ quả từng nút). Chọn Đưa vào → tiến trình, rồi tóm tắt ("Đã đưa N ghi chú; X ghi chú khóa ở lại máy này"). **Hoàn tác** (trong một khoảng, ví dụ 7 ngày): hộp "Hoàn tác việc đưa dữ liệu" xóa các bản ghi đã đưa bằng thao tác xóa thông thường (qua thùng rác/outbox), chỉ với bản ghi **chưa bị sửa sau khi đưa**.
**Rủi ro:**
- R1 *Dữ liệu lẫn giữa hai tài khoản dùng chung máy*: tài khoản B đăng nhập sau A cũng được hỏi đưa dữ liệu `local` (là dữ liệu của người khác). Giảm: sau khi đưa/không đưa, đánh dấu DB `local` **"đã xử lý cho tài khoản X"** (băm của uid, không lưu uid thô trong tệp cài đặt) và **không hỏi lại tài khoản khác**; hộp hỏi nói rõ "dữ liệu tạo trên máy này khi chưa đăng nhập".
- R2 *Hỏi lại mỗi lần* nếu người dùng đăng xuất rồi lại dùng `local`: chỉ hỏi khi `local` có **bản ghi mới kể từ lần xử lý trước**.
- R3 *Trùng nội dung* khi hai máy của cùng người cùng đưa dữ liệu `local` của riêng mình (UUID khác → hai ghi chú giống nhau): chấp nhận, không dedupe tự động (không đoán ý người dùng); có thể gợi ý "xem ghi chú trùng" sau.
- R4 *Ghi chú khóa*: bỏ qua gửi (mục 3.2); hiện danh sách "X ghi chú khóa ở lại máy này".
- R5 *Hạn mức Spark* (mục 3.5): chuyển theo lô, tiếp tục khi có thể; hiển thị tiến độ thật, không giả "đã xong".
- R6 *Ngắt giữa chừng* (tắt app, mất mạng): tiến độ lưu bền; `create` idempotent theo mã nên chạy lại an toàn.
- R7 *Tệp đính kèm* không lên máy chủ (mục 3.3): thông báo rõ.
- R8 *Dữ liệu hỏng/không đọc được trong `local`*: bỏ qua bản ghi đó, đếm và báo; không chặn cả lượt.
**Tác động Rules:** **không đổi** (dùng đúng đường ghi bình thường của ghi chú, sự kiện, việc, thẻ, mẫu, thư mục, liên kết). Không cần deploy lại Rules.
**Test cần:** đơn vị (đọc `local` → ghi qua repository tài khoản, giữ mã, đổi tác giả, bỏ ghi chú khóa, bỏ trống DB), idempotent khi chạy lại, ngắt giữa chừng rồi tiếp, hai tài khoản lần lượt (không hỏi lại), hạn mức (giả lập `resource-exhausted`), Emulator có Rules thật (hành trình: dùng local → đăng nhập → đưa vào → máy thứ hai kéo về đủ), giao diện (hộp hỏi, tiến độ, tóm tắt, hoàn tác, chữ 200%), ba ngôn ngữ.
**Ước lượng:** 4 PR (mục 6).

### B. Tự động (không hỏi)
**Luồng:** đăng nhập lần đầu thì tự đưa toàn bộ dữ liệu `local` vào tài khoản.
**Rủi ro:** mọi rủi ro của A, **nặng hơn**: (R1) người thứ hai dùng chung máy **tự động nhận dữ liệu của người đầu**, vi phạm tinh thần "DB tách theo tài khoản" và có thể lộ dữ liệu riêng tư; (đồng ý) tự đẩy nội dung lên Google Cloud mà người dùng chưa quyết định **trái quyết định mục 7.5** ("đồng bộ mặc định tắt và hỏi một lần"); (hạn mức) đẩy hàng loạt không báo trước; không có điểm hoàn tác hợp lý. Ưu điểm: không thêm màn, ít PR.
**Rules:** không đổi. **Test:** như A trừ giao diện hỏi. **Ước lượng:** 2 PR. **Không khuyến nghị.**

### C. Không chuyển, nhưng giữ và cho xuất/mở lại
**Luồng:** đăng nhập lần đầu: DB `local` vẫn nguyên; trong Cài đặt có mục **"Dữ liệu trên máy này (chưa đăng nhập)"**: *Xuất* (tệp, ví dụ JSON/Markdown) và *Mở lại* ở chế độ chỉ đọc hoặc *Đưa vào tài khoản* sau này (khi đó thành A, nhưng người dùng chủ động).
**Rủi ro:** người dùng không thấy mục này nên vẫn tưởng mất dữ liệu (cần nhắc một lần sau đăng nhập); hai nguồn dữ liệu trong app gây rối; "mở lại chỉ đọc" cần một chế độ mới (đọc DB khác) nên **không rẻ**; R1 vẫn có nếu cho đưa vào tài khoản.
**Rules:** không đổi. **Test:** xuất/đọc lại, chỉ đọc, không rò sang tài khoản. **Ước lượng:** 3 PR (xuất, mục Cài đặt + nhắc một lần, mở lại chỉ đọc).

### So sánh

| Tiêu chí | A. Hỏi rồi đưa vào | B. Tự động | C. Giữ + xuất/mở lại |
|---|---|---|---|
| Người dùng mới không mất dữ liệu | Có (nếu chọn Đưa vào) | Có | Phải tự tìm mục |
| Hợp quyết định "đồng bộ hỏi một lần" | **Có** | Không | Có |
| Lộ dữ liệu giữa hai tài khoản dùng chung máy | Thấp (đánh dấu đã xử lý) | **Cao** | Thấp |
| Ghi chú khóa | Ở lại máy (rõ ràng) | Ở lại máy | Ở lại máy |
| Hạn mức Spark | Kiểm soát được (lô, dừng/tiếp) | Khó kiểm soát | Không dùng thêm |
| Hoàn tác | Có (7 ngày, bản ghi chưa sửa) | Khó | Không cần (không chuyển) |
| Đổi Rules | Không | Không | Không |
| Số PR | 4 | 2 | 3 |

## 5. Khuyến nghị

**Chọn A**, kèm hai thứ lấy từ C vì rẻ và an toàn: (1) nút **Để sau / Không đưa** **không xóa** DB `local` (vẫn còn tệp); (2) mục Cài đặt **"Dữ liệu trên máy này (chưa đăng nhập)"** cho phép **đưa vào sau** (tái dùng đúng luồng A). Còn lại cho đợt sau: *xuất tệp* và *mở lại chỉ đọc* của C.
Chi tiết khuyến nghị: giữ mã; ghi chú khóa ở lại máy; đổi tác giả `local` → `uid`; chuyển theo lô và tiếp tục được; đánh dấu "đã xử lý" để không hỏi tài khoản khác; hoàn tác 7 ngày cho bản ghi chưa sửa; không đổi Rules.

## 6. Nếu chọn khuyến nghị: các lát PR (mỗi lát ≤ 1–3 màn hoặc một khối logic)

| Lát | Nhánh gợi ý | Nội dung | Rules |
|---|---|---|---|
| M1 | `feat/local-migration-core` | Bộ chuyển `LocalDataMigrator` (đọc `local` → repository của DB tài khoản; giữ mã, đổi tác giả, bỏ ghi chú khóa, bỏ qua bản hỏng, theo lô, tiến độ bền, idempotent) + dấu "đã xử lý" của DB `local`. TDD đầy đủ, chưa có giao diện | Không |
| M2 | `feat/local-migration-prompt` | Hộp hỏi sau đăng nhập lần đầu, tiến độ, tóm tắt; chọn Để sau/Không đưa; vi/en/ja; chữ 200%; ảnh sáng/tối | Không |
| M3 | `feat/local-migration-settings` | Mục Cài đặt "Dữ liệu trên máy này" (đưa vào sau), hoàn tác 7 ngày, xử lý hạn mức (dừng/tiếp) | Không |
| M4 | `test/local-migration-journey` | Hành trình Emulator có Rules thật (local → đăng nhập → đưa vào → máy 2 kéo về; hai tài khoản lần lượt) + cập nhật `docs/qa/REAL-SYNC-CHECKLIST.md` | Không |

Điều kiện trước: sửa/kiểm câu hỏi 6 (đăng xuất có xóa DB không), vì nó quyết định "dữ liệu `local`" còn tồn tại hay đã bị xóa khi người dùng đăng xuất.

## 7. Cần chủ dự án quyết

| # | Câu hỏi | Khuyến nghị | Hệ quả nếu khác |
|---|---|---|---|
| 1 | Chọn phương án nào (A/B/C)? | **A** (hỏi một lần rồi đưa vào), giữ dữ liệu `local` khi chọn "Để sau/Không" | B: người thứ hai dùng chung máy tự nhận dữ liệu của người đầu và trái quyết định 7.5; C: người dùng dễ tưởng mất dữ liệu |
| 2 | Giữ mã cũ hay cấp mã mới khi đưa vào? | **Giữ mã** (chuyển lại không trùng, liên kết giữ nguyên) | Mã mới: phải ánh xạ liên kết, dễ sót, chuyển lại có thể nhân đôi; tốn thêm ≥ 1 PR |
| 3 | Ghi chú khóa của `local` khi vào tài khoản | **Sao sang DB tài khoản dạng "chỉ ở máy này"** (không gửi) | Để lại ở `local`: người dùng đăng nhập sẽ không thấy ghi chú khóa của mình, dễ hoảng |
| 4 | Khi nào hỏi lại? | Chỉ khi `local` có bản ghi **mới** từ lần xử lý trước, và **không** hỏi tài khoản khác sau khi đã xử lý | Hỏi mỗi lần đăng nhập: phiền; không đánh dấu: lộ dữ liệu giữa tài khoản |
| 5 | Hoàn tác bao lâu? | 7 ngày, chỉ bản ghi chưa sửa | Không hoàn tác: giảm 1 PR nhưng người dùng lỡ bấm không cứu được; vô hạn: giữ dữ liệu cũ quá lâu |
| 6 | **Đăng xuất có xóa dữ liệu trên máy không?** (màn đăng xuất đang ghi "Dữ liệu trên máy sẽ được xóa khỏi thiết bị này" nhưng chưa thấy mã xóa tệp DB) | Chốt hành vi mong muốn và sửa chuỗi hoặc mã cho khớp trước khi làm M1 | Không chốt: người dùng bị nói sai về dữ liệu của mình |
| 7 | Hạn mức khi có người dùng thật | Chuyển theo lô, dừng/tiếp khi chạm hạn mức; đặt giới hạn lượt chuyển/người ở dev | Không giới hạn: một người có dữ liệu lớn có thể làm hết hạn mức ngày của cả project dev |
| 8 | Tệp đính kèm trong `local` | Sao bản ghi + tệp cục bộ, **không gửi** (chờ Storage/Blaze), báo rõ | Bỏ không sao: mất ảnh/tệp khi đưa vào tài khoản |

## Quyết định của chủ dự án (24/12/2026)

Chủ dự án chốt **cả 8 câu ở mục 7 theo cột "Khuyến nghị"**: phương án A (hỏi một lần rồi đưa vào, "Để sau/Không" không xóa DB `local`); giữ mã cũ; ghi chú khóa sao sang tài khoản dạng "chỉ ở máy này"; chỉ hỏi lại khi `local` có bản ghi mới và không hỏi tài khoản khác sau khi đã xử lý; hoàn tác 7 ngày cho bản ghi chưa sửa; câu 6 (đăng xuất có xóa dữ liệu máy không): chốt hành vi và sửa chuỗi hoặc mã cho khớp trước khi làm M1; chuyển theo lô, dừng/tiếp khi chạm hạn mức, có giới hạn lượt chuyển ở dev; tệp đính kèm sao bản ghi và tệp cục bộ, không gửi, báo rõ. Các lát M1–M4 được phép bắt đầu sau khi xử lý điều kiện câu 6.

## 8. Ngoài phạm vi
Xuất tệp và "mở lại chỉ đọc" (C đầy đủ), gộp ghi chú trùng giữa hai máy, chuyển từ tài khoản này sang tài khoản khác, tệp đính kèm lên Storage, nhập dữ liệu từ app khác.

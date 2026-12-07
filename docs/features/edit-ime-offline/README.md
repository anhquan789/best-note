# Gõ tiếng Việt/Nhật (IME) và sửa ngoại tuyến rồi gộp

> Nhánh: `feat/edit-ime-offline` · Ngày: 2026-12-07 · PR: xem PR của nhánh này

Mã màn hình: `SCR-EDIT-IME` (gõ tiếng Việt/Nhật), `SCR-EDIT-OFFLINE` (sửa ngoại tuyến rồi gộp: mặc định, xung đột, đã gộp). Hàng đợi Q51, lát 2 của WP-07 (ưu tiên Must).

## Mục tiêu
Gõ tiếng Việt (Telex/VNI) và tiếng Nhật không bị phá giữa chừng, và hai người cùng sửa một ghi chú khi mất mạng thì gộp lại theo khối mà không mất chữ của bên nào.

## Cách hoạt động
- **Vùng đang soạn (composing)** — `app/lib/data/editing/composing.dart` (logic thuần):
  - `allowAutoFormat` / `allowAutosave`: đang soạn thì KHÔNG tự định dạng, KHÔNG lưu tự động.
  - `applyRemoteEdit`: đồng đội sửa lúc bạn đang soạn — chèn/xóa TRƯỚC vùng thì áp dụng và dời vùng đúng, SAU vùng thì áp dụng và giữ vùng, cắt ngang/nằm trong vùng thì HOÃN (văn bản và vùng soạn giữ nguyên). Vị trí ngoài biên được chặn.
  - `UndoHistory`: cả một lần soạn (nhiều lần bộ gõ đổi chữ) chỉ là MỘT bước hoàn tác, chốt khi soạn xong; hoàn tác lúc soạn dở bỏ phần soạn.
- **Trình soạn thảo thật**: `EditorNotifier.setText(..., composing: true)` hoãn lưu tự động khi bộ gõ đang soạn (chữ vẫn vào ngay trên màn hình, không mất); soạn xong thì lưu theo nhịp thường, và nếu bộ gõ không báo kết thúc thì vẫn lưu sau `composeMaxDefer` (3 giây). Trang soạn truyền trạng thái composing của `TextEditingController`.
- **Gộp ngoại tuyến** — `app/lib/data/sync/three_way_merge.dart` (`mergeThreeWay`, dùng chung `MergeResult`/`applyMerge` có sẵn): có bản gốc chung nên khối chỉ một bên sửa → lấy bản đã sửa; hai bên sửa giống nhau → không xung đột; hai bên sửa khác nhau cùng một khối → xung đột để chọn "Giữ của tôi / Giữ của Linh / Giữ cả hai"; một bên xóa khối mà bên kia không đụng tới → xóa, bên kia có sửa → GIỮ (không mất chữ); tiêu đề chỉ xung đột khi cả hai đổi khác nhau.
- **Màn "Thử gõ tiếng Việt và tiếng Nhật"** (`/settings/ime`): ô gõ bằng bàn phím thật, nhật ký vùng đang soạn ("Đang soạn [a–b]", "Soạn xong"), nút "Linh gõ chen vào trước" chứng minh vùng soạn dời đúng; người chỉ có quyền xem không mở được bàn phím; ngoại tuyến có ghi chú và vẫn dùng được.
- **Màn "Thử sửa ngoại tuyến rồi gộp"** (`/settings/merge-lab`): chọn tình huống (hai khối khác nhau / cùng một khối) → ngoại tuyến có hàng đợi → "Có mạng — gộp" → đã gộp hoặc xung đột để chọn → "Hoàn tất gộp" → bản đã gộp; "Thử lại từ đầu". Dùng logic gộp thật.
- Lối vào: Cài đặt → Hỗ trợ → hai mục "Thử …".

## Ảnh chụp
![Gõ IME (sáng)](screenshots/ime-light.png)
![Gõ IME (tối)](screenshots/ime-dark.png)
![Gộp: mặc định/ngoại tuyến (sáng)](screenshots/offline-light.png)
![Gộp: mặc định/ngoại tuyến (tối)](screenshots/offline-dark.png)
![Gộp: xung đột (sáng)](screenshots/conflict-light.png)
![Gộp: xung đột (tối)](screenshots/conflict-dark.png)
![Gộp: đã gộp (sáng)](screenshots/merged-light.png)
![Gộp: đã gộp (tối)](screenshots/merged-dark.png)

## Kiểm thử
- `app/test/edit_ime_offline/composing_test.dart`, `three_way_merge_test.dart`, `editor_composing_test.dart` (viết trước, đỏ rồi xanh): vùng soạn không bị tự định dạng/lưu/hoàn tác/sửa từ xa làm hỏng; hai khối khác nhau gộp không mất chữ; cùng khối thì xung đột và chọn được; xóa vs sửa; tiêu đề; notifier hoãn lưu khi soạn.
- `ime_lab_page_test.dart`, `merge_lab_page_test.dart`: nhật ký composing, chèn phía trước dời vùng, quyền chỉ xem, ngoại tuyến, đủ ba trạng thái, chữ 200% và giao diện tối không tràn.

## Ghi chú / việc còn lại
- Mô phỏng bộ gõ Telex/VNI/romaji trong app (như prototype) chưa làm: màn thử dùng bộ gõ thật của máy. Chưa có hộp thoại "quyền bị đổi lúc offline" và mô phỏng tắt/mở app.
- `applyRemoteEdit` và `UndoHistory` mới có test thuần; việc nối chúng vào đường nhận sửa đồng thời của trình soạn thảo thật (hiện chưa có kênh sửa theo thời gian thực) sẽ làm cùng lát hiện diện/đồng bộ.
- Gộp ba bên chưa được nối vào luồng đồng bộ thật (hiện vẫn dùng `mergeDocuments` hai bên khi gặp xung đột lúc lưu); cần lưu bản gốc chung trong outbox.
- Hai màn thử đặt trong `features/settings` để tuân thủ quy tắc feature không import feature khác.

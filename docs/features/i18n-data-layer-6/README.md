# Q61 lát 6: nhãn thời gian ghi chú là giá trị có kiểu (`NoteTime`)

> Nhánh: `feat/i18n-data-layer-6` · Ngày: 2026-12-10 · PR: xem PR của nhánh này

Lát 6 của Q61 (sau #251, #253, #255, #257, #259): phần "`noteTimeText` đổi từ tra bảng theo chữ sang mã/giá trị có kiểu".

## Vấn đề trước đó
`formatNoteTime` trả chuỗi tiếng Việt ("Hôm qua", "T2".."CN"), `NoteItem.time` giữ chuỗi đó và `noteTimeText` tra ngược theo chữ. Đổi một chữ ở `core/` thì en/ja rơi về tiếng Việt âm thầm. Hai nơi dùng thẳng chuỗi không qua tra bảng: **thời điểm bình luận** (`commentWhen`) hiện "Hôm qua"/"T2" ở en/ja, và `formatLastSynced` so sánh chữ.

## Thay đổi
- `core/utils/note_time.dart`: `NoteTime` (loại `none/clock/yesterday/weekday/date`, chữ trung tính "HH:mm"/"dd/MM", thứ theo `DateTime.weekday`) và `noteTimeOf` thay `formatNoteTime`; không còn chuỗi có dấu.
- `NoteItem.time` là `NoteTime`; kho Drift và dữ liệu giả tạo giá trị có kiểu.
- `AppLocalizations.noteTimeText(NoteTime)` là `switch` theo loại, lấy "hôm qua" và thứ từ ARB.
- Bình luận (danh sách, luồng) và "Đồng bộ lần cuối" dùng `NoteTime` nên đổi ngôn ngữ đúng.
- Quét chuỗi cứng thêm `core/utils/note_time.dart`.

## Kiểm thử
`test/core/note_time_test.dart` giữ nguyên bảng kỳ vọng tiếng Việt (qua `noteTimeText`) và thêm kiểm giá trị có kiểu; `test/l10n/note_text_l10n_test.dart` kiểm vi/en/ja cho mọi loại và cho bình luận.

## Ảnh chụp
Tiếng Nhật, iPhone 17 Pro, danh sách ghi chú (14:20, 昨日, 月):
![Danh sách ghi chú (ja, sáng)](screenshots/notes-time-ja-light.png)
![Danh sách ghi chú (ja, tối)](screenshots/notes-time-ja-dark.png)

## Còn lại của Q61
`calendar_labels`, `json_export` (lỗi nhập cho người dùng), nhãn `PermRow` ở `workspace_policy.dart`; mở rộng quét sang `lib/data/**`, `lib/core/**`.

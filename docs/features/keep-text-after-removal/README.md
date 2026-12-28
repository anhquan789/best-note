# "Giữ thành ghi chú mới" sau khi bị gỡ khỏi không gian (Q386)

> Nhánh `fix/keep-text-after-removal` · 2026-12-28 · Tìm ra khi viết bài kiểm Q386 (hai app cùng mở). Chữ mới: không có. Không có ảnh chụp màn: không đổi giao diện.

## Lỗi
Đang gõ dở ở màn sửa của một không gian chung thì bị gỡ: app báo "Bạn không còn ở …", chuyển về không gian cá nhân, màn sửa báo ghi chú đã xóa hẳn và đưa nút **"Giữ thành ghi chú mới"** để cứu chữ chưa lưu. Bấm nút thì báo "Chưa làm được. Chữ vẫn còn trên màn hình, hãy thử lại" và lần nào cũng vậy: nút cứu chữ không bao giờ làm được ở đúng tình huống nó sinh ra. Rời màn là mất chữ.

## Sửa
Khi không gian của ghi chú đã mất, `keepAsNew` tạo ghi chú mới ở không gian đang mở nếu đó là không gian cá nhân (nơi app vừa chuyển về), không tạo vào nơi đã mất (tránh thao tác chờ mồ côi). Đang ở nơi khác cũng đã mất quyền thì vẫn từ chối như trước.

## Ba màn cùng một cách
Màn họp và ghi chú ngày có đúng lỗi này, nên cả ba màn hỏi chung `keepTextRepositoryProvider`. Ghi chú ngày được cứu bằng **mã mới**: ở không gian cá nhân có thể đã có ghi chú của chính ngày đó, không được đè. Cứu xong thì mở ghi chú vừa tạo.

## Bài kiểm
`app/test/data/providers/content_by_workspace_test.dart` (đỏ trước): sau khi bị gỡ và dữ liệu bị xóa, "Giữ thành ghi chú mới" tạo ghi chú ở không gian cá nhân, không có gì ở không gian đã mất. Màn họp và ghi chú ngày: `app/test/calendar/daily_note_trashed_test.dart`.

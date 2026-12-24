# Nội dung đọc/ghi đúng không gian đang chọn (Q189, phần 1)

> Nhánh: `feat/app-content-by-workspace` · Lát A3 của `docs/R3-DESIGN.md` · Ngày: 2026-12-25 · Không đổi giao diện

## Vấn đề
Sau A1/A2 DB đã tách theo `workspace_id` và đồng bộ được nhiều không gian, nhưng mọi màn vẫn đọc/ghi không gian cá nhân `p_<uid>`: chọn không gian chung ở bảng chuyển thì người dùng tưởng đang ghi cho nhóm.

## Thay đổi
- `baseDatabaseProvider` = DB gốc của người dùng (không gian cá nhân). Đồng bộ (`syncCoordinatorProvider`, hub A2), chuyển dữ liệu `local` và xóa không gian dùng DB gốc.
- `appDatabaseProvider` = DB của **không gian đang mở**: cá nhân (`p_<uid>`, `local-ws`, hoặc chưa chạy quản trị trên máy chủ) thì chính DB gốc; không gian chung thì `AppDatabase.view(base, wid)` trên cùng kết nối. Mọi repository nội dung (ghi chú, thư mục, thẻ, mẫu, lịch, việc, tìm kiếm, thùng rác) và `OutboxRecorder` theo provider này, nên thao tác ghi vào outbox của đúng không gian.
- Trình soạn thảo chốt repository ở lúc mở ghi chú: đổi không gian khi đang soạn vẫn lưu vào chỗ ghi chú thuộc về, không ghi nhầm.
- Nhắc hẹn: `reminderAutoSyncProvider` gộp sự kiện và việc của MỌI không gian trên máy (đọc từ DB gốc và các khung nhìn) nên đổi không gian không làm mất nhắc của không gian kia.

## Ảnh chụp
Màn không đổi (ảnh danh sách ghi chú để đối chiếu): ![](screenshots/notes-list-light-golden.png)

## Kiểm thử
`test/data/providers/content_by_workspace_test.dart` (chọn DB theo không gian, ghi chú không lẫn, outbox đúng nơi, trình soạn đổi không gian), `test/reminders/reminders_all_workspaces_test.dart`.

## Những nơi vẫn theo DB gốc (sửa theo review)
- Chuyển dữ liệu `local` (và hoàn tác) dùng `baseOutboxRecorderProvider`: dù đang mở w1, thao tác nằm ở outbox cá nhân, không lọt sang nhóm.
- Hồ sơ/tên hiển thị (`ownMembersRepositoryProvider`) ghi vào DB gốc.
- Bộ máy đồng bộ gốc tự gộp xung đột bằng `baseConflictResolverProvider`/`baseFieldConflictResolverProvider`; các màn vẫn theo không gian đang mở.
- Ghi ở không gian chung gọi `onLocalWrite(shared: true)`: lượt kế tiếp chạy pull (hub đẩy không gian đó) ngay, không chờ `pullEvery`; trạng thái đồng bộ cộng cả thao tác chờ của không gian khác nên không báo "đã đồng bộ" khi còn chờ.
- Đếm "bị từ chối ở không gian khác" tính từ DB gốc.

## Chưa làm (các PR sau của Q189)
Chạm thông báo nhắc của không gian không đang mở (cần chuyển không gian trước hoặc báo rõ); `_otherWorkspaceItems` đang nuốt lỗi đọc và trả rỗng (nên bỏ qua lượt nhắc đó);
Bị đuổi khỏi không gian đang mở thì về cá nhân có thông báo; trung tâm đồng bộ mở chi tiết thao tác bị từ chối của không gian chung; Emulator hai người dùng cùng thấy một ghi chú. Chưa kiểm trên Simulator với tài khoản thật.

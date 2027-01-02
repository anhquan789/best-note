# Bản release mở được và dùng được ngoại tuyến: ba provider không còn ném

> Nhánh: `fix/release-safe-providers` · Ngày: 2026-12-15 · PR: Q145 (ƯU TIÊN CAO) · R0 của `docs/REALITY-CHECK.md`

## Vấn đề
Ở bản release (`kReleaseMode`), ba provider ném `UnimplementedError` ngay khi đọc nên app không mở được hoặc sập khi vào đăng nhập, tạo không gian hay chia sẻ:
`authRepositoryProvider`, `workspaceRepositoryProvider`, `shareRepositoryProvider`.

## Thay đổi
Cả ba chuyển sang đọc `releaseModeProvider` (thay vì `kReleaseMode` trực tiếp, để test được) và ở release trả một cổng "chưa kết nối" an toàn, không phải bản giả âm thầm:
- **Auth → `LocalAuthRepository`** (`data/local/`): phiên cục bộ **một** người dùng, không đăng nhập đám mây. Lúc đầu chưa có phiên; `signIn` (cả nút Google và Apple) và `reauthenticate` tạo/khôi phục đúng người dùng cục bộ (`id: local`, không tên/email giả); `signOut` xóa phiên và phát `null`. Thêm `AuthProviderKind.local` để không giả làm Google/Apple: Tài khoản hiện "Tài khoản trên máy này" (`settingsAccountLocal`), Hồ sơ không hiện nhãn Google/Apple.
- **Workspace → `LocalWorkspaceRepository`**: `createWorkspace` chạy cục bộ (không gọi mạng); `loadInvite`/`acceptInvite` cần máy chủ nên ném `WorkspaceException` "Tính năng này chưa khả dụng ở bản này." thay vì chấp nhận mọi token như bản giả.
- **Share → `UnavailableShareRepository`**: `load`/`createMemberLink`/`enablePublic`/`disablePublic` ném `ShareException` cùng thông báo; `resolve` luôn `notFound`. Bảng Chia sẻ hiển thị thông báo đã dịch (`errMsg`) thay vì chuỗi ngoại lệ thô.
- Mã lỗi mới `ErrCode.featureUnavailable` (ARB `errFeatureUnavailable` vi/en/ja).
- **Đồng bộ** đã tắt rõ ràng sẵn: `remoteGatewayProvider` là `UnconfiguredRemoteGateway` (chưa kết nối), không có cổng giả báo thành công; có test khẳng định.
- Debug/test vẫn dùng bản giả như trước.

## Lưu ý
Ở release hiện tại nút "Đăng nhập bằng Google/Apple" tạo phiên **cục bộ** (không đám mây) cho tới khi có tác vụ đăng nhập Firebase thật; không đụng Firebase ở đây.

## Kiểm thử
`app/test/release/release_safe_providers_test.dart` (13 ca): với `releaseModeProvider` = true đọc ba provider không ném và không phải bản giả (và ngoài release vẫn là bản giả); phiên cục bộ (đăng nhập, đăng xuất phát null, đăng nhập lại, không mạo danh); lời mời báo chưa khả dụng, tạo không gian cục bộ; chia sẻ ném `ShareException` và `resolve` là `notFound`; bảng Chia sẻ ở release hiện "chưa khả dụng" và không lộ "Exception"; đồng bộ dùng cổng chưa kết nối; mở app ở release đi `/login` → đăng nhập cục bộ → `/notes` không có ngoại lệ chưa bắt.

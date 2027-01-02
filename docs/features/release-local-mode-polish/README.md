# Phiên cục bộ ở bản release: hết dữ liệu demo, giữ trạng thái qua lần mở sau

> Nhánh: `fix/release-local-mode-polish` · Ngày: 2026-12-15 · PR: Q152 (ƯU TIÊN CAO) · các mục "Còn tồn tại" của `docs/features/release-boot-smoke/README.md`

## Thay đổi
1. **Không gian cá nhân được lưu**: `LocalWorkspaceStore` (prefs: tên, màu, biểu tượng) + `LocalWorkspaceRepository.createWorkspace` ghi vào kho; `LocalWorkspaceAdminRepository` (release) trả đúng một không gian do mình làm chủ (id `local-ws`), cho đổi tên/màu; chuyển quyền/rời/xóa báo "chưa khả dụng". `workspacesProvider` được làm mới sau khi tạo. Đầu danh sách ghi chú, đầu Lịch và tên khi chia sẻ đọc tên này; chưa có thì dùng nhãn trung tính "Không gian của tôi" (ARB `wsDefaultName`) thay cho "Studio Hoa Mai".
2. **Màn chọn không gian** không còn "Quân Phạm"/chữ Q: dùng tên tài khoản nếu có, không thì "Người dùng trên máy này" (ARB `authChooseLocalUser`); bỏ khóa `authDemoUserName`.
3. **Hồ sơ** ở phiên cục bộ ghi "Dữ liệu nằm trên máy này, chưa gắn với tài khoản nào." (ARB `authProfileEmailLocal`) thay cho "Lấy từ tài khoản Google".
4. **Dòng nội bộ "Đề xuất CS-14 — chờ chủ dự án duyệt…"** ẩn ở release (màn Tùy chỉnh lần đầu và Cài đặt nhanh).
5. **Phiên được lưu**: `LocalAuthRepository(prefs:)` nhớ đã đăng nhập; `SessionNotifier` nhớ đã đồng ý và đã chọn không gian (xóa khi đăng xuất); `BestNoteApp` theo dõi `authControllerProvider` để khôi phục phiên. Mở lại app vào thẳng `/notes`, không lặp onboarding.

## Giới hạn
- Dữ liệu ghi chú/lịch nằm trong DB Drift của máy (không đổi); test khởi động lại dùng DB trong bộ nhớ nên chỉ kiểm phần prefs (phiên, không gian). Việc DB file giữ dữ liệu qua lần mở sau đã có test riêng ở tầng Drift.
- Ô tên ở Hồ sơ mới vào còn trống nên hiện lỗi "Vui lòng nhập tên hiển thị" ngay (nhắc người dùng đặt tên); chưa đổi hành vi này.
- Màn Chào (`/welcome`) vẫn có thẻ minh họa mẫu "Studio Hoa Mai" (minh họa tiếp thị trước khi đăng nhập); và phần xóa tài khoản (`delete_owner_page`) còn dữ liệu mẫu. Chưa thuộc phạm vi Q152.

## Ảnh chụp
Widget test 402×874 (font Roboto, chưa dùng simulator). Chọn không gian, danh sách ghi chú (đầu ghi "Nhà"), Hồ sơ; sáng và tối trong `screenshots/`.

| | Sáng | Tối |
|---|---|---|
| Chọn không gian | ![](screenshots/choose-light.png) | ![](screenshots/choose-dark.png) |
| Danh sách ghi chú ("Nhà") | ![](screenshots/notes-light.png) | ![](screenshots/notes-dark.png) |
| Hồ sơ | ![](screenshots/profile-light.png) | ![](screenshots/profile-dark.png) |

## Kiểm thử
`app/test/release/release_local_polish_test.dart`: kho không gian, repository cục bộ, phiên được lưu (auth + session), và hành trình release: tạo "Nhà" → đầu danh sách ghi "Nhà"; quét cây widget ở chọn không gian, ghi chú, Lịch, Cài đặt, Hồ sơ không còn "Studio Hoa Mai", "Quân Phạm", "Google", "CS-14", "GQ-33"; dựng lại app với cùng prefs vào thẳng `/notes`.

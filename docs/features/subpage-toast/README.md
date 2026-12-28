# Thông báo ở các màn con hiện ra

> Nhánh `fix/subpage-toast` · 2026-12-28 · Tìm ra khi viết bài kiểm Q382 (`docs/qa/SHARED-WORKSPACE-JOURNEY.md`). Chữ mới: không có. Không có ảnh chụp: bố cục không đổi (đã đối chiếu số lỗi trước/sau ở các thư mục `workspace`, `settings`, `privacy`, `plans`, `gcal`, `calendar`, `members`, `core`, `notes`).

## Lỗi
Các màn con dựng bằng `SubpageScaffold` (Chi tiết thành viên, Cài đặt không gian, Vai trò và quyền, Chuyển quyền, Rời/Xóa không gian, Mời, Quyền riêng tư, Gói, Google Lịch, Thư mục thông minh...) chạy mà phía trên không có `Scaffold` nào. `ScaffoldMessenger.showSnackBar` không có nơi hiện, nên **mọi thông báo của các màn đó biến mất**: kết quả ("Đã đổi vai trò"), nút "Hoàn tác", và cả thông báo lỗi ("không đổi được vai trò"). Bản debug ném lỗi, bản phát hành lặng lẽ không hiện gì, người dùng không biết thao tác đã thành hay chưa.

## Sửa
`SubpageScaffold` dựng trên một `Scaffold` (nền theo token, `resizeToAvoidBottomInset: false` để giữ cách co theo bàn phím như trước). Một chỗ sửa cho cả 22 màn.

## Bài kiểm
`app/test/core/subpage_toast_test.dart`: thông báo gọi từ màn con phải hiện (đỏ trước); bàn phím mở không làm màn con co lại (giữ nguyên).

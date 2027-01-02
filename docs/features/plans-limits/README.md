# Gói và giới hạn: gói hiện tại, so sánh/nâng cấp, chạm giới hạn

> Nhánh: `feat/plans-limits` · Ngày: 2026-12-05 · Gói WP-16 lát 1 (Q33) · PR: sẽ ghi sau khi mở

## Mục tiêu
Người dùng biết team đang ở gói nào, đã dùng bao nhiêu so với giới hạn, và chuyện gì xảy ra khi chạm giới hạn: **dữ liệu không bao giờ mất hay bị khóa**, chỉ việc thêm mới bị chặn.
Màn: `SCR-PLAN-CURRENT`, `SCR-PLAN-UPGRADE`, `SCR-PLAN-LIMIT`. **Số liệu là minh họa (chờ quyết định G1) và không có giá nào** — màn luôn ghi "Chờ G1 — số liệu minh họa, chưa chốt giá".

## Cách hoạt động
- **Logic thuần** `app/lib/data/plans/plans.dart`:
  - `planLimits(PlanId)` (Miễn phí: 3 không gian, 10 thành viên, 1 GB, lịch sử 30 ngày; Team: 10, 50, 20 GB, 365 ngày — theo prototype, `planFiguresFinal = false`).
  - `levelFor` (ok < 80%, near ≥ 80%, full = giới hạn, over > giới hạn), `canAdd` (mốc −1/đúng/+1 cho từng loại), `overLimitKinds`.
  - `actionAllowed`: đọc, sửa, bình luận, xuất, khôi phục luôn được; thêm không gian/thành viên/tệp bị chặn khi thêm nữa sẽ vượt đúng loại đó.
  - `downgrade(from, to, usage)`: **không bao giờ xóa dữ liệu** (`deletesData == false`), chỉ báo loại đang vượt. `offlineOverflow`: mục tạo khi ngoại tuyến vượt giới hạn lúc đồng bộ được giữ lại, không mất.
  - `canManagePlan` (chỉ Chủ sở hữu), `canSeeUsage` (Chủ sở hữu + Quản trị viên).
- **Cổng** `PlanGateway` (bản giả; release không có thanh toán ⇒ không có cổng ⇒ "chưa khả dụng"); `planProvider`: đổi gói chỉ Chủ sở hữu, cần mạng, lỗi thì giữ gói cũ.
- **UI** (`features/plans/`):
  - Gói hiện tại `/settings/plan` (mục "Gói" ở Cài đặt): tên gói, ba thanh giới hạn có chữ mô tả mức độ (không chỉ màu), báo vượt giới hạn do hạ gói, Nâng cấp (chỉ Chủ sở hữu), người khác chỉ thấy tên gói; ngoại tuyến, lỗi tải, chưa khả dụng.
  - So sánh gói `/settings/plan/upgrade`: bảng hai gói, "Đọc, xuất và khôi phục luôn miễn phí", chọn gói Team (bản debug đổi gói giả; release báo chưa khả dụng).
  - Chạm giới hạn `/settings/plan/limit?kind=members|workspaces|storage&overflow=N`: "Không mất gì cả", số mục ngoại tuyến được giữ, nâng cấp (Chủ sở hữu) / dọn bớt / sao chép lời nhắn gửi Chủ sở hữu.

## Ảnh chụp (iPhone 17 Pro, bản debug, kịch bản team vượt giới hạn do hạ gói)
| | Sáng | Tối |
|---|---|---|
| Gói hiện tại | ![](screenshots/current-light.png) | ![](screenshots/current-dark.png) |
| Chạm giới hạn | ![](screenshots/limit-light.png) | ![](screenshots/limit-dark.png) |
| So sánh gói | ![](screenshots/upgrade-light.png) | ![](screenshots/upgrade-dark.png) |

## Kiểm thử
- `test/plans/plans_test.dart` (đỏ trước): danh mục, mức độ, giới hạn mốc −1/đúng/+1 cho từng loại, vượt giới hạn, hạ gói không xóa dữ liệu, quyền, ngoại tuyến vượt giới hạn.
- `test/plans/plan_providers_test.dart` (đỏ trước): bản giả, đổi gói theo quyền/mạng/lỗi/release.
- `test/plans/plan_pages_test.dart` (đỏ trước): ba màn (quyền theo vai trò, ngoại tuyến, lỗi, chưa khả dụng, không có ký hiệu tiền, chữ 200% tối).

## Ghi chú / việc còn lại
- Chưa làm `SCR-PLAN-MANAGE`, `SCR-PLAN-RESTORE`, `SCR-PLAN-STORE` (điều khoản/quản lý đăng ký, khôi phục mua, thanh toán cửa hàng): hàng đã có nhưng báo "sẽ có ở bước sau".
- Chưa nối chặn thật vào từng thao tác (mời thành viên, tạo không gian, tải tệp): các luồng đó sẽ gọi `actionAllowed` và mở `/settings/plan/limit`; ở đây chỉ có thẻ thử "Mời thêm" ở bản debug.
- Chuỗi tiếng Việt cứng (chờ i18n).

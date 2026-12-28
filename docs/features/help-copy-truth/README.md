# Trợ giúp, câu hỏi thường gặp, điều khoản, dòng phụ Cài đặt: đối chiếu với app (Q372)

> Nhánh: `fix/help-copy-truth` · Ngày: 2026-12-28 · **Chữ mới (vi/en/ja) chờ chủ dự án duyệt.** Không thêm chức năng.

Bản dùng thử và bản thật (release) có chung các gateway: báo cáo, thiết bị đã đăng nhập, Lịch Google, gói **đều `null` ở release** (`releaseModeProvider`), nên mọi câu hứa các việc này sai ở cả hai bản.

## Bảng: câu hứa → chỗ mã làm việc đó
| Câu hứa | Chỗ mã | Kết luận |
|---|---|---|
| FAQ1 "dùng được khi không có mạng… lưu ngay trên máy" | Drift (SQLite) lưu cục bộ | Đúng |
| FAQ2 "ghi chú đã xóa nằm trong thùng rác, khôi phục từ đó" | Màn Thùng rác (`/notes/trash`) | Đúng |
| FAQ3 "Cài đặt › Ngôn ngữ và khu vực › Tuần bắt đầu từ" | `settingsCatItemRegionTitle`, `settingsRegionFirstDay` | Đường dẫn có thật |
| FAQ4 "Cài đặt › Cỡ chữ và trợ năng" | `settingsCatItemTextTitle` | Có thật |
| FAQ5 "Cài đặt › Giao diện › Sáng/Tối/Theo hệ thống" | `settingsCatItemThemeTitle` | Có thật |
| Đồng ý đo lường: "Cài đặt › Quyền riêng tư" | `settingsCatGroupPrivacyTitle` | Có thật |
| Hồ sơ: "Cùng giá trị với Cài đặt › Ngôn ngữ" | `settingsCatItemLangTitle` | Có thật |
| Đồng bộ: "tắt ở Cài đặt › Đồng bộ" | hàng "Đồng bộ" ở thẻ hồ sơ | Có thật |
| Điều khoản › Báo cáo: "Dùng **Cài đặt › Báo cáo** trong app để gửi cho hỗ trợ" | `reportGatewayProvider` = null ở release; màn Báo cáo tự nói chưa gửi được; mục tên "Báo cáo nội dung lạm dụng", không phải "Báo cáo" | **Sai** → "Gửi báo cáo từ trong app chưa mở ở bản này" (`authLegalS2Text`) |
| Nhóm Tài khoản: "…thiết bị đã đăng nhập" | `devicesGatewayProvider` null ở release, mục ẩn | **Sai** → "Hồ sơ, đăng nhập, bảo mật" |
| Nhóm Lịch: "…lịch google" | `gcalGatewayProvider` null ở release, mục ẩn | **Sai** → bỏ |
| Nhóm Hỗ trợ: "Liên hệ… báo cáo lạm dụng" | email hỗ trợ prod là `null` (ẩn), báo cáo chưa gửi được | **Sai** → "Trợ giúp, phiên bản app, điều khoản, có gì mới" |
| Nhóm Quyền riêng tư: "…dữ liệu của tôi"; mục "Quyền riêng tư và dữ liệu của tôi — Xem, tải về hoặc xóa dữ liệu của bạn" | `privacy_page.dart` chỉ có: chia sẻ dữ liệu sử dụng, báo lỗi, tính năng tắt, chính sách, giới thiệu; xuất dữ liệu ở không gian làm việc, xóa ở Hồ sơ | **Sai** → "Chia sẻ dữ liệu sử dụng, báo lỗi, chính sách", tiêu đề "Quyền riêng tư" |
| Mục Trợ giúp: "FAQ, liên hệ hỗ trợ" | khối liên hệ chỉ hiện khi có email (dev/staging) | **Sai ở prod** → "Câu hỏi thường gặp" |
| Điều khoản › Liên hệ: "Gửi email và kèm số phiên bản…" | `AppEnv.prod.supportEmail` = null, không có địa chỉ nào để gửi | **Sai ở prod** → `authLegalS1TextNoEmail` |
| Bảo mật › Đăng nhập trên máy mới: "thấy nó trong danh sách thiết bị và có thể đăng xuất từ xa" | `devicesGatewayProvider` null ở release, hàng thiết bị ẩn | **Sai** → `settingsSecNewDeviceTextNoList` |
| Giới thiệu: "Bật đồng bộ là mọi người thấy cùng một bản", "khi đã bật đồng bộ, thay đổi tự gửi" | Có điều kiện "bật đồng bộ" | Đúng có điều kiện, giữ |
| Điều khoản › Xóa tài khoản, điều khoản P4, ghi chú địa điểm, nút ảnh | Đã sửa ở Q366/Q367/Q371 | Giữ |

## Kiểm thử
`app/test/l10n/help_copy_truth_test.dart` (đỏ trước), vi/en/ja:
- Mọi đường dẫn "A › B › C" trong chữ phải đi qua tên mục có thật ở bản phát hành (mục Gói, Thiết bị, Lịch Google, Báo cáo và các màn thử bị loại vì ẩn/chưa dùng được). Bắt đúng `authLegalS2Text`.
- Dòng phụ của nhóm/mục Cài đặt không nhắc thiết bị, Lịch Google, báo cáo lạm dụng, "dữ liệu của tôi", "liên hệ".

## Ảnh chụp
Chỉ màn có đổi (Cài đặt, bản phát hành): `screenshots/settings-{light,dark}.png`. Điều khoản › Hỗ trợ: xem ảnh ở `docs/features/legal-delete-truth`.

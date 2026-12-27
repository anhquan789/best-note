# Việc chờ chủ dự án quyết hoặc điền

> Q367 · 2026-12-28. Agent **không tự đặt** địa chỉ, tên miền hay số liệu pháp lý; chỉ liệt kê ở đây. `tool/tests/sample_addresses_test.py` (trong `run_all.sh`) buộc mọi địa chỉ mẫu còn trong `app/lib` phải có mặt ở bảng dưới.

## Địa chỉ mẫu còn trong app (`.example` / `@example.com`)
| Địa chỉ | Chỗ dùng | Người dùng thấy ở đâu | Cần chủ dự án |
|---|---|---|---|
| `support@teamnotes.example` | `app/lib/core/env/app_env.dart` (flavor dev, staging) | Về ứng dụng, Trợ giúp, mục liên hệ của màn điều khoản; **chỉ ở dev/staging**. Prod để `null` nên ẩn dòng email | Cấp email hỗ trợ thật cho prod rồi điền `supportEmail` |
| `dev.teamnotes.example` | `app_env.dart` (dev) | Liên kết chia sẻ/mời ở bản dev | Tên miền thật |
| `staging.teamnotes.example` | `app_env.dart` (staging) | Liên kết chia sẻ/mời ở bản staging | Tên miền thật |
| `quan@example.com` | chuỗi `privacySampleMessage` (vi/en/ja) | Màn "Báo lỗi không lộ nội dung": ví dụ thông điệp lỗi chứa email để minh họa phần bị che | Không cần địa chỉ thật; ghi nhận là địa chỉ minh họa (mang tên người, có thể đổi thành địa chỉ trung tính nếu muốn) |

Bản prod chưa có tên miền chia sẻ nên **ẩn** chia sẻ liên kết (`shareHost == null`), và chưa có email hỗ trợ nên ẩn dòng email. Không hiện địa chỉ `.example` ở prod.

## Bản thật và bản dùng thử
Rà mọi chuỗi vi/en/ja và mã Dart: không còn địa chỉ web hay email nào khác ngoài bảng trên. Dữ liệu giả `app/lib/data/fake/` (có địa chỉ mẫu @example.com) chỉ dựng ở debug/test.

## Việc khác đang chờ (ghi để khỏi sót)
- Chữ pháp lý chính thức: màn điều khoản hiện là bản nháp (đã ghi rõ trong app). Cần bộ phận pháp lý soạn.
- Tên miền thật cho web và liên kết (teamnotes.example giữ nguyên, chưa đổi, theo Q358).
- Số ngày xóa hoàn toàn trên máy chủ, gói Blaze, Auth Web, đường dẫn xóa tài khoản cho Google Play: xem `docs/WEB-DELETE-DESIGN.md` (nếu đã merge).

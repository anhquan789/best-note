# Hộp hỏi "Đưa dữ liệu trên máy này vào tài khoản?" (lát M2)

> Nhánh: `feat/local-migration-prompt` · Ngày: 2026-12-24 · PR: Q179 · Lát M2 của `docs/MIGRATION-DESIGN.md` mục 6 (phương án A, đã chốt)

## Thay đổi
- `lib/core/widgets/local_migration_offer.dart`: `LocalMigrationHost`, đặt quanh khung điều hướng chính (cùng chỗ với hộp hỏi đồng bộ). Sau đăng nhập THẬT và đã đồng ý, nếu `LocalDataMigrator.shouldPrompt()` thì hiện hộp: số ghi chú / việc / sự kiện trên máy, lời trấn an "dữ liệu trên máy không bị xóa".
  - **Đưa vào tài khoản**: chạy `run()`, hiện tiến độ (không có nút bấm nhầm khi đang chạy), rồi tóm tắt (đã đưa bao nhiêu, bao nhiêu ghi chú khóa ở lại máy này, bao nhiêu mục đọc không được).
  - **Để sau**: đóng, không ghi dấu (lần mở app sau hỏi lại), không đụng DB `local`.
  - **Không đưa**: ghi dấu `declined` (chỉ hỏi lại khi `local` có bản ghi mới), không đụng DB `local`.
  - **Ngắt giữa chừng** (lỗi/tắt app): báo "Chưa đưa xong", phần đã đưa giữ nguyên, "Thử lại" chạy tiếp (idempotent, không nhân đôi); dấu còn dở nên lần mở sau hỏi để tiếp tục.
  - Hộp không vuốt đóng được (tránh đóng nhầm giữa chừng); phải bấm một nút.
- `lib/data/providers/local_migration_providers.dart`: `localMigratorProvider` chỉ dựng khi đăng nhập thật + đã đồng ý + dữ liệu thật trên đĩa + có tệp DB `local` (không tạo tệp rỗng: `openExistingLocalDatabase`).
- `LocalDataMigrator`: thêm `preview()`, `decline()`, `run(onProgress:)`; `shouldPrompt()` hỏi tiếp lượt dở của chính tài khoản này.
- **Ghi chú khóa** (quyết định câu 3 của chủ dự án): được SAO sang tài khoản dạng "chỉ ở máy này", **không bao giờ vào outbox** (có test), cùng tệp đính kèm; liên kết sự kiện–ghi chú của chúng không sang. `syncExcludedProvider` vẫn chặn theo mã ở cổng đồng bộ/kéo về.
- ARB vi/en/ja: 17 khóa `localMig*` (en dùng số nhiều). Không hardcode màu/cỡ chữ: chỉ token.
- Không đổi Rules, không đổi lược đồ DB.

## Chưa làm (tách ticket)
- Nối `LogoutSheet` thật (hiện vẫn là bản mẫu với số giả; không nhỏ).
- Mục Cài đặt "Dữ liệu trên máy này" (đưa vào sau, hoàn tác 7 ngày, hạn mức): lát M3.
- Chưa chạy thử trên Simulator với Firebase thật (ảnh dưới là ảnh test giao diện).

## Ảnh chụp (ảnh golden từ test widget)
| Hộp hỏi sáng | Hộp hỏi tối | Tóm tắt (sáng) |
|---|---|---|
| ![](screenshots/prompt-light.png) | ![](screenshots/prompt-dark.png) | ![](screenshots/done-light.png) |

## Kiểm thử
- `test/migration/local_migration_prompt_test.dart`: không hỏi khi không cần; đưa / để sau / không đưa / ngắt giữa chừng + thử lại / đóng sau lỗi; ghi chú khóa không vào outbox; vi/en/ja × chữ 100% và 200% không tràn; ảnh sáng/tối.
- `test/data/migration/local_migration_m2_test.dart`: sao ghi chú khóa, preview, decline, tiếp tục lượt dở, onProgress.
- Test cũ phải đổi (commit `test(fix)` riêng): M1 "ghi chú khóa không sang" → "chỉ sao sang, không vào outbox".

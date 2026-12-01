# Lược đồ DB (Drift)

Mỗi phiên bản lược đồ có một file `drift_schema_vN.json` (sinh bằng công cụ, không sửa tay) và test (`test/data/db/migration_test.dart`)
kiểm: nâng cấp từ v(N-1) giữ dữ liệu, DB nâng cấp có cùng cột với DB tạo mới, file schema khớp DB thật.

Khi đổi `lib/data/db/tables.dart`:
1. Tăng `AppDatabase.schemaVersion`.
2. `dart run drift_dev schema dump lib/data/db/app_database.dart drift_schemas`
3. `dart run drift_dev schema steps drift_schemas lib/data/db/app_database.steps.dart`
4. Thêm bước `fromNTo(N+1)` trong `AppDatabase.migration` và một test migration mới (giữ nguyên test cũ).
5. `dart run build_runner build --delete-conflicting-outputs`

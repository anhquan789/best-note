import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/local_storage_usage.dart';
import 'database_providers.dart';
import 'sync_providers.dart';

/// Dung lượng và số bản ghi trên máy; đọc lại khi trạng thái đồng bộ đổi (số thay đổi chờ gửi) hoặc khi bị invalidate (nút thử lại).
/// Không tự thử lại khi lỗi (Riverpod 3 mặc định có): màn hiển thị lỗi ngay và người dùng bấm "Thử lại".
final localStorageUsageProvider = FutureProvider.autoDispose<LocalStorageUsage>(
  (ref) {
    ref.watch(syncStatusProvider);
    return readLocalStorageUsage(ref.watch(appDatabaseProvider));
  },
  retry: (_, _) => null,
);

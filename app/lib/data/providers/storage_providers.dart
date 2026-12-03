import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/local_storage_usage.dart';

/// Khung tạm cho test đỏ.
final localStorageUsageProvider = FutureProvider.autoDispose<LocalStorageUsage>((ref) async =>
    const LocalStorageUsage(dbBytes: 0, notes: 0, trashedNotes: 0, events: 0, tasks: 0, pendingChanges: 0));

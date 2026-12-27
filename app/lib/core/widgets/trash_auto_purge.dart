import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/database_providers.dart';
import '../../data/providers/trash_purge_providers.dart';
import '../state/today.dart';

/// Đặt một lần ở gốc app: dọn thùng rác quá hạn khi mở app và khi sang ngày mới (ngày do `DayWatcher` báo). Chạy nền, không chặn giao diện.
class TrashAutoPurge extends ConsumerStatefulWidget {
  const TrashAutoPurge({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<TrashAutoPurge> createState() => _TrashAutoPurgeState();
}

class _TrashAutoPurgeState extends ConsumerState<TrashAutoPurge> {
  /// Đang soát hoặc chưa mở được cơ sở dữ liệu thì không xóa gì (Q325).
  void _run() {
    final db = ref.read(databaseStateProvider);
    if (!db.checking && db.failure == null) unawaited(ref.read(trashAutoPurgeProvider)());
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _run();
    });
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..listen(dayProvider, (_, _) => _run())
      ..listen(databaseStateProvider, (_, _) => _run());
    return widget.child;
  }
}

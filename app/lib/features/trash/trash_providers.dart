import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/fake/fake_trash_repository.dart';
import '../../data/models/note.dart';
import '../../data/repositories/trash_repository.dart';

/// Bản release phải nối repository thật (M2); chỉ debug/test dùng bản giả.
final trashRepositoryProvider = Provider<TrashRepository>((ref) {
  if (kReleaseMode) throw UnimplementedError('TrashRepository thật chưa được nối (M2). Ghi đè trashRepositoryProvider.');
  return FakeTrashRepository();
});

/// Danh sách thùng rác; khôi phục / xóa vĩnh viễn cập nhật ngay (lạc quan) rồi gọi repository.
class TrashNotifier extends AsyncNotifier<List<TrashedNote>> {
  @override
  Future<List<TrashedNote>> build() async {
    final list = await ref.watch(trashRepositoryProvider).load();
    return list.where((n) => n.daysLeft > 0).toList();
  }

  List<TrashedNote> get _items => state.asData?.value ?? const [];

  Future<void> restore(String id) async {
    state = AsyncData(_items.where((n) => n.id != id).toList());
    await ref.read(trashRepositoryProvider).restore(id);
  }

  Future<void> purge(String id) async {
    state = AsyncData(_items.where((n) => n.id != id).toList());
    await ref.read(trashRepositoryProvider).purge(id);
  }

  Future<void> restoreAll() async {
    final ids = _items.map((n) => n.id).toList();
    state = const AsyncData([]);
    for (final id in ids) {
      await ref.read(trashRepositoryProvider).restore(id);
    }
  }

  Future<void> purgeAll() async {
    final ids = _items.map((n) => n.id).toList();
    state = const AsyncData([]);
    for (final id in ids) {
      await ref.read(trashRepositoryProvider).purge(id);
    }
  }
}

final trashProvider = AsyncNotifierProvider.autoDispose<TrashNotifier, List<TrashedNote>>(TrashNotifier.new, retry: (_, _) => null);

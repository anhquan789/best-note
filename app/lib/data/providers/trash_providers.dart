import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/local_files.dart';
import '../../core/state/app_state.dart';
import '../drift/drift_trash_repository.dart';
import 'database_providers.dart';
import 'event_notes_providers.dart';
import '../fake/fake_trash_repository.dart';
import '../models/note.dart';
import '../repositories/trash_repository.dart';

/// Bản release phải nối repository thật (M2); chỉ debug/test dùng bản giả.
final trashRepositoryProvider = Provider<TrashRepository>((ref) {
  if (ref.watch(useLocalDataProvider)) return DriftTrashRepository(ref.watch(appDatabaseProvider), now: () => DateTime.now(), actorId: () => ref.read(currentUserIdProvider), outbox: ref.watch(outboxRecorderProvider), removeFiles: deleteLocalFiles);
  return FakeTrashRepository(FakeTrashScenario.normal, ref.watch(clockProvider), ref.watch(eventNotesRepositoryProvider));
});

/// Danh sách thùng rác. Khôi phục / xóa vĩnh viễn cập nhật ngay (lạc quan) và HOÀN LẠI khi repository lỗi,
/// rồi ném [TrashException] để giao diện báo cho người dùng.
/// Xóa vĩnh viễn tự kiểm ngoại tuyến tại đây nên mọi lối gọi đều an toàn.
/// Quyền (khôi phục: editor+, xóa vĩnh viễn: admin+) phải được Firestore Security Rules thực thi ở M2;
/// ẩn nút ở giao diện không phải là kiểm soát truy cập.
class TrashNotifier extends AsyncNotifier<List<TrashedNote>> {
  @override
  Future<List<TrashedNote>> build() async {
    final list = await ref.watch(trashRepositoryProvider).load();
    final now = ref.read(clockProvider)();
    return _byNewest(list.where((n) => !n.isExpired(now)).toList());
  }

  static List<TrashedNote> _byNewest(List<TrashedNote> l) => l..sort((a, b) => b.trashedAt.compareTo(a.trashedAt));

  List<TrashedNote> get _items => state.asData?.value ?? const [];
  TrashRepository get _repo => ref.read(trashRepositoryProvider);

  void _requireOnline() {
    if (ref.read(offlineProvider)) throw const TrashException('Cần có mạng để xóa vĩnh viễn');
  }

  /// Xử lý lần lượt [targets]; mục nào lỗi (và mọi mục sau nó) được trả về danh sách rồi ném lại lỗi.
  Future<void> _apply(List<TrashedNote> targets, Future<void> Function(String id) op) async {
    final before = _items;
    state = AsyncData(before.where((n) => !targets.contains(n)).toList());
    for (var i = 0; i < targets.length; i++) {
      try {
        await op(targets[i].id);
      } on TrashException {
        state = AsyncData(_byNewest([..._items, ...targets.skip(i)]));
        rethrow;
      } catch (_) {
        state = AsyncData(_byNewest([..._items, ...targets.skip(i)]));
        throw const TrashException('Không thực hiện được. Kiểm tra mạng rồi thử lại.');
      }
    }
  }

  Future<void> restore(TrashedNote n) => _apply([n], _repo.restore);

  Future<void> restoreAll() => _apply([..._items], _repo.restore);

  Future<void> purge(TrashedNote n) async {
    _requireOnline();
    await _apply([n], _purgeAndRefreshLinks);
  }

  Future<void> purgeAll() async {
    _requireOnline();
    await _apply([..._items], _purgeAndRefreshLinks);
  }

  /// Xóa hẳn: repository gỡ luôn liên kết sự kiện ⇄ ghi chú của ghi chú đó trong cùng giao dịch (lỗi thì cả hai cùng không xảy ra).
  /// Sau đó chỉ nạp lại trạng thái liên kết trong bộ nhớ từ repository.
  Future<void> _purgeAndRefreshLinks(String id) async {
    await _repo.purge(id);
    ref.invalidate(eventNotesProvider);
  }

  /// "Hoàn tác" sau khi khôi phục: đưa các ghi chú trở lại thùng rác, lần lượt từng ghi chú.
  /// Mỗi ghi chú chỉ xuất hiện lại trong danh sách SAU khi repository xác nhận; lỗi giữa chừng thì những ghi chú
  /// chưa xử lý vẫn ở trạng thái đã khôi phục (không hiện trong thùng rác) và [TrashException] được ném.
  Future<void> undoRestore(List<TrashedNote> notes) async {
    for (final n in notes) {
      try {
        await _repo.undoRestore(n.id);
      } on TrashException {
        rethrow;
      } catch (_) {
        throw const TrashException('Không hoàn tác được. Kiểm tra mạng rồi thử lại.');
      }
      state = AsyncData(_byNewest([..._items, n]));
    }
  }
}

final trashProvider = AsyncNotifierProvider.autoDispose<TrashNotifier, List<TrashedNote>>(TrashNotifier.new, retry: (_, _) => null, dependencies: [eventNotesProvider]);

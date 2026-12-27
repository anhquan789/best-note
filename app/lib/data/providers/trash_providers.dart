import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../errors/err_code.dart';
import 'silent_reload.dart';
import 'attachments_providers.dart' show localFileRemoverProvider;
import '../../core/state/app_state.dart';
import '../drift/drift_trash_repository.dart';
import 'database_providers.dart';
import 'event_notes_providers.dart';
import '../fake/fake_trash_repository.dart';
import '../models/note.dart';
import '../repositories/trash_repository.dart';

/// Bản release phải nối repository thật (M2); chỉ debug/test dùng bản giả.
final trashRepositoryProvider = Provider<TrashRepository>((ref) {
  if (ref.watch(useLocalDataProvider)) return DriftTrashRepository(ref.watch(appDatabaseProvider), now: () => DateTime.now(), actorId: () => ref.read(currentUserIdProvider), outbox: ref.watch(outboxRecorderProvider), removeFiles: ref.read(localFileRemoverProvider));
  return FakeTrashRepository(FakeTrashScenario.normal, ref.watch(clockProvider), ref.watch(eventNotesRepositoryProvider));
});

/// Danh sách thùng rác. Khôi phục / xóa vĩnh viễn cập nhật ngay (lạc quan) và HOÀN LẠI khi repository lỗi,
/// rồi ném [TrashException] để giao diện báo cho người dùng.
/// Xóa vĩnh viễn tự kiểm ngoại tuyến tại đây nên mọi lối gọi đều an toàn.
/// Quyền (khôi phục: editor+, xóa vĩnh viễn: admin+) phải được Firestore Security Rules thực thi ở M2;
/// ẩn nút ở giao diện không phải là kiểm soát truy cập.
class TrashNotifier extends AsyncNotifier<List<TrashedNote>> {
  late SilentReload<List<TrashedNote>> _reload;

  Future<List<TrashedNote>> _load({required bool watch}) async {
    final list = await (watch ? ref.watch(trashRepositoryProvider) : ref.read(trashRepositoryProvider)).load();
    final now = ref.read(clockProvider)();
    return _byNewest(list.where((n) => !n.isExpired(now)).toList());
  }

  @override
  Future<List<TrashedNote>> build() {
    // Ghi chú bị xóa ở máy khác tự hiện: đọc lại lặng lẽ khi DB cục bộ có ghi mới (Q244).
    _reload = SilentReload(
      hold: () => ref.keepAlive().close,
      load: () async {
        await future; // lần tải đầu còn dở thì chờ xong, tránh bị kết quả cũ đè
        return _load(watch: false);
      },
      apply: (d) {
        if (state.hasValue) state = AsyncData(d);
      },
    );
    ref.onDispose(_reload.dispose);
    ref.listen(localWriteTickProvider, (_, _) => _reload.request());
    return _load(watch: true);
  }

  static List<TrashedNote> _byNewest(List<TrashedNote> l) => l..sort((a, b) => b.trashedAt.compareTo(a.trashedAt));

  List<TrashedNote> get _items => state.asData?.value ?? const [];
  TrashRepository get _repo => ref.read(trashRepositoryProvider);

  void _requireOnline() {
    if (ref.read(offlineProvider)) throw TrashException(ErrCode.deleteForeverNet.msg);
  }

  /// Xử lý lần lượt [targets]; mục nào lỗi (và mọi mục sau nó) được trả về danh sách rồi ném lại lỗi.
  Future<void> _apply(List<TrashedNote> targets, Future<void> Function(String id) op) => _reload.track(() => _applyInner(targets, op));

  Future<void> _applyInner(List<TrashedNote> targets, Future<void> Function(String id) op) async {
    final before = _items;
    state = AsyncData(before.where((n) => !targets.contains(n)).toList());
    for (var i = 0; i < targets.length; i++) {
      try {
        await op(targets[i].id);
      } on TrashException {
        state = AsyncData(_byNewest([..._items, ...targets.skip(i)]));
        rethrow;
      } catch (e) {
        state = AsyncData(_byNewest([..._items, ...targets.skip(i)]));
        throw TrashException(failCode(e, ErrCode.actionFailed).msg);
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
  Future<void> undoRestore(List<TrashedNote> notes) => _reload.track(() => _undoRestore(notes));

  Future<void> _undoRestore(List<TrashedNote> notes) async {
    for (final n in notes) {
      try {
        await _repo.undoRestore(n.id);
      } on TrashException {
        rethrow;
      } catch (e) {
        throw TrashException(failCode(e, ErrCode.undoFailed).msg);
      }
      state = AsyncData(_byNewest([..._items, n]));
    }
  }
}

final trashProvider = AsyncNotifierProvider.autoDispose<TrashNotifier, List<TrashedNote>>(TrashNotifier.new, retry: (_, _) => null, dependencies: [eventNotesProvider]);

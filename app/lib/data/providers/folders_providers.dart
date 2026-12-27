import 'dart:ui' show Locale;

import '../../l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../errors/err_code.dart';
import 'silent_reload.dart';
import '../../core/state/app_state.dart';
import '../drift/drift_folders_repository.dart';
import 'database_providers.dart';
import '../fake/fake_folders_repository.dart';
import '../models/folder.dart';
import '../repositories/folders_repository.dart';
import 'notes_providers.dart';
import 'trash_providers.dart';

/// Release dùng repository Drift (dữ liệu thật trong máy); debug/test dùng bản giả.
final foldersRepositoryProvider = Provider<FoldersRepository>((ref) {
  if (ref.watch(useLocalDataProvider)) {
    return DriftFoldersRepository(ref.watch(appDatabaseProvider), now: () => DateTime.now(), actorId: () => ref.read(currentUserIdProvider), outbox: ref.watch(outboxRecorderProvider));
  }
  return FakeFoldersRepository();
});

const maxFolderName = 40;

/// Kiểm tên thư mục: không rỗng, tối đa [maxFolderName] ký tự, không trùng (không phân biệt hoa thường). null = hợp lệ.
String? validateFolderName(String raw, List<Folder> existing, {String? exceptId}) {
  final n = raw.trim();
  final len = n.runes.length;
  if (len == 0) return ErrCode.folderNameEmpty.msg;
  if (len > maxFolderName) return lookupAppLocalizations(const Locale('vi')).wsfNameTooLong(maxFolderName, len - maxFolderName);
  final lower = n.toLowerCase();
  if (existing.any((f) => f.id != exceptId && f.name.trim().toLowerCase() == lower)) return ErrCode.folderNameTaken.msg;
  return null;
}

/// Danh sách thư mục, NGUỒN DUY NHẤT cho màn Thư mục, bộ lọc ở Ghi chú/Tìm kiếm và nhãn thư mục trong thùng rác.
/// Mọi thay đổi cập nhật ngay (lạc quan) và HOÀN LẠI khi repository lỗi, rồi ném [FolderException].
/// Tên và quyền (editor+) được kiểm lại trong notifier nên không phụ thuộc giao diện; Security Rules vẫn là kiểm soát thật ở M2.
class FoldersNotifier extends AsyncNotifier<List<Folder>> {
  late SilentReload<List<Folder>> _reload;

  @override
  Future<List<Folder>> build() {
    // Ghi cục bộ hay kéo từ máy chủ: đọc lại lặng lẽ (không dựng lại provider nên không quay về trạng thái đang tải).
    _reload = SilentReload(
      hold: () => ref.keepAlive().close,
      load: () async {
        await future; // lần tải đầu còn dở thì chờ xong, tránh bị kết quả cũ đè
        return _repo.load();
      },
      apply: (d) {
        if (state.hasValue) state = AsyncData(d);
      },
    );
    ref.onDispose(_reload.dispose);
    ref.listen(localWriteTickProvider, (_, _) => _reload.request());
    return ref.watch(foldersRepositoryProvider).load();
  }

  List<Folder> get _items => state.asData?.value ?? const [];
  FoldersRepository get _repo => ref.read(foldersRepositoryProvider);

  void _requireEdit() {
    if (!ref.read(currentRoleProvider).canEdit) throw FolderException(ErrCode.noPermEditFolder.msg);
  }

  Future<T> _guard<T>(List<Folder> rollback, Future<T> Function() op) => _reload.track(() async {
        try {
          return await op();
        } on FolderException {
          state = AsyncData(rollback);
          rethrow;
        } catch (e) {
          state = AsyncData(rollback);
          throw FolderException(failCode(e, ErrCode.actionFailed).msg);
        }
      });

  Future<void> create(String name, int colorIndex) async {
    _requireEdit();
    final err = validateFolderName(name, _items);
    if (err != null) throw FolderException(err);
    final before = _items;
    final created = await _guard(before, () => _repo.create(name.trim(), colorIndex));
    // Ghép vào danh sách HIỆN TẠI: trong lúc chờ repository, danh sách có thể đã đổi (ví dụ đổi thứ tự).
    state = AsyncData([..._items.where((x) => x.id != created.id), created]); // có thể đã được đọc lại trong lúc chờ
  }

  Future<void> edit(String id, String name, int colorIndex) async {
    _requireEdit();
    if (!_items.any((f) => f.id == id)) throw FolderException(ErrCode.itemDeletedElsewhere.msg);
    final err = validateFolderName(name, _items, exceptId: id);
    if (err != null) throw FolderException(err);
    final before = _items;
    state = AsyncData([for (final f in before) f.id == id ? f.copyWith(name: name.trim(), colorIndex: colorIndex) : f]);
    await _guard(before, () => _repo.update(id, name: name.trim(), colorIndex: colorIndex));
  }

  /// Đổi vị trí một bước; trả false nếu đã ở đầu/cuối. [undo] đưa thứ tự cũ về.
  Future<bool> move(String id, int delta) async {
    _requireEdit();
    final before = _items;
    final i = before.indexWhere((f) => f.id == id);
    final j = i + delta;
    if (i < 0 || j < 0 || j >= before.length) return false;
    final after = [...before];
    after.insert(j, after.removeAt(i));
    state = AsyncData(after);
    await _guard(before, () => _repo.reorder(after.map((f) => f.id).toList()));
    return true;
  }

  /// Kéo thả: đưa [id] tới vị trí [index] (đã tính sau khi nhấc nó ra). Một lần kéo ghi đúng một thứ tự cuối; trả false nếu không đổi.
  Future<bool> moveTo(String id, int index) async {
    _requireEdit();
    final before = _items;
    final i = before.indexWhere((f) => f.id == id);
    if (i < 0 || index < 0 || index >= before.length || index == i) return false;
    final after = [...before];
    after.insert(index, after.removeAt(i));
    state = AsyncData(after); // đổi ngay để danh sách không giật trong lúc chờ kho
    await _guard(before, () => _repo.reorder(after.map((f) => f.id).toList()));
    return true;
  }

  Future<void> restoreOrder(List<String> ids) async {
    _requireEdit();
    final byId = {for (final f in _items) f.id: f};
    final before = _items;
    final known = ids.where(byId.containsKey).toList();
    // Thư mục tạo sau lúc chụp thứ tự cũ không có trong [ids]: nối vào cuối thay vì làm mất.
    final ordered = [for (final id in known) byId[id]!, for (final f in before) if (!known.contains(f.id)) f];
    state = AsyncData(ordered);
    await _guard(before, () => _repo.reorder(ordered.map((f) => f.id).toList()));
  }

  Future<void> delete(String id, {required bool notesToTrash}) async {
    _requireEdit();
    final before = _items;
    state = AsyncData([for (final f in before) if (f.id != id) f]);
    await _guard(before, () => _repo.delete(id, notesToTrash: notesToTrash));
    // Ghi chú đã đổi thư mục hoặc vào thùng rác: các nguồn khác phải tải lại.
    ref.invalidate(notesProvider);
    ref.invalidate(trashProvider);
  }
}

/// `dependencies` vì notifier làm mới notesProvider (provider này có thể bị ghi đè trong ProviderScope lồng nhau).
final foldersProvider = AsyncNotifierProvider.autoDispose<FoldersNotifier, List<Folder>>(FoldersNotifier.new, retry: (_, _) => null, dependencies: [notesProvider, trashProvider]);

import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/fake/fake_folders_repository.dart';
import '../../data/models/folder.dart';
import '../../data/repositories/folders_repository.dart';

/// Bản release phải nối repository thật (M2); chỉ debug/test dùng bản giả.
final foldersRepositoryProvider = Provider<FoldersRepository>((ref) {
  if (kReleaseMode) throw UnimplementedError('FoldersRepository thật chưa được nối (M2). Ghi đè foldersRepositoryProvider.');
  return FakeFoldersRepository();
});

const maxFolderName = 40;

/// Kiểm tên thư mục: không rỗng, tối đa [maxFolderName] ký tự, không trùng (không phân biệt hoa thường). null = hợp lệ.
String? validateFolderName(String raw, List<Folder> existing, {String? exceptId}) {
  final n = raw.trim();
  final len = n.runes.length;
  if (len == 0) return 'Hãy nhập tên thư mục';
  if (len > maxFolderName) return 'Tên tối đa $maxFolderName ký tự, đang dư ${len - maxFolderName}';
  final lower = n.toLowerCase();
  if (existing.any((f) => f.id != exceptId && f.name.trim().toLowerCase() == lower)) return 'Đã có thư mục tên này';
  return null;
}

/// Danh sách thư mục. Mọi thay đổi cập nhật ngay (lạc quan) và HOÀN LẠI khi repository lỗi, rồi ném [FolderException].
/// Tên được kiểm lại trong notifier nên không phụ thuộc giao diện.
class FoldersNotifier extends AsyncNotifier<List<Folder>> {
  @override
  Future<List<Folder>> build() => ref.watch(foldersRepositoryProvider).load();

  List<Folder> get _items => state.asData?.value ?? const [];
  FoldersRepository get _repo => ref.read(foldersRepositoryProvider);

  Future<T> _guard<T>(List<Folder> rollback, Future<T> Function() op) async {
    try {
      return await op();
    } on FolderException {
      state = AsyncData(rollback);
      rethrow;
    } catch (_) {
      state = AsyncData(rollback);
      throw const FolderException('Không thực hiện được. Kiểm tra mạng rồi thử lại.');
    }
  }

  Future<void> create(String name, int colorIndex) async {
    final err = validateFolderName(name, _items);
    if (err != null) throw FolderException(err);
    final before = _items;
    final created = await _guard(before, () => _repo.create(name.trim(), colorIndex));
    state = AsyncData([...before, created]);
  }

  Future<void> edit(String id, String name, int colorIndex) async {
    final err = validateFolderName(name, _items, exceptId: id);
    if (err != null) throw FolderException(err);
    final before = _items;
    state = AsyncData([for (final f in before) f.id == id ? f.copyWith(name: name.trim(), colorIndex: colorIndex) : f]);
    await _guard(before, () => _repo.update(id, name: name.trim(), colorIndex: colorIndex));
  }

  /// Đổi vị trí một bước; trả false nếu đã ở đầu/cuối. [undo] đưa thứ tự cũ về.
  Future<bool> move(String id, int delta) async {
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

  Future<void> restoreOrder(List<String> ids) async {
    final byId = {for (final f in _items) f.id: f};
    final before = _items;
    final ordered = [for (final id in ids) if (byId[id] != null) byId[id]!];
    state = AsyncData(ordered);
    await _guard(before, () => _repo.reorder(ids));
  }

  Future<void> delete(String id, {required bool notesToTrash}) async {
    final before = _items;
    state = AsyncData([for (final f in before) if (f.id != id) f]);
    await _guard(before, () => _repo.delete(id, notesToTrash: notesToTrash));
  }
}

final foldersProvider = AsyncNotifierProvider.autoDispose<FoldersNotifier, List<Folder>>(FoldersNotifier.new, retry: (_, _) => null);

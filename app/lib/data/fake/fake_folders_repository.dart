import 'dart:async';

import '../errors/err_code.dart';
import '../models/folder.dart';
import '../repositories/folders_repository.dart';

enum FakeFoldersScenario { normal, empty, loading, error }

/// Dữ liệu mẫu lấy từ design/prototype/assets/js/data.js, giữ trong bộ nhớ; chỉ dùng cho debug và test.
class FakeFoldersRepository implements FoldersRepository {
  FakeFoldersRepository([this.scenario = FakeFoldersScenario.normal]);
  final FakeFoldersScenario scenario;
  List<Folder>? _items;
  var _seq = 100;

  Future<void> _lag() => Future<void>.delayed(const Duration(milliseconds: 200));

  @override
  Future<List<Folder>> load() async {
    if (scenario == FakeFoldersScenario.loading) return Completer<List<Folder>>().future;
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (scenario == FakeFoldersScenario.error) throw FolderException(ErrCode.foldersLoadFail.msg);
    return _items ??= scenario == FakeFoldersScenario.empty
        ? <Folder>[]
        : [
            const Folder(id: 'f1', name: 'Họp hằng tuần', count: 4, colorIndex: 0),
            const Folder(id: 'f2', name: 'Ý tưởng sản phẩm', count: 3, colorIndex: 2),
            const Folder(id: 'f3', name: 'Khách hàng', count: 2, colorIndex: 4),
          ];
  }

  @override
  Future<Folder> create(String name, int colorIndex) async {
    await _lag();
    final f = Folder(id: 'f${_seq++}', name: name, count: 0, colorIndex: colorIndex);
    _items = [...?_items, f];
    return f;
  }

  @override
  Future<void> update(String id, {required String name, required int colorIndex}) async {
    await _lag();
    _items = [for (final f in _items ?? <Folder>[]) f.id == id ? f.copyWith(name: name, colorIndex: colorIndex) : f];
  }

  @override
  Future<void> reorder(List<String> idsInOrder) async {
    await _lag();
    final byId = {for (final f in _items ?? <Folder>[]) f.id: f};
    // Thư mục không có trong [idsInOrder] được giữ lại ở cuối, không bị xóa ngầm.
    final known = idsInOrder.where(byId.containsKey).toList();
    _items = [for (final id in known) byId[id]!, for (final f in _items ?? <Folder>[]) if (!known.contains(f.id)) f];
  }

  @override
  Future<void> delete(String id, {required bool notesToTrash}) async {
    await _lag();
    _items = [for (final f in _items ?? <Folder>[]) if (f.id != id) f];
  }
}

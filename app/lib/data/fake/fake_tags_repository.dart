import 'dart:async';

import '../errors/err_code.dart';
import '../models/tag.dart';
import '../repositories/tags_repository.dart';

enum FakeTagsScenario { normal, empty, loading, error }

/// Dữ liệu mẫu lấy từ design/prototype/screens/03-notes/note-tags.html, giữ trong bộ nhớ; chỉ dùng cho debug và test.
class FakeTagsRepository implements TagsRepository {
  FakeTagsRepository([this.scenario = FakeTagsScenario.normal]);
  final FakeTagsScenario scenario;
  List<Tag>? _items;
  var _seq = 100;

  Future<void> _lag() => Future<void>.delayed(const Duration(milliseconds: 200));

  @override
  Future<List<Tag>> load() async {
    if (scenario == FakeTagsScenario.loading) return Completer<List<Tag>>().future;
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (scenario == FakeTagsScenario.error) throw TagException(ErrCode.tagsLoadFail.msg);
    return _items ??= scenario == FakeTagsScenario.empty
        ? <Tag>[]
        : [
            const Tag(id: 't1', name: 'kế-hoạch', colorIndex: 0, count: 6),
            const Tag(id: 't2', name: 'khách-hàng', colorIndex: 4, count: 4),
            const Tag(id: 't3', name: 'ưu-tiên', colorIndex: 3, count: 3),
            const Tag(id: 't4', name: '設計', colorIndex: 2, count: 2),
            const Tag(id: 't5', name: 'retro', colorIndex: 1, count: 5),
          ];
  }

  @override
  Future<Tag> create(String name, int colorIndex) async {
    await _lag();
    final t = Tag(id: 't${_seq++}', name: name, colorIndex: colorIndex, count: 0);
    _items = [...?_items, t];
    return t;
  }

  @override
  Future<void> update(String id, {required String name, required int colorIndex}) async {
    await _lag();
    _items = [for (final t in _items ?? <Tag>[]) t.id == id ? t.copyWith(name: name, colorIndex: colorIndex) : t];
  }

  @override
  Future<void> merge(String fromId, String toId) async {
    await _lag();
    final items = _items ?? <Tag>[];
    final from = items.firstWhere((t) => t.id == fromId);
    _items = [for (final t in items) if (t.id != fromId) t.id == toId ? t.copyWith(count: t.count + from.count) : t];
  }

  @override
  Future<void> delete(String id) async {
    await _lag();
    _items = [for (final t in _items ?? <Tag>[]) if (t.id != id) t];
  }
}

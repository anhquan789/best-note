import 'dart:async';

import '../errors/err_code.dart';
import '../models/builtin_templates.dart';
import '../models/note_template.dart';
import '../repositories/templates_repository.dart';

enum FakeTemplatesScenario { normal, empty, loading, error }

/// Bản giả cho tới M2 (giữ trong bộ nhớ): chỉ trả MẪU CỦA TEAM; mẫu có sẵn do notifier ghép vào.
class FakeTemplatesRepository implements TemplatesRepository {
  FakeTemplatesRepository([this.scenario = FakeTemplatesScenario.normal]);
  final FakeTemplatesScenario scenario;
  List<NoteTemplate>? _items;
  var _seq = 100;

  Future<void> _lag() => Future<void>.delayed(const Duration(milliseconds: 200));

  @override
  Future<List<NoteTemplate>> load() async {
    if (scenario == FakeTemplatesScenario.loading) return Completer<List<NoteTemplate>>().future;
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (scenario == FakeTemplatesScenario.error) throw TemplateException(ErrCode.templatesLoadFail.msg);
    return _items ??= scenario == FakeTemplatesScenario.empty
        ? <NoteTemplate>[]
        : [
            NoteTemplate(
              id: 'c1',
              name: 'Họp 1-1 với khách',
              description: 'Mẫu của team, Linh tạo ngày 18/10.',
              icon: 'star',
              colorIndex: 3,
              blocks: builtInTemplates.first.blocks,
              custom: true,
              createdBy: 'Linh Trần',
            ),
          ];
  }

  @override
  Future<NoteTemplate> create(String name, List<TemplateBlock> blocks) async {
    await _lag();
    final t = NoteTemplate(id: 'c${_seq++}', name: name, description: 'Mẫu của team.', icon: 'star', colorIndex: 3, blocks: blocks, custom: true, createdBy: 'Bạn');
    _items = [...?_items, t];
    return t;
  }

  @override
  Future<void> rename(String id, String name) async {
    await _lag();
    _items = [for (final t in _items ?? <NoteTemplate>[]) t.id == id ? t.copyWith(name: name) : t];
  }

  @override
  Future<void> delete(String id) async {
    await _lag();
    _items = [for (final t in _items ?? <NoteTemplate>[]) if (t.id != id) t];
  }

  @override
  Future<void> restore(NoteTemplate template, {required int index}) async {
    await _lag();
    final items = [...?_items];
    items.insert(index.clamp(0, items.length), template);
    _items = items;
  }
}

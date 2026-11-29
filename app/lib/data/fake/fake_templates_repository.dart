import 'dart:async';

import '../models/note_template.dart';
import '../repositories/templates_repository.dart';

enum FakeTemplatesScenario { normal, empty, loading, error }

NoteTemplate _builtIn(String id, String name, String desc, String icon, int color, List<TemplateBlock> b) =>
    NoteTemplate(id: id, name: name, description: desc, icon: icon, colorIndex: color, blocks: b);

const _t = TemplateBlockKind.title, _h = TemplateBlockKind.heading, _p = TemplateBlockKind.paragraph, _c = TemplateBlockKind.task;

/// Bốn mẫu có sẵn lấy từ design/prototype/screens/03-notes/note-templates.html (chỉ bản tiếng Việt, i18n ở bước sau).
final List<NoteTemplate> builtInTemplates = [
  _builtIn('meeting', 'Họp', 'Thời gian, người dự, chương trình, quyết định và công việc.', 'users', 0, const [
    TemplateBlock(_t, 'Họp: [Chủ đề]'),
    TemplateBlock(_h, 'Thời gian'),
    TemplateBlock(_p, '[Ngày] · [Giờ] · Phòng Sen'),
    TemplateBlock(_h, 'Người tham dự'),
    TemplateBlock(_p, '@Quân  @Linh  @田中'),
    TemplateBlock(_h, 'Chương trình'),
    TemplateBlock(_p, '1. Cập nhật tiến độ'),
    TemplateBlock(_p, '2. Vấn đề cần quyết'),
    TemplateBlock(_h, 'Quyết định'),
    TemplateBlock(_p, '—'),
    TemplateBlock(_h, 'Công việc'),
    TemplateBlock(_c, '[Việc] — @người — hạn'),
  ]),
  _builtIn('retro', 'Retro', 'Nhìn lại sprint: điều tốt, điều cần cải thiện, hành động.', 'repeat', 2, const [
    TemplateBlock(_t, 'Retro sprint [số]'),
    TemplateBlock(_h, 'Tốt'),
    TemplateBlock(_p, '• '),
    TemplateBlock(_h, 'Cần cải thiện'),
    TemplateBlock(_p, '• '),
    TemplateBlock(_h, 'Thử nghiệm'),
    TemplateBlock(_p, '• '),
    TemplateBlock(_h, 'Hành động'),
    TemplateBlock(_c, '[Hành động] — @người'),
  ]),
  _builtIn('todo', 'Danh sách công việc', 'Danh sách ô tích gọn cho một ngày hoặc một tuần.', 'checklist', 4, const [
    TemplateBlock(_t, 'Công việc tuần này'),
    TemplateBlock(_h, 'Ưu tiên'),
    TemplateBlock(_c, '[Việc quan trọng nhất]'),
    TemplateBlock(_c, '[Việc thứ hai]'),
    TemplateBlock(_h, 'Khác'),
    TemplateBlock(_c, ''),
    TemplateBlock(_c, ''),
    TemplateBlock(_c, ''),
  ]),
  _builtIn('minutes', 'Biên bản họp', 'Biên bản chuẩn song ngữ Việt–Nhật: 議事録.', 'file', 1, const [
    TemplateBlock(_t, '議事録 / Biên bản'),
    TemplateBlock(_h, '日時 · Thời gian'),
    TemplateBlock(_p, '[2026/__/__] [__:__]'),
    TemplateBlock(_h, '出席者 · Người dự'),
    TemplateBlock(_p, '田中 · 佐藤 · Quân · Linh'),
    TemplateBlock(_h, '議題 · Nội dung'),
    TemplateBlock(_p, '1. '),
    TemplateBlock(_h, '決定事項 · Quyết định'),
    TemplateBlock(_p, '—'),
    TemplateBlock(_h, '次回 · Lần họp sau'),
    TemplateBlock(_p, '[日付]'),
  ]),
];

/// Bản giả cho tới M2 (giữ trong bộ nhớ): chỉ dùng cho debug và test.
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
    if (scenario == FakeTemplatesScenario.error) throw const TemplateException('Chưa tải được mẫu. Thử lại khi có mạng.');
    return _items ??= scenario == FakeTemplatesScenario.empty
        ? <NoteTemplate>[]
        : [
            ...builtInTemplates,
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
  Future<void> restore(NoteTemplate template) async {
    await _lag();
    _items = [...?_items, template];
  }
}

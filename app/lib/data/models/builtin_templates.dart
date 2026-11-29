import 'note_template.dart';

/// Bốn mẫu có sẵn là NỘI DUNG SẢN PHẨM (không phải dữ liệu thử): luôn có ở mọi repository, thật hay giả.
/// Repository chỉ trả mẫu của team; `TemplatesNotifier` ghép mẫu có sẵn lên đầu danh sách.
/// Lấy từ design/prototype/screens/03-notes/note-templates.html (chỉ bản tiếng Việt, i18n ở bước sau).
NoteTemplate _builtIn(String id, String name, String desc, String icon, int color, List<TemplateBlock> b) =>
    NoteTemplate(id: id, name: name, description: desc, icon: icon, colorIndex: color, blocks: b);

const _t = TemplateBlockKind.title, _h = TemplateBlockKind.heading, _p = TemplateBlockKind.paragraph, _c = TemplateBlockKind.task;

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

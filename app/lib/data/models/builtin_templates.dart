import 'dart:ui' show Locale;

import '../../l10n/app_localizations.dart';
import 'note_template.dart';

/// Bốn mẫu có sẵn là NỘI DUNG SẢN PHẨM (không phải dữ liệu thử): luôn có ở mọi repository, thật hay giả.
/// Repository chỉ trả mẫu của team; `TemplatesNotifier` ghép mẫu có sẵn lên đầu danh sách theo ngôn ngữ đang chọn.
/// Chữ nằm ở ARB (`tpl*`). Khối của mẫu được chép vào ghi chú mới và LƯU như nội dung ghi chú, nên chữ chốt theo ngôn ngữ lúc dùng mẫu.
/// Lấy từ design/prototype/screens/03-notes/note-templates.html.
NoteTemplate _builtIn(String id, String name, String desc, String icon, int color, List<TemplateBlock> b) =>
    NoteTemplate(id: id, name: name, description: desc, icon: icon, colorIndex: color, blocks: b);

const _t = TemplateBlockKind.title, _h = TemplateBlockKind.heading, _p = TemplateBlockKind.paragraph, _c = TemplateBlockKind.task;

List<NoteTemplate> builtInTemplatesFor(AppLocalizations l) => [
      _builtIn('meeting', l.tplMeetName, l.tplMeetDesc, 'users', 0, [
        TemplateBlock(_t, l.tplMeetTitle),
        TemplateBlock(_h, l.tplMeetTime),
        TemplateBlock(_p, l.tplMeetTimeBody),
        TemplateBlock(_h, l.tplMeetAttendees),
        TemplateBlock(_p, l.tplMeetAttendeesBody),
        TemplateBlock(_h, l.tplMeetAgenda),
        TemplateBlock(_p, l.tplMeetAgenda1),
        TemplateBlock(_p, l.tplMeetAgenda2),
        TemplateBlock(_h, l.tplMeetDecisions),
        TemplateBlock(_p, l.tplDash),
        TemplateBlock(_h, l.tplMeetTasks),
        TemplateBlock(_c, l.tplMeetTaskBody),
      ]),
      _builtIn('retro', l.tplRetroName, l.tplRetroDesc, 'repeat', 2, [
        TemplateBlock(_t, l.tplRetroTitle),
        TemplateBlock(_h, l.tplRetroGood),
        TemplateBlock(_p, l.tplBullet),
        TemplateBlock(_h, l.tplRetroImprove),
        TemplateBlock(_p, l.tplBullet),
        TemplateBlock(_h, l.tplRetroTry),
        TemplateBlock(_p, l.tplBullet),
        TemplateBlock(_h, l.tplRetroActions),
        TemplateBlock(_c, l.tplRetroActionBody),
      ]),
      _builtIn('todo', l.tplTodoName, l.tplTodoDesc, 'checklist', 4, [
        TemplateBlock(_t, l.tplTodoTitle),
        TemplateBlock(_h, l.tplTodoPriority),
        TemplateBlock(_c, l.tplTodoFirst),
        TemplateBlock(_c, l.tplTodoSecond),
        TemplateBlock(_h, l.tplTodoOther),
        const TemplateBlock(_c, ''),
        const TemplateBlock(_c, ''),
        const TemplateBlock(_c, ''),
      ]),
      _builtIn('minutes', l.tplMinName, l.tplMinDesc, 'file', 1, [
        TemplateBlock(_t, l.tplMinTitle),
        TemplateBlock(_h, l.tplMinWhen),
        TemplateBlock(_p, l.tplMinDateBody),
        TemplateBlock(_h, l.tplMinWho),
        TemplateBlock(_p, l.tplMinWhoBody),
        TemplateBlock(_h, l.tplMinTopics),
        TemplateBlock(_p, l.tplMinNum),
        TemplateBlock(_h, l.tplMinDecisions),
        TemplateBlock(_p, l.tplDash),
        TemplateBlock(_h, l.tplMinNext),
        TemplateBlock(_p, l.tplMinNextBody),
      ]),
    ];

/// Mẫu có sẵn bằng tiếng Việt: mặc định cho test và dữ liệu giả; nơi hiển thị dùng [builtInTemplatesFor] theo ngôn ngữ đang chọn.
final List<NoteTemplate> builtInTemplates = builtInTemplatesFor(lookupAppLocalizations(const Locale('vi')));

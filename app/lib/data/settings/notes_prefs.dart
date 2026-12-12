import 'setting_scopes.dart';

/// SCR-SET-NOTES: cài đặt trình soạn thảo, theo tài khoản.
const defNotesFolder = SettingDef('notes_folder', SettingScope.account, '', sensitive: true);
const defNotesFontScale = SettingDef('notes_font_scale', SettingScope.account, 100);
const defNotesLineHeight = SettingDef('notes_line_height', SettingScope.account, 165);
const defNotesAutoChecklist = SettingDef('notes_auto_checklist', SettingScope.account, true);
const defNotesSpell = SettingDef('notes_spell', SettingScope.account, true);
const defNotesOpenLast = SettingDef('notes_open_last', SettingScope.account, false);

const notesFontScaleChoices = [85, 100, 115, 130];

/// Giãn dòng theo phần trăm (165 = 1,65).
const notesLineHeightChoices = [140, 165, 190];

int normalizeNotesFontScale(Object? v) => v is int && notesFontScaleChoices.contains(v) ? v : 100;
int normalizeNotesLineHeight(Object? v) => v is int && notesLineHeightChoices.contains(v) ? v : 165;

class NotesPrefs {
  const NotesPrefs({this.fontScale = 100, this.lineHeight = 165, this.autoChecklist = true, this.spell = true, this.openLast = false, this.folderId = ''});
  final int fontScale, lineHeight;
  final bool autoChecklist, spell, openLast;

  /// Rỗng = không có thư mục mặc định.
  final String folderId;
}

/// Đọc cài đặt; giá trị ngoài lựa chọn về mặc định. [knownFolderIds] (nếu có): thư mục đã bị xóa thì về "Không có".
NotesPrefs readNotesPrefs(ScopedValues v, {Set<String>? knownFolderIds}) {
  final folder = v.valueOf(defNotesFolder) as String;
  return NotesPrefs(
    fontScale: normalizeNotesFontScale(v.valueOf(defNotesFontScale)),
    lineHeight: normalizeNotesLineHeight(v.valueOf(defNotesLineHeight)),
    autoChecklist: v.valueOf(defNotesAutoChecklist) as bool,
    spell: v.valueOf(defNotesSpell) as bool,
    openLast: v.valueOf(defNotesOpenLast) as bool,
    folderId: knownFolderIds == null || knownFolderIds.contains(folder) ? folder : '',
  );
}

const notesDefs = [defNotesFolder, defNotesFontScale, defNotesLineHeight, defNotesAutoChecklist, defNotesSpell, defNotesOpenLast];

ScopedValues resetNotesPrefs(ScopedValues v) => notesDefs.fold(v, (acc, d) => acc.reset(d));

class PreviewLine {
  const PreviewLine({required this.text, this.isTask = false, this.done = false});
  final String text;
  final bool isTask, done;
}

final _taskStart = RegExp(r'^\[( |x|X)?\]\s?');

/// "Gõ [] tự thành checklist" ở trình soạn thảo: đoạn bắt đầu bằng `[]`, `[ ]` hoặc `[x]` thành một việc; trả chữ đã bỏ tiền tố và đã xong hay chưa, hoặc null.
({String text, bool done})? autoChecklistOf(String text) {
  final m = _taskStart.firstMatch(text);
  if (m == null) return null;
  return (text: text.replaceFirst(_taskStart, ''), done: (m.group(1) ?? '').toLowerCase() == 'x');
}

/// Xem trước "gõ [] tự thành checklist": mỗi dòng bắt đầu bằng `[]`, `[ ]` hoặc `[x]` là một việc khi [enabled].
List<PreviewLine> checklistPreview(String text, {required bool enabled}) {
  if (text.isEmpty) return const [];
  return [
    for (final line in text.split('\n'))
      if (enabled && _taskStart.hasMatch(line))
        PreviewLine(text: line.replaceFirst(_taskStart, '').trim(), isTask: true, done: (_taskStart.firstMatch(line)!.group(1) ?? '').toLowerCase() == 'x')
      else
        PreviewLine(text: line),
  ];
}

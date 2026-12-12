import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Q114 (WP-19): bộ dò `Container(width: <số>` / `height: <số>` cứng (kiểu mà `features_no_magic_spacing_test.dart` và bánh cóc ở
/// `core_no_magic_spacing_ratchet_test.dart` không bắt vì chỉ xét `SizedBox`, `EdgeInsets*`, `Radius.circular`). Số đứng riêng trong biểu thức
/// cũng bị bắt (`width: on ? 40 : 0`); token (`AppTokens.s1`), biến và hệ số nhân/chia thì không. Chỉ xét đối số ở độ sâu ngoặc cấp 1.
List<String> magicContainerSizes(String src) {
  final hits = <String>[];
  final loose = RegExp(r'(?<![\w.*/]\s{0,3})(?<![\w.])(\d+(?:\.\d+)?)(?![\w.])');

  List<String> args(int open) {
    var depth = 0, start = open + 1;
    final out = <String>[];
    for (var i = open; i < src.length; i++) {
      final c = src[i];
      if (c == '(' || c == '[' || c == '{') {
        depth++;
      } else if (c == ')' || c == ']' || c == '}') {
        depth--;
        if (depth == 0) {
          out.add(src.substring(start, i).trim());
          return out;
        }
      } else if (c == ',' && depth == 1) {
        out.add(src.substring(start, i).trim());
        start = i + 1;
      }
    }
    return out;
  }

  for (final m in RegExp(r'(?<![\w.])Container\(').allMatches(src)) {
    for (final a in args(m.end - 1)) {
      final kv = RegExp(r'^(width|height):\s*(.+)$', dotAll: true).firstMatch(a);
      if (kv != null && loose.allMatches(kv.group(2)!).any((x) => double.parse(x.group(1)!) != 0)) {
        hits.add('Container ${src.substring(m.start, (m.start + 60).clamp(0, src.length)).replaceAll('\n', ' ')}');
      }
    }
  }
  return hits;
}

/// Trần theo tệp (cả `lib/features`): số tham số `width:`/`height:` cứng của `Container`. Chỉ được giảm; tệp không có ở đây phải sạch; ít hơn trần cũng đỏ
/// (phải hạ). Việc dọn dần ở các PR riêng, mỗi PR hạ trần của tệp mình sửa. Lý do chung: vi phạm có sẵn khi thêm bộ dò (Q114).
const _reason = 'vi phạm có sẵn khi thêm bộ dò Container (Q114); đổi sang AppTokens.* hoặc widget dùng chung ở PR riêng rồi hạ trần';
const _existing = <String, int>{
  'core/router/app_shell.dart': 2,
  'core/widgets/app_lock_gate.dart': 2,
  'core/widgets/assign_task_sheet.dart': 6,
  'core/widgets/logout_sheet.dart': 8,
  'core/widgets/member_widgets.dart': 7,
  'core/widgets/role_sheet.dart': 4,
  'core/widgets/share_note_sheet.dart': 10,
  'features/attachments/attachments_page.dart': 2,
  'features/auth/choose_page.dart': 9,
  'features/auth/consent_page.dart': 2,
  'features/auth/delete/delete_confirm_page.dart': 9,
  'features/auth/delete/delete_done_page.dart': 4,
  'features/auth/delete/delete_info_page.dart': 2,
  'features/auth/delete/delete_owner_page.dart': 4,
  'features/auth/intro_page.dart': 9,
  'features/auth/legal_page.dart': 5,
  'features/auth/profile_page.dart': 8,
  'features/auth/welcome_page.dart': 9,
  'features/calendar/calendar_date_page.dart': 10,
  'features/calendar/calendar_day_page.dart': 6,
  'features/calendar/calendar_event_edit_page.dart': 2,
  'features/calendar/calendar_event_page.dart': 4,
  'features/calendar/calendar_list_page.dart': 5,
  'features/calendar/calendar_page.dart': 8,
  'features/calendar/calendar_week_page.dart': 2,
  'features/calendar/color_sheet.dart': 4,
  'features/calendar/invitees_sheet.dart': 4,
  'features/calendar/repeat_sheet.dart': 4,
  'features/calendar/scope_chooser.dart': 4,
  'features/calendar/timezone_sheet.dart': 4,
  'features/calendar/widgets/calendar_chrome.dart': 2,
  'features/calendar/widgets/day_tasks.dart': 2,
  'features/calendar/widgets/hour_grid.dart': 10,
  'features/editor/editor_page.dart': 4,
  'features/folders/folders_page.dart': 4,
  'features/notes/new_note_page.dart': 7,
  'features/notes/notes_gallery_page.dart': 1,
  'features/notes/notes_page.dart': 2,
  'features/notes/pinned_page.dart': 1,
  'features/notes/quick_note_page.dart': 2,
  'features/notes/templates_page.dart': 4,
  'features/notes/widgets/note_row.dart': 5,
  'features/notes/widgets/notes_header.dart': 9,
  'features/settings/about_page.dart': 2,
  'features/settings/account_page.dart': 2,
  'features/settings/appearance_page.dart': 6,
  'features/settings/settings_page.dart': 2,
  'features/settings/text_size_page.dart': 2,
  'features/sync/sync_conflict_page.dart': 4,
  'features/sync/sync_widgets.dart': 2,
  'features/tags/tags_page.dart': 4,
  'features/workspace/create_page.dart': 4,
  'features/workspace/join_page.dart': 11,
};

Map<String, int> measure(Directory lib) {
  final out = <String, int>{};
  for (final f in lib.listSync(recursive: true).whereType<File>()) {
    if (!f.path.endsWith('.dart')) continue;
    final n = magicContainerSizes(f.readAsStringSync()).length;
    if (n > 0) out[f.path.substring(lib.path.length + 1)] = n;
  }
  return out;
}

List<(String, int, int)> drift(Map<String, int> found, Map<String, int> ceiling) => [
      for (final k in {...found.keys, ...ceiling.keys})
        if ((found[k] ?? 0) != (ceiling[k] ?? 0)) (k, found[k] ?? 0, ceiling[k] ?? 0),
    ];

void main() {
  test('bộ dò: bắt số cứng (kể cả thập phân, số riêng trong biểu thức), bỏ qua token, số 0, biến, hệ số, tên khác', () {
    const bad = '''
      Container(width: 40, height: 4, color: c);
      Container(width: 2.5);
      Container(height: on ? 12 : 0);
      Container(margin: m, width: 7);
    ''';
    expect(magicContainerSizes(bad).length, 5);
    const good = '''
      Container(width: AppTokens.s10, height: AppTokens.s1);
      Container(width: 0, height: size);
      Container(width: AppTokens.s2 * 1.5);
      AnimatedContainer(width: 40);
      SizedBox(width: 40);
      Container(constraints: BoxConstraints(maxWidth: 40), padding: EdgeInsets.zero);
    ''';
    expect(magicContainerSizes(good), isEmpty);
  });

  test('bộ so: vượt trần, ít hơn trần, tệp mới đều bị báo', () {
    expect(drift({'a': 2}, {'a': 2}), isEmpty);
    expect(drift({'a': 3}, {'a': 2}), [('a', 3, 2)]);
    expect(drift({'a': 1}, {'a': 2}), [('a', 1, 2)]);
    expect(drift({'b': 1}, const {}), [('b', 1, 0)]);
  });

  test('không còn thanh kéo Container(width: 40, height: 4) ở app/lib: dùng SheetGrabber', () {
    final left = <String>[];
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      if (RegExp(r'Container\(\s*(?:[a-z]+:[^,]*,\s*)?width:\s*40,\s*height:\s*4\s*[,)]').hasMatch(f.readAsStringSync())) left.add(f.path);
    }
    expect(left, isEmpty, reason: 'dùng SheetGrabber ở core/widgets/sheet_parts.dart: $left');
  });

  test('Container có width/height số cứng: số theo từng tệp đúng bằng trần (chỉ được giảm)', () {
    final d = drift(measure(Directory('lib')), _existing);
    expect(d, isEmpty, reason: 'khác trần (tệp, đo được, trần): $d. Vượt trần: dùng AppTokens.*. Ít hơn: hạ trần ở _existing (xóa tệp nếu về 0).');
  });

  test('lý do ghi rõ', () => expect(_reason.length, greaterThanOrEqualTo(40)));
}

import 'package:best_note/data/providers/scoped_settings_providers.dart';
import 'package:best_note/features/settings/notes_prefs_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';
import 'support.dart';

/// SCR-SET-NOTES
void main() {
  setUpAll(loadTestFonts);

  testWidgets('hiện mặc định; đổi cỡ chữ, giãn dòng và công tắc được lưu và đọc lại', (tester) async {
    final c = await openPage(tester, const NotesPrefsPage());
    expect(find.text('Ghi chú'), findsWidgets);
    var p = c.read(notesPrefsProvider);
    expect((p.fontScale, p.lineHeight, p.autoChecklist, p.spell, p.openLast), (100, 165, true, true, false));

    await tapKey(tester, 'notes-size-115');
    await tapKey(tester, 'notes-line-190');
    await tapKey(tester, 'notes-auto-switch');
    await tapKey(tester, 'notes-last-switch');
    p = c.read(notesPrefsProvider);
    expect((p.fontScale, p.lineHeight, p.autoChecklist, p.openLast), (115, 190, false, true));
  });

  testWidgets('cài đặt đã lưu được đọc lại khi mở lại màn', (tester) async {
    await openPage(tester, const NotesPrefsPage(), prefs: {'pref.scoped': '{"account:notes_font_scale":130,"account:notes_spell":false}'});
    final sw = tester.widget<Switch>(find.byKey(const Key('notes-spell-switch')));
    expect(sw.value, isFalse);
    expect(find.bySemanticsLabel('130%'), findsOneWidget);
  });

  testWidgets('ô thử: bật thì [] thành việc, tắt thì giữ chữ', (tester) async {
    await openPage(tester, const NotesPrefsPage());
    expect(find.text('Gửi báo giá'), findsOneWidget);
    expect(find.text('[] Gửi báo giá'), findsNothing);
    await tapKey(tester, 'notes-auto-switch');
    expect(find.text('[] Gửi báo giá'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('notes-try')), '[x] Xong rồi');
    await tester.pump();
    expect(find.text('[x] Xong rồi'), findsWidgets);
  });

  testWidgets('đặt lại nhóm này đưa mọi thứ về mặc định', (tester) async {
    final c = await openPage(tester, const NotesPrefsPage());
    await tapKey(tester, 'notes-size-85');
    await tapKey(tester, 'notes-spell-switch');
    await tapKey(tester, 'notes-reset');
    final p = c.read(notesPrefsProvider);
    expect((p.fontScale, p.spell), (100, true));
  });

  testWidgets('không tràn ở chữ 200% và chế độ tối', (tester) async {
    await openPage(tester, const NotesPrefsPage(), scale: 2, b: Brightness.dark);
    expect(tester.takeException(), isNull);
  });

  testWidgets('lựa chọn thư mục mặc định có "Không có" và được đánh dấu', (tester) async {
    final c = await openPage(tester, const NotesPrefsPage());
    expect(find.byKey(const Key('notes-folder-none')), findsOneWidget);
    expect(c.read(notesPrefsProvider).folderId, '');
  });
}

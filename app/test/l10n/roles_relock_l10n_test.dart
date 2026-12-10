import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/models/member.dart';
import 'package:best_note/data/repositories/members_repository.dart';
import 'package:best_note/data/security/note_lock.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/l10n/error_l10n.dart';
import 'package:best_note/l10n/note_text_l10n.dart';
import 'package:best_note/l10n/role_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

class _S extends SessionNotifier {
  _S(this.s);
  final SessionState s;
  @override
  SessionState build() => s;
}

const _ready = SessionState(signedIn: true, consented: true, workspaceChosen: true);

Future<void> open(WidgetTester tester, String route, SessionState session, String lang, {double scale = 1, bool dark = false}) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({'pref.language': lang, if (dark) 'pref.themeMode': 'dark', if (scale != 1) 'pref.textScale': (scale * 100).round()});
  final sp = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(overrides: [sharedPreferencesProvider.overrideWithValue(sp), sessionProvider.overrideWith(() => _S(session))], child: const BestNoteApp()));
  await tester.pump(const Duration(seconds: 1));
  ProviderScope.containerOf(tester.element(find.byType(BestNoteApp))).read(routerProvider).go(route);
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

/// Q61 lát 4: chữ của vai trò và của lựa chọn khóa lại nằm ở ARB, không còn ở mô hình/tầng dữ liệu.
void main() {
  setUpAll(loadTestFonts);
  final vi = lookupAppLocalizations(const Locale('vi')), en = lookupAppLocalizations(const Locale('en')), ja = lookupAppLocalizations(const Locale('ja'));

  test('nhãn "Khóa lại sau" theo ngôn ngữ, đủ cho mọi lựa chọn', () {
    expect([for (final r in NoteRelock.values) vi.noteRelockLabel(r)], ['Ngay', '1 phút', '5 phút'], reason: 'tiếng Việt giữ nguyên bản gốc');
    expect([for (final r in NoteRelock.values) en.noteRelockLabel(r)], ['Immediately', '1 minute', '5 minutes']);
    expect([for (final r in NoteRelock.values) ja.noteRelockLabel(r)], ['すぐに', '1分後', '5分後']);
  });

  test('thông báo vai trò bị đổi ở nơi khác: tên vai trò cũng được dịch', () {
    final e = MemberException.conflict(const Member(id: 'u2', name: 'Hà Lê', initial: 'H', colorIndex: 1, role: WorkspaceRole.viewer));
    expect(e.message, 'Vai trò của Hà Lê vừa được đổi thành Người xem', reason: 'message vẫn là tiếng Việt từ ARB');
    expect(vi.errMsg(e.message), e.message);
    expect(en.errMsg(e.message), en.errRoleChangedElsewhere('Hà Lê', 'Viewer'));
    expect(ja.errMsg(e.message), ja.errRoleChangedElsewhere('Hà Lê', '閲覧者'));
    expect(en.errMsg(e.message), isNot(contains('Người xem')));
  });

  for (final lang in ['ja', 'en']) {
    testWidgets('$lang: màn Khóa ghi chú hiện đúng nhãn khóa lại sau khi bật khóa', (tester) async {
      await open(tester, '/notes/edit/n2/lock', _ready, lang);
      await tester.tap(find.byKey(const Key('nl-switch')));
      await tester.pump(const Duration(milliseconds: 400));
      final l = lang == 'ja' ? ja : en;
      for (final r in NoteRelock.values) {
        expect(find.text(l.noteRelockLabel(r)), findsWidgets, reason: '$lang ${r.name}');
      }
      expect(find.text('Ngay'), findsNothing);
      expect(find.text('1 phút'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}

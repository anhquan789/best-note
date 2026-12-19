import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/l10n/app_localizations.dart';

import 'dart:io';

import 'package:best_note/core/models/workspace_role.dart';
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

const _ready = SessionState(
  signedIn: true,
  consented: true,
  workspaceChosen: true,
);

Future<void> open(
  WidgetTester tester,
  String route,
  SessionState session,
  String lang, {
  double scale = 1,
  bool dark = false,
}) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    'pref.language': lang,
    if (dark) 'pref.themeMode': 'dark',
    if (scale != 1) 'pref.textScale': (scale * 100).round(),
  });
  final sp = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sp),
        sessionProvider.overrideWith(() => _S(session)),
      ],
      child: const BestNoteApp(),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
  ProviderScope.containerOf(tester.element(find.byType(BestNoteApp)))
      .read(routerProvider)
      .go(route);
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

/// Q56 đợt 11: nhãn vai trò theo ngôn ngữ và thanh điều hướng dưới.
void main() {
  setUpAll(loadTestFonts);

  test('tên và mô tả vai trò đổi theo ngôn ngữ, đủ cho mọi vai trò', () {
    final vi = lookupAppLocalizations(const Locale('vi')),
        en = lookupAppLocalizations(const Locale('en')),
        ja = lookupAppLocalizations(const Locale('ja'));
    // Q61: mô hình không còn chữ; kỳ vọng tiếng Việt cũ (từng là `role.label/description/abilities`) được ghi thẳng ở đây.
    const viNames = {WorkspaceRole.owner: 'Chủ sở hữu', WorkspaceRole.admin: 'Quản trị viên', WorkspaceRole.editor: 'Người chỉnh sửa', WorkspaceRole.commenter: 'Người bình luận', WorkspaceRole.viewer: 'Người xem'};
    const viDescriptions = {
      WorkspaceRole.owner: 'Quản lý mọi thứ: thành viên, gói, xóa không gian làm việc, chuyển quyền.',
      WorkspaceRole.admin: 'Quản lý thành viên và cài đặt chung; không xóa được không gian làm việc.',
      WorkspaceRole.editor: 'Tạo, sửa, xóa ghi chú, sự kiện và công việc.',
      WorkspaceRole.commenter: 'Đọc mọi thứ và bình luận; không sửa nội dung.',
      WorkspaceRole.viewer: 'Chỉ đọc.',
    };
    const viAbilities = {
      WorkspaceRole.commenter: (['Đọc mọi thứ và bình luận'], ['Sửa nội dung']),
      WorkspaceRole.viewer: (['Đọc ghi chú và lịch'], ['Bình luận hoặc sửa']),
      WorkspaceRole.owner: (['Xem và sửa mọi ghi chú', 'Tạo sự kiện lịch, giao việc'], ['Mời hay xóa thành viên']),
      WorkspaceRole.admin: (['Xem và sửa mọi ghi chú', 'Tạo sự kiện lịch, giao việc'], ['Mời hay xóa thành viên']),
      WorkspaceRole.editor: (['Xem và sửa mọi ghi chú', 'Tạo sự kiện lịch, giao việc'], ['Mời hay xóa thành viên']),
    };
    for (final r in WorkspaceRole.values) {
      expect(vi.roleName(r), viNames[r], reason: 'tiếng Việt giữ nguyên bản gốc');
      expect(vi.roleDescription(r), viDescriptions[r], reason: 'tiếng Việt giữ nguyên bản gốc');
      expect(en.roleName(r), isNot(vi.roleName(r)));
      expect(ja.roleName(r), isNot(en.roleName(r)));
      expect(vi.roleAbilities(r).$1, viAbilities[r]!.$1, reason: 'tiếng Việt giữ nguyên bản gốc');
      expect(vi.roleAbilities(r).$2, viAbilities[r]!.$2);
      expect(ja.roleAbilities(r).$1, isNotEmpty);
    }
    expect(
      (en.navNotes, en.navCalendar, en.navNotifications, en.navSettings),
      ('Notes', 'Calendar', 'Notifications', 'Settings'),
    );
    expect(
      (ja.navNotes, ja.navCalendar, ja.navNotifications, ja.navSettings),
      ('ノート', 'カレンダー', '通知', '設定'),
    );
  });

  test(
    'giao diện không còn dùng nhãn/mô tả vai trò tiếng Việt của mô hình',
    () {
      final bad = RegExp(
        r'\brole\.(label|description)\b|\.abilities\b|\b[mw]\.role\.(label|description)\b',
      );
      final hits = <String>[];
      for (final dir in ['lib/features', 'lib/core/widgets']) {
        for (final f in Directory(dir).listSync(recursive: true)) {
          if (f is! File || !f.path.endsWith('.dart')) continue;
          if (bad.hasMatch(f.readAsStringSync())) hits.add(f.path);
        }
      }
      expect(
        hits,
        isEmpty,
        reason: 'dùng context.l10n.roleName/roleDescription/roleAbilities',
      );
    },
  );

  for (final lang in ['ja', 'en']) {
    testWidgets(
      '$lang: thanh điều hướng dưới đúng ngôn ngữ, không tràn ở 200% tối',
      (tester) async {
        await open(tester, '/notes', _ready, lang, scale: 2, dark: true);
        final want = lang == 'ja'
            ? ['ノート', 'カレンダー', '設定']
            : ['Notes', 'Calendar', 'Settings'];
        for (final w in want) {
          expect(find.text(w), findsWidgets);
        }
        expect(find.text('Cài đặt'), findsNothing);
        expect(find.text('Lịch'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final route in ['/settings/members/roles', '/settings/members']) {
    for (final lang in ['ja', 'en']) {
      testWidgets(
        '$lang ở $route: tên vai trò và ma trận quyền đúng ngôn ngữ, không tràn ở 200% tối',
        (tester) async {
          await open(tester, route, _ready, lang, scale: 2, dark: true);
          expect(tester.takeException(), isNull);
          final texts = tester
              .widgetList<Text>(find.byType(Text))
              .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '')
              .join('\n');
          expect(
            RegExp(
              r'Chủ sở hữu|Quản trị viên|Người chỉnh sửa|Người xem|Người bình luận|Xem ghi chú|Chuyển quyền|Xóa không gian',
            ).hasMatch(texts),
            isFalse,
            reason: texts,
          );
        },
      );
    }
  }
}

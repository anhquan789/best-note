import 'dart:convert';
import 'dart:io';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/share_note_sheet.dart';
import 'package:best_note/core/widgets/workspace_switcher_sheet.dart';
import 'package:best_note/data/fake/fake_share_link_gateway.dart';
import 'package:best_note/data/providers/share_link_providers.dart';
import 'package:best_note/features/notes/new_note_page.dart';
import 'package:best_note/features/notes/notes_page.dart';
import 'package:best_note/features/plans/plan_current_page.dart';
import 'package:best_note/features/settings/language_page.dart';
import 'package:best_note/features/settings/settings_catalog.dart';
import 'package:best_note/features/settings/settings_l10n.dart';
import 'package:best_note/features/settings/settings_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

/// Q260: không nút nào chỉ để báo "sẽ có ở bước sau".
class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

class _SignedIn extends SessionNotifier {
  @override
  SessionState build() => const SessionState(signedIn: true, consented: true, workspaceChosen: true);
}

const _phrases = {'vi': ['bước sau', 'các bước sau'], 'en': ['later step', 'step by step'], 'ja': ['ステップで追加', 'ステップで行', '順次']};

/// Khóa được phép giữ cụm trên, kèm lý do.
const _allowed = {
  'settingsM2StudioApplyNote': 'ghi chú nói tùy chọn ở Studio mới chỉ xem trước, không phải nút bấm',
};

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
}

Future<void> _open(WidgetTester tester, Widget page, {WorkspaceRole role = WorkspaceRole.owner, List<Object> overrides = const []}) async {
  await tester.binding.setSurfaceSize(const Size(402, 2000));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => Scaffold(body: page)),
    for (final p in ['/settings/members', '/settings/help', '/settings/workspace']) GoRoute(path: p, builder: (_, _) => Scaffold(body: Text('MÀN $p'))),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [currentRoleProvider.overrideWith(() => _Role(role)), ...overrides.cast()],
    child: MaterialApp.router(theme: buildTheme(Brightness.light), routerConfig: router),
  ));
  await _settle(tester);
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  setUpAll(loadTestFonts);
  final vi = lookupAppLocalizations(const Locale('vi'));

  test('không chuỗi nào hứa "sẽ có ở bước sau"', () {
    final bad = <String>[];
    for (final MapEntry(key: lang, value: phrases) in _phrases.entries) {
      final arb = jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map<String, dynamic>;
      for (final MapEntry(:key, :value) in arb.entries) {
        if (key.startsWith('@') || _allowed.containsKey(key) || value is! String) continue;
        if (phrases.any(value.toLowerCase().contains)) bad.add('$lang $key');
      }
    }
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      final path = f.path.replaceAll('\\', '/');
      if (!path.endsWith('.dart') || path.startsWith('lib/l10n/')) continue;
      for (final (i, line) in f.readAsLinesSync().indexed) {
        if (!line.trimLeft().startsWith('//') && RegExp('''['"][^'"]*(sẽ có ở (các )?bước sau)''').hasMatch(line)) bad.add('$path:${i + 1}');
      }
    }
    expect(bad, isEmpty);
  });

  testWidgets('menu Ghi chú › Thành viên mở màn thành viên', (tester) async {
    final handle = tester.ensureSemantics();
    await _open(tester, const NotesPage());
    await tester.tap(find.bySemanticsLabel(vi.notesMore));
    await _settle(tester);
    await tester.tap(find.text(vi.notesMenuMembers));
    await _settle(tester);
    expect(find.text('MÀN /settings/members'), findsOneWidget);
    handle.dispose();
    await _close(tester);
  });

  testWidgets('tìm trong Cài đặt: "Mở trợ giúp" và cài đặt không gian mở màn thật; không hai hàng cùng một màn', (tester) async {
    await _open(tester, const SettingsPage(), role: WorkspaceRole.admin);
    await tester.enterText(find.byType(TextField), 'qwxzqwxz');
    await _settle(tester);
    await tester.tap(find.text(vi.settingsOpenHelp));
    await _settle(tester);
    expect(find.text('MÀN /settings/help'), findsOneWidget);
    await _close(tester);
    await _open(tester, const SettingsPage(), role: WorkspaceRole.admin, overrides: [sessionProvider.overrideWith(_SignedIn.new)]);
    await tester.enterText(find.byType(TextField), 'quan tri khong gian');
    await _settle(tester);
    await tester.tap(find.text(vi.settingsItemTitle(settingsGroups.expand((g) => g.items).firstWhere((i) => i.id == 'ws-settings'))).last);
    await _settle(tester);
    expect(find.text('MÀN /settings/workspace'), findsOneWidget);
    await _close(tester);
  });

  test('mọi hàng cài đặt đều có màn đích, không hai hàng cùng một màn', () {
    final routes = [for (final g in settingsGroups) for (final i in g.items) i.route];
    expect(routes.where((r) => r.isEmpty), isEmpty);
    expect(routes.toSet().length, routes.length, reason: '$routes');
  });

  testWidgets('tạo ghi chú khi chỉ xem: "Chuyển không gian" mở bảng chuyển; không có nút chưa dùng được', (tester) async {
    await _open(tester, const NewNotePage(), role: WorkspaceRole.viewer);
    await tester.tap(find.text(vi.notesSwitchWorkspace));
    await _settle(tester);
    expect(find.byType(WorkspaceSwitcherBody), findsOneWidget);
    expect(find.byKey(const Key('switcher-create')), findsNothing);
    expect(find.byKey(const Key('switcher-invite')), findsNothing);
    await _close(tester);
  });

  testWidgets('bảng chia sẻ ghi chú: "Gửi" đưa liên kết ra bảng chia sẻ của máy; không có cổng thì ẩn', (tester) async {
    Widget opener() => Builder(builder: (context) => TextButton(onPressed: () => showShareNoteSheet(context, noteId: 'n1', title: 'Ghi chú'), child: const Text('mở')));
    final port = FakeSharePort();
    await _open(tester, opener(), overrides: [sharePortProvider.overrideWithValue(port)]);
    await tester.tap(find.text('mở'));
    await _settle(tester);
    await tester.tap(find.text(vi.shareSend));
    await _settle(tester);
    expect(port.sent, hasLength(1));
    expect(port.sent.single, contains('://'));
    await _close(tester);
    await _open(tester, opener(), overrides: [sharePortProvider.overrideWithValue(null)]);
    await tester.tap(find.text('mở'));
    await _settle(tester);
    expect(find.text(vi.shareCopy), findsOneWidget);
    expect(find.text(vi.shareSend), findsNothing);
    await _close(tester);
  });

  testWidgets('Ngôn ngữ không còn câu phạm vi đã cũ; Gói không còn hàng chưa có màn', (tester) async {
    await _open(tester, const LanguagePage());
    expect(find.textContaining('các bước sau'), findsNothing);
    await _close(tester);
    await _open(tester, const PlanCurrentPage());
    expect(find.byKey(const Key('plan-manage')), findsNothing);
    expect(find.byKey(const Key('plan-restore')), findsNothing);
    await _close(tester);
  });
}

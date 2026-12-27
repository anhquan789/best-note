import 'dart:async';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/role_sheet.dart';
import 'package:best_note/core/widgets/share_event_sheet.dart';
import 'package:best_note/core/widgets/share_note_sheet.dart';
import 'package:best_note/core/widgets/workspace_switcher_sheet.dart';
import 'package:best_note/data/fake/fake_share_repository.dart';
import 'package:best_note/data/models/member.dart';
import 'package:best_note/data/models/share_link.dart';
import 'package:best_note/data/providers/meeting_providers.dart';
import 'package:best_note/data/providers/share_providers.dart';
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/data/repositories/calendar_repository.dart';
import 'package:best_note/data/repositories/workspace_admin_repository.dart';
import 'package:best_note/features/calendar/meeting_marks_page.dart';
import 'package:best_note/l10n/admin_l10n.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

/// Q315: thông báo phát ra khi bảng kéo lên còn mở phải nằm TRÊN bảng (thấy được, bấm tới được, trình đọc đọc được), không nằm ở trang bị che.
final vi = lookupAppLocalizations(const Locale('vi'));

class _Editor extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.editor;
}

/// Tạo liên kết thành viên hỏng [failures] lần đầu.
class _FlakyShare extends FakeShareRepository {
  _FlakyShare(this.failures);
  int failures;

  @override
  Future<ShareLink> createMemberLink(String noteId) async {
    if (failures > 0) {
      failures--;
      throw StateError('mất mạng giữa chừng');
    }
    return super.createMemberLink(noteId);
  }
}

class _NoSwitch extends WorkspacesNotifier {
  @override
  Future<void> switchTo(String id) async => throw const WorkspaceAdminException(WorkspaceAdminError.needsNetwork);
}

/// Chuyển không gian chờ [gate] rồi mới xong ([fail]: hỏng).
class _SlowSwitch extends WorkspacesNotifier {
  _SlowSwitch(this.gate, {this.fail = true});
  final Future<void> gate;
  final bool fail;
  @override
  Future<void> switchTo(String id) async {
    await gate;
    if (fail) throw const WorkspaceAdminException(WorkspaceAdminError.needsNetwork);
  }
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}

Future<BuildContext> _pump(WidgetTester tester, {Widget? page, List<Override> overrides = const []}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  late BuildContext context;
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => Scaffold(body: Builder(builder: (c) {
      context = c;
      return page ?? const SizedBox.expand();
    }))),
    GoRoute(path: '/tren', builder: (_, _) => const Scaffold(body: Text('MÀN TRÊN'))),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    retry: (_, _) => null,
    overrides: [currentRoleProvider.overrideWith(_Editor.new), clockProvider.overrideWithValue(() => DateTime(2026, 10, 28, 9)), shareHostProvider.overrideWithValue('note.example.com'), ...overrides],
    child: MaterialApp.router(theme: buildTheme(Brightness.light), locale: const Locale('vi'), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, routerConfig: router),
  ));
  await _settle(tester);
  return context;
}

/// Câu [text] nhìn thấy được trên bảng và có trong cây ngữ nghĩa (không bị lớp chặn của bảng che).
Future<void> _expectSeen(WidgetTester tester, String text) async {
  final handle = tester.ensureSemantics();
  await _settle(tester);
  expect(find.text(text).hitTestable(), findsOneWidget, reason: '"$text" bị che');
  expect(find.semantics.byLabel(text), findsOne, reason: 'trình đọc không tới được "$text"');
  handle.dispose();
}

Future<void> _finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 30));
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('chia sẻ ghi chú: sao chép liên kết', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
    final c = await _pump(tester);
    showShareNoteSheet(c, noteId: 'n1', title: 'Biên bản').ignore();
    await _settle(tester);
    await tester.ensureVisible(find.text(vi.shareCopy));
    await tester.tap(find.text(vi.shareCopy));
    await _expectSeen(tester, vi.shareCopiedToast);
    await _finish(tester);
  });

  testWidgets('chia sẻ ghi chú: tạo liên kết hỏng thì báo trên bảng và có nút thử lại', (tester) async {
    final c = await _pump(tester, overrides: [shareRepositoryProvider.overrideWithValue(_FlakyShare(1))]);
    showShareNoteSheet(c, noteId: 'n1', title: 'Biên bản').ignore();
    await _settle(tester);
    expect(find.byKey(const Key('share-link-error')), findsOneWidget);
    await tester.ensureVisible(find.text(vi.shareRetry));
    await tester.tap(find.text(vi.shareRetry));
    await _settle(tester);
    expect(find.byKey(const Key('share-link-error')), findsNothing);
    expect(find.textContaining('note.example.com'), findsWidgets);
    await _finish(tester);
  });

  testWidgets('chia sẻ sự kiện: đã sao chép', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
    final c = await _pump(tester);
    showShareEventSheet(c, eventId: 'e1', eventTitle: 'Họp').ignore();
    await _settle(tester);
    await tester.tap(find.byKey(const Key('share-copy')));
    await _expectSeen(tester, vi.linkShareCopied);
    await _finish(tester);
  });

  testWidgets('đổi vai trò: vai bị khóa nói lý do', (tester) async {
    final c = await _pump(tester);
    const m = Member(id: 'u2', name: 'Linh', initial: 'L', colorIndex: 1, email: 'l@example.com', role: WorkspaceRole.editor);
    showRoleSheet(c, member: m, actor: WorkspaceRole.owner).ignore();
    await _settle(tester);
    await tester.tap(find.byKey(const Key('role-owner')));
    await _expectSeen(tester, vi.membersPageLockOwner);
    await _finish(tester);
  });

  testWidgets('chuyển không gian hỏng', (tester) async {
    final c = await _pump(tester, overrides: [workspacesProvider.overrideWith(_NoSwitch.new)]);
    showWorkspaceSwitcher(c).ignore();
    await _settle(tester);
    await tester.tap(find.text('Kuma 開発チーム'));
    await _expectSeen(tester, vi.wsAdminErrorText(WorkspaceAdminError.needsNetwork));
    await _finish(tester);
  });

  testWidgets('ghi nhanh cuộc họp lưu hỏng', (tester) async {
    await _pump(tester, page: const MeetingMarksPage(), overrides: [meetingQuickNoteProvider.overrideWithValue((entry, text) async => throw CalendarException('Không lưu được ghi chú. Kiểm tra mạng rồi thử lại.'))]);
    final quick = find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('mk-quick-'));
    await tester.scrollUntilVisible(quick.first, 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(quick.first);
    await _settle(tester);
    await tester.enterText(find.byKey(const Key('mk-quick-text')), 'ý chính');
    await tester.pump();
    await tester.tap(find.byKey(const Key('mk-quick-save')));
    await _expectSeen(tester, 'Không lưu được ghi chú. Kiểm tra mạng rồi thử lại.');
    await _finish(tester);
  });

  testWidgets('đóng bảng trong lúc đang lưu mà lưu hỏng: vẫn báo ở trang phía dưới', (tester) async {
    final gate = Completer<void>();
    await _pump(tester, page: const MeetingMarksPage(), overrides: [
      meetingQuickNoteProvider.overrideWithValue((entry, text) async {
        await gate.future;
        throw const CalendarException('Không lưu được ghi chú. Kiểm tra mạng rồi thử lại.');
      }),
    ]);
    final quick = find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('mk-quick-'));
    await tester.scrollUntilVisible(quick.first, 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(quick.first);
    await _settle(tester);
    await tester.enterText(find.byKey(const Key('mk-quick-text')), 'ý chính');
    await tester.pump();
    await tester.tap(find.byKey(const Key('mk-quick-save')));
    await tester.pump();
    await tester.tapAt(const Offset(200, 20)); // chạm lớp phủ để đóng bảng
    await _settle(tester);
    expect(find.byKey(const Key('mk-quick-text')), findsNothing);
    gate.complete();
    await _expectSeen(tester, 'Không lưu được ghi chú. Kiểm tra mạng rồi thử lại.');
    await _finish(tester);
  });

  testWidgets('đóng bảng chuyển không gian trước khi biết là hỏng: vẫn báo', (tester) async {
    final gate = Completer<void>();
    final c = await _pump(tester, overrides: [workspacesProvider.overrideWith(() => _SlowSwitch(gate.future))]);
    showWorkspaceSwitcher(c).ignore();
    await _settle(tester);
    await tester.tap(find.text('Kuma 開発チーム'));
    await tester.pump();
    await tester.tapAt(const Offset(200, 20));
    await _settle(tester);
    expect(find.text('Kuma 開発チーム'), findsNothing);
    gate.complete();
    await _expectSeen(tester, vi.wsAdminErrorText(WorkspaceAdminError.needsNetwork));
    await _finish(tester);
  });

  testWidgets('đóng bảng chuyển không gian trước khi chuyển xong: không đóng nhầm màn phía dưới', (tester) async {
    final gate = Completer<void>();
    final c = await _pump(tester, page: const Text('TRANG'), overrides: [workspacesProvider.overrideWith(() => _SlowSwitch(gate.future, fail: false))]);
    GoRouter.of(c).push('/tren').ignore();
    await _settle(tester);
    showWorkspaceSwitcher(tester.element(find.text('MÀN TRÊN'))).ignore();
    await _settle(tester);
    await tester.tap(find.text('Kuma 開発チーム'));
    await tester.pump();
    await tester.tapAt(const Offset(200, 20));
    await _settle(tester);
    gate.complete();
    await _settle(tester);
    expect(find.text('MÀN TRÊN'), findsOneWidget);
    await _finish(tester);
  });
}

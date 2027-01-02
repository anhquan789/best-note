import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/daily/daily_note.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/local/local_workspace_store.dart' show localWorkspaceId;
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/workspace_admin_providers.dart' show currentWorkspaceIdProvider;
import 'package:best_note/data/providers/workspace_guard_providers.dart' show lostWorkspaceIdsProvider;
import 'package:best_note/features/calendar/daily_note_page.dart';
import 'package:best_note/features/editor/meeting_mode_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

/// Q291: ghi chú ngày và chế độ họp khi ghi chú vào thùng rác (hoặc bị xóa hẳn) ở nơi khác.
class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

final l = lookupAppLocalizations(const Locale('vi'));
final _day = DateTime(2026, 12, 26);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadTestFonts);
  late AppDatabase db;
  late AppDatabase active; // khung nhìn của không gian đang mở
  late ProviderContainer c;

  NoteRecord rec(String id, String text, {int revision = 1, DateTime? deletedAt}) => NoteRecord(
        doc: NoteDocument(id: id, title: 'Ghi chú', revision: revision, blocks: [DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: text)]),
        updatedAt: DateTime.utc(2026, 12, 26),
        deletedAt: deletedAt,
      );

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(WidgetTester tester, Widget page, NoteRecord start, {String workspace = ''}) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    db = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_u1');
    addTearDown(db.close);
    active = workspace.isEmpty ? db : AppDatabase.view(db, workspace);
    c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      currentRoleProvider.overrideWith(_Owner.new),
      currentUserIdProvider.overrideWithValue('u1'),
      appDatabaseProvider.overrideWith((ref) => active),
      clockProvider.overrideWithValue(() => _day),
    ]);
    if (workspace.isNotEmpty) c.read(currentWorkspaceIdProvider.notifier).set(workspace);
    await tester.runAsync(() => active.notes.upsert(start));
    final router = GoRouter(routes: [GoRoute(path: '/', builder: (_, _) => Scaffold(body: page)), GoRoute(path: '/notes/edit/:id', builder: (_, s) => Text('SUA ${s.pathParameters['id']}'))]);
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: MaterialApp.router(theme: buildTheme(Brightness.light), routerConfig: router)));
    await settle(tester);
  }

  Future<void> tick(WidgetTester tester) async {
    c.read(localWriteTickProvider.notifier).bump();
    await settle(tester);
  }

  Future<void> trash(WidgetTester tester, String id) async {
    await tester.runAsync(() => db.notes.softDelete(id, at: _day, by: 'u2'));
    await tick(tester);
  }

  Future<void> purge(WidgetTester tester, String id) async {
    await tester.runAsync(() async {
      await active.notes.softDelete(id, at: _day, by: 'u2');
      await active.notes.purge(id);
    });
    await tick(tester);
  }

  Future<NoteRecord?> stored(WidgetTester tester, String id) => tester.runAsync<NoteRecord?>(() => db.notes.byId(id));
  String text(NoteRecord r) => r.doc.blocks.map((b) => b.text).join('\n');

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    c.dispose();
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(seconds: 5));
    }
  }

  final daily = dailyNoteId(_day);
  final field = find.byKey(const Key('daily-editor'));
  String typed(WidgetTester tester) => tester.widget<TextField>(field).controller!.text;

  testWidgets('ghi chú ngày: đang gõ mà vào thùng rác thì báo rõ, giữ chữ; Khôi phục xong lưu tiếp', (tester) async {
    await open(tester, DailyNotePage(day: _day), rec(daily, 'cũ'));
    await tester.enterText(field, 'chữ đang gõ');
    await trash(tester, daily);
    expect(find.text(l.edGoneTrashed), findsOneWidget);
    expect(typed(tester), 'chữ đang gõ');
    await tester.tap(find.byKey(const Key('gone-restore')));
    await settle(tester);
    final r = (await stored(tester, daily))!;
    expect((r.isTrashed, text(r)), (false, 'chữ đang gõ'));
    expect(find.text(l.edGoneTrashed), findsNothing);
    await close(tester);
  });

  testWidgets('ghi chú ngày: còn chữ chưa lưu thì đổi ngày phải hỏi lại', (tester) async {
    await open(tester, DailyNotePage(day: _day), rec(daily, 'cũ'));
    await tester.enterText(field, 'chữ đang gõ');
    await trash(tester, daily);
    await tester.tap(find.bySemanticsLabel(l.dayNextDay));
    await settle(tester);
    expect(find.text(l.calDiscardTitle), findsOneWidget);
    await tester.tap(find.text(l.calKeepEditing));
    await settle(tester);
    expect(typed(tester), 'chữ đang gõ');
    await tester.tap(find.bySemanticsLabel(l.dayNextDay));
    await settle(tester);
    await tester.tap(find.text(l.calDiscard));
    await settle(tester);
    expect(find.text(l.edGoneTrashed), findsNothing);
    await close(tester);
  });

  testWidgets('ghi chú ngày: app xuống nền thì ghi ngay chữ đang chờ, một lần; không có gì mới thì không ghi (Q293)', (tester) async {
    // Chỉ chờ DB thật, không trôi giờ giả: hẹn giờ 600 ms chưa được chạy.
    Future<void> send(AppLifecycleState s) async {
      tester.binding.handleAppLifecycleStateChanged(s);
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump();
      }
    }

    await open(tester, DailyNotePage(day: _day), rec(daily, 'cũ'));
    await send(AppLifecycleState.inactive);
    expect((await stored(tester, daily))!.doc.revision, 1);
    await send(AppLifecycleState.resumed);
    await tester.enterText(field, 'chữ đang gõ');
    await send(AppLifecycleState.inactive);
    final r = (await stored(tester, daily))!;
    expect(text(r), 'chữ đang gõ');
    await send(AppLifecycleState.hidden);
    await send(AppLifecycleState.paused);
    await settle(tester);
    expect((await stored(tester, daily))!.doc.revision, r.doc.revision, reason: 'không ghi lại');
    await send(AppLifecycleState.hidden);
    await send(AppLifecycleState.inactive);
    await send(AppLifecycleState.resumed);
    await close(tester);
  });

  testWidgets('ghi chú ngày bị xóa hẳn khi đang gõ: tạo lại được từ chữ đang có', (tester) async {
    await open(tester, DailyNotePage(day: _day), rec(daily, 'cũ'));
    await tester.enterText(field, 'chữ đang gõ');
    await purge(tester, daily);
    expect(find.text(l.edGonePurged), findsOneWidget);
    await tester.tap(find.byKey(const Key('gone-keep')));
    await settle(tester);
    final r = (await stored(tester, daily))!;
    expect((r.isTrashed, text(r)), (false, 'chữ đang gõ'));
    await close(tester);
  });

  Future<void> decide(WidgetTester tester, String value) async {
    await tester.tap(find.byKey(const Key('meeting-decision')));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('meeting-decision-field')), value);
    await tester.pump();
    await tester.tap(find.byKey(const Key('meeting-decision-done')));
    await settle(tester);
  }

  testWidgets('chế độ họp: quyết định ghi lúc ghi chú ở thùng rác được giữ; thoát thì hỏi; Khôi phục xong lưu tiếp', (tester) async {
    await open(tester, const MeetingModePage(noteId: 'm1'), rec('m1', 'họp'));
    await trash(tester, 'm1');
    await decide(tester, 'Chốt giá mới');
    expect(find.text(l.edGoneTrashed), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(l.edMeetBack));
    await settle(tester);
    expect(find.text(l.calDiscardTitle), findsOneWidget);
    await tester.tap(find.text(l.calKeepEditing));
    await settle(tester);
    await tester.tap(find.byKey(const Key('gone-restore')));
    await settle(tester);
    final r = (await stored(tester, 'm1'))!;
    expect(r.isTrashed, isFalse);
    expect(text(r), contains('Chốt giá mới'));
    expect(find.text(l.edGoneTrashed), findsNothing);
    await close(tester);
  });

  testWidgets('ghi chú ngày ở không gian chung, bị gỡ khi đang gõ: chữ thành ghi chú mới ở không gian cá nhân, không đụng ghi chú ngày sẵn có', (tester) async {
    await open(tester, DailyNotePage(day: _day), rec(daily, 'cũ'), workspace: 'w1');
    await tester.enterText(field, 'chữ đang gõ');
    c.read(lostWorkspaceIdsProvider.notifier).add('w1');
    await purge(tester, daily);
    c.read(currentWorkspaceIdProvider.notifier).set(localWorkspaceId);
    final mine = AppDatabase.view(db, 'p_u1');
    await tester.runAsync(() => mine.notes.upsert(rec(daily, 'của riêng tôi')));
    active = mine;
    c.invalidate(appDatabaseProvider);
    await settle(tester);
    await tester.tap(find.byKey(const Key('gone-keep')));
    await settle(tester);
    final all = (await tester.runAsync(mine.notes.listActive))!;
    expect({for (final n in all) if (n.id == daily) text(n)}, {'của riêng tôi'});
    expect([for (final n in all) if (n.id != daily) text(n)], ['chữ đang gõ']);
    expect(await tester.runAsync(AppDatabase.view(db, 'w1').notes.listActive), isEmpty);
    expect(find.textContaining('SUA '), findsOneWidget);
    await close(tester);
  });

  testWidgets('chế độ họp ở không gian chung, bị gỡ khi đang họp: "Giữ thành ghi chú mới" cứu quyết định sang không gian cá nhân', (tester) async {
    await open(tester, const MeetingModePage(noteId: 'm1'), rec('m1', 'họp'), workspace: 'w1');
    c.read(lostWorkspaceIdsProvider.notifier).add('w1');
    await purge(tester, 'm1');
    await decide(tester, 'Chốt giá mới');
    c.read(currentWorkspaceIdProvider.notifier).set(localWorkspaceId); // app đưa về không gian cá nhân
    final mine = AppDatabase.view(db, 'p_u1');
    active = mine;
    c.invalidate(appDatabaseProvider);
    await settle(tester);
    await tester.tap(find.byKey(const Key('gone-keep')));
    await settle(tester);
    final kept = (await tester.runAsync(mine.notes.listActive))!;
    expect(kept.map(text), [contains('Chốt giá mới')]);
    expect(await tester.runAsync(AppDatabase.view(db, 'w1').notes.listActive), isEmpty, reason: 'không tạo gì ở nơi đã mất quyền');
    expect(find.textContaining('SUA '), findsOneWidget, reason: 'mở ghi chú vừa cứu');
    await close(tester);
  });

  testWidgets('chế độ họp: ghi chú bị xóa hẳn thì giữ được nội dung thành ghi chú mới', (tester) async {
    await open(tester, const MeetingModePage(noteId: 'm1'), rec('m1', 'họp'));
    await purge(tester, 'm1');
    await decide(tester, 'Chốt giá mới');
    expect(find.text(l.edGonePurged), findsOneWidget);
    await tester.tap(find.byKey(const Key('gone-keep')));
    await settle(tester);
    final all = (await tester.runAsync(db.notes.listActive))!;
    expect(text(all.single), contains('Chốt giá mới'));
    await close(tester);
  });
}

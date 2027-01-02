import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/analytics/analytics_sink.dart';
import 'package:best_note/data/fake/fake_remote_gateway.dart';
import 'package:best_note/data/fake/fake_templates_repository.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/analytics_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/privacy_providers.dart';
import 'package:best_note/data/providers/templates_providers.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/sync/sync_coordinator.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:best_note/features/notes/new_note_page.dart';
import 'package:best_note/features/notes/quick_note_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/db/db_helper.dart';
import '../data/sync/sync_coordinator_test.dart' show FakeScheduler;
import '../support/test_fonts.dart';

/// Q95: các sự kiện đo lường được ghi ĐÚNG MỘT LẦN ở đúng thao tác, chỉ khi đã đồng ý; giá trị thuộc tính chỉ là hằng cố định.
class _Rec implements AnalyticsSink {
  final calls = <String>[];
  @override
  void log(String name, [Map<String, Object> props = const {}]) => calls.add(props.isEmpty ? name : '$name ${props.entries.map((e) => '${e.key}=${e.value}').join(',')}');
}

class _Sess extends SessionNotifier {
  @override
  SessionState build() => const SessionState(signedIn: true, consented: true, workspaceChosen: true);
}

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

class _Docs implements NoteDocumentsRepository {
  @override
  Future<NoteDocument> create(NoteDocument draft) async => draft.copyWith(id: 'q1', revision: 1);
  @override
  Future<void> discard(String id) async {}
  @override
  Future<NoteDocument> load(String id) => throw UnimplementedError();
  @override
  Future<NoteDocument> save(NoteDocument doc) => throw UnimplementedError();
}

/// Giá trị thuộc tính được phép: hằng cố định của app.
const _fixedValues = {'notes', 'calendar', 'settings', 'notifications', 'blank', 'checklist', 'template', 'quick', 'ok', 'error', 'search'};

Future<ProviderContainer> _app(WidgetTester tester, {AnalyticsSink? sink, bool consent = false}) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({'pref.language': 'vi'});
  final sp = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(sp),
      sessionProvider.overrideWith(_Sess.new),
      currentRoleProvider.overrideWith(_Owner.new),
      if (sink != null) analyticsSinkProvider.overrideWithValue(sink),
    ],
    child: const BestNoteApp(),
  ));
  final c = ProviderScope.containerOf(tester.element(find.byType(BestNoteApp)));
  if (consent) c.read(privacyProvider.notifier).choose(shareUsage: true, crashReports: false);
  c.read(routerProvider).go('/notes');
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
  return c;
}

Future<void> _tapTab(WidgetTester tester, String label) async {
  await tester.tap(find.text(label).last);
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('đổi tab chính: mỗi lần sang tab khác ghi screen_view đúng một lần; chạm lại tab đang mở thì không ghi', (tester) async {
    final rec = _Rec();
    await _app(tester, sink: rec);
    await _tapTab(tester, 'Lịch');
    await _tapTab(tester, 'Cài đặt');
    await _tapTab(tester, 'Cài đặt');
    await _tapTab(tester, 'Ghi chú');
    expect(rec.calls.where((c) => c.startsWith('screen_view')), ['screen_view screen=calendar', 'screen_view screen=settings', 'screen_view screen=notes']);
  });

  testWidgets('mở Tìm kiếm ghi feature_used search đúng một lần', (tester) async {
    final rec = _Rec();
    final c = await _app(tester, sink: rec);
    c.read(routerProvider).go('/notes/search');
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(rec.calls.where((c) => c.startsWith('feature_used')), ['feature_used feature=search']);
  });

  group('tạo ghi chú', () {
    Future<_Rec> newNote(WidgetTester tester) async {
      final rec = _Rec();
      await tester.binding.setSurfaceSize(const Size(402, 874));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final router = GoRouter(initialLocation: '/new', routes: [
        GoRoute(path: '/new', builder: (_, _) => const Scaffold(body: NewNotePage())),
        GoRoute(path: '/notes/editor', builder: (_, s) => Text('EDITOR ${s.uri.query}')),
      ]);
      addTearDown(router.dispose);
      await tester.pumpWidget(ProviderScope(
        overrides: [analyticsSinkProvider.overrideWithValue(rec), templatesRepositoryProvider.overrideWithValue(FakeTemplatesRepository()), currentRoleProvider.overrideWith(_Owner.new)],
        child: MaterialApp.router(routerConfig: router, theme: buildTheme(Brightness.light)),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      return rec;
    }

    testWidgets('Ghi chú trống, Checklist, mẫu: mỗi lựa chọn ghi note_created với nguồn tương ứng đúng một lần', (tester) async {
      var rec = await newNote(tester);
      await tester.tap(find.text('Ghi chú trống'));
      await tester.pumpAndSettle();
      expect(rec.calls, ['note_created source=blank']);
      rec = await newNote(tester);
      await tester.tap(find.text('Checklist'));
      await tester.pumpAndSettle();
      expect(rec.calls, ['note_created source=checklist']);
      rec = await newNote(tester);
      await tester.tap(find.text('Retro'));
      await tester.pumpAndSettle();
      expect(rec.calls, ['note_created source=template']);
    });

    testWidgets('chỉ mở màn Ghi chú mới, chưa chọn gì: không ghi', (tester) async {
      final rec = await newNote(tester);
      expect(rec.calls, isEmpty);
    });

    testWidgets('Ghi chú nhanh: lưu thành công ghi note_created quick đúng một lần; lưu trống không ghi', (tester) async {
      final rec = _Rec();
      SharedPreferences.setMockInitialValues({});
      final sp = await SharedPreferences.getInstance();
      await tester.binding.setSurfaceSize(const Size(402, 874));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(sp), analyticsSinkProvider.overrideWithValue(rec), noteDocumentsRepositoryProvider.overrideWithValue(_Docs()), currentRoleProvider.overrideWith(_Owner.new)],
        child: MaterialApp(theme: buildTheme(Brightness.light), home: const QuickNotePage()),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.byKey(const Key('quick-save')), warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 300));
      expect(rec.calls, isEmpty, reason: 'chưa có chữ thì không lưu');
      await tester.enterText(find.byKey(const Key('quick-text')), 'ý tưởng riêng tư không được lọt vào đo lường');
      await tester.pump();
      await tester.tap(find.byKey(const Key('quick-save')));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(seconds: 1));
      expect(rec.calls, ['note_created source=quick']);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 6));
    });
  });

  group('đồng bộ xong', () {
    Future<List<String>> run(Future<void> Function(FakeRemoteGateway g) arrange, {bool online = true}) async {
      final db = memoryDb();
      final gw = FakeRemoteGateway();
      final calls = <bool>[];
      final coord = SyncCoordinator(
        engine: SyncEngine(db: db, gateway: gw, now: () => DateTime.utc(2026, 12, 12), jitter: () => 1),
        db: db,
        now: () => DateTime.utc(2026, 12, 12),
        scheduler: FakeScheduler(),
        online: online,
        onFinished: calls.add,
      );
      await arrange(gw);
      await db.outbox.enqueue(OutboxOp(opId: 'o1', entity: 'note', entityId: 'n1', kind: OutboxKind.update, payload: '{}', baseRevision: 0, createdAt: t0));
      await coord.syncNow();
      coord.dispose();
      return [for (final ok in calls) ok ? 'ok' : 'error'];
    }

    test('đồng bộ thành công: onFinished(true) đúng một lần', () async {
      expect(await run((_) async {}), ['ok']);
    });

    test('đồng bộ lỗi (mất mạng giữa chừng): onFinished(false) đúng một lần', () async {
      expect(await run((g) async => g.failNext(1)), ['error']);
    });

    test('ngoại tuyến: không chạy nên không có sự kiện', () async {
      expect(await run((_) async {}, online: false), isEmpty);
    });
  });

  group('đồng ý và quét nội dung riêng tư', () {
    testWidgets('chưa đồng ý: đổi tab, tìm kiếm không ghi gì; đồng ý thì ghi; rút đồng ý thì dừng', (tester) async {
      final c = await _app(tester);
      final sink = c.read(analyticsSinkProvider) as LocalAnalyticsSink;
      await _tapTab(tester, 'Lịch');
      expect(sink.records, isEmpty);
      c.read(privacyProvider.notifier).choose(shareUsage: true, crashReports: false);
      await _tapTab(tester, 'Cài đặt');
      expect(sink.records.map((r) => r.name), ['screen_view']);
      c.read(privacyProvider.notifier).choose(shareUsage: false, crashReports: false);
      await _tapTab(tester, 'Ghi chú');
      expect(sink.records, hasLength(1));
    });

    testWidgets('quét mọi bản ghi sau một phiên dùng: tên trong danh sách cho phép, giá trị là hằng cố định, không có tiêu đề ghi chú, tên người, email', (tester) async {
      final c = await _app(tester, consent: true);
      final sink = c.read(analyticsSinkProvider) as LocalAnalyticsSink;
      await _tapTab(tester, 'Lịch');
      await _tapTab(tester, 'Cài đặt');
      await _tapTab(tester, 'Ghi chú');
      c.read(routerProvider).go('/notes/search');
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      expect(sink.records, isNotEmpty);
      const personal = ['Họp', 'Quân', 'Linh', '@', 'example', 'Studio', 'Retro', 'Khách'];
      for (final r in sink.records) {
        expect(analyticsAllowlist.containsKey(r.name), isTrue, reason: r.name);
        for (final e in r.props.entries) {
          expect(analyticsAllowlist[r.name]!.contains(e.key), isTrue, reason: '${r.name}.${e.key}');
          expect(_fixedValues.contains(e.value), isTrue, reason: '${r.name}.${e.key}=${e.value}');
        }
        final all = '${r.name} ${r.props}';
        for (final p in personal) {
          expect(all.contains(p), isFalse, reason: '$p trong $all');
        }
      }
    });
  });
}

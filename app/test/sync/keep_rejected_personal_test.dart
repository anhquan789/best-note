import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/models/note_attachment.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/payloads.dart';
import 'package:best_note/data/sync/rejected_resolver.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:best_note/features/sync/sync_rejected_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/golden_comparator.dart';
import '../support/test_fonts.dart';

final vi = lookupAppLocalizations(const Locale('vi'));
final t0 = DateTime.utc(2026, 5, 1);
const note = NoteDocument(id: 'n1', title: 'Kế hoạch quý', revision: 3, blocks: [DocBlock(id: 'b1', kind: DocBlockKind.paragraph, text: 'Chữ tôi đã gõ')]);

class _World {
  _World() {
    base = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_u1');
    addTearDown(base.close);
    shared = AppDatabase.view(base, 'w1');
  }
  late final AppDatabase base, shared;
  var ops = 0;

  OutboxRecorder recorder(AppDatabase db) => OutboxRecorder(db, now: () => t0, newOpId: () => 'op${++ops}');

  RejectedResolver resolver({OutboxRecorder? personalRecorder}) =>
      RejectedResolver(shared, recorder: recorder(shared), now: () => t0, newId: () => 'moi', personal: base, personalRecorder: personalRecorder ?? recorder(base));

  /// Ghi chú ở không gian chung có một thay đổi bị từ chối, kèm một tệp đính kèm.
  Future<String> rejected({OutboxKind kind = OutboxKind.update}) async {
    await shared.notes.insert(NoteRecord(doc: note, updatedAt: t0, authorId: 'u2', colorIndex: 2));
    await shared.attachments.insert(NoteAttachment(id: 'a1', noteId: 'n1', name: 'bao-gia.pdf', sizeBytes: 9, addedBy: 'u1', addedAt: t0, status: AttachmentStatus.values.first, localPath: '/tmp/bao-gia.pdf'));
    await recorder(shared).record(entity: 'note', entityId: 'n1', kind: kind, payload: documentPayload(note), baseRevision: 2);
    final op = (await shared.outbox.byStatus(OutboxStatus.pending)).single;
    await shared.outbox.markRejected(op.opId, reason: 'permission_denied');
    return op.opId;
  }
}

class _ThrowingRecorder extends OutboxRecorder {
  _ThrowingRecorder(super.db) : super(now: () => t0, newOpId: () => 'x');
  @override
  Future<void> record({required String entity, required String entityId, required OutboxKind kind, required Map<String, Object?> payload, required int baseRevision, Map<String, Object?>? baseDoc}) async => throw StateError('đầy đĩa');
}

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

class _Ws extends CurrentWorkspaceIdNotifier {
  @override
  String build() => 'w1';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(() async {
    useTolerantGoldenComparator();
    await loadTestFonts();
  });

  test('lưu vào cá nhân: ghi chú và tệp sang cá nhân, chỉ đồng bộ lên không gian cá nhân; bản chung được kéo lại', () async {
    final w = _World();
    final op = await w.rejected();
    expect(await w.resolver().keepAsPersonalNote(op), 'moi');

    final mine = (await w.base.notes.byId('moi'))!;
    expect((mine.doc.title, mine.doc.blocks.single.text), ('Kế hoạch quý', 'Chữ tôi đã gõ'));
    expect((await w.base.attachments.forNote('moi')).single.localPath, '/tmp/bao-gia.pdf');
    expect(await w.shared.notes.byId('n1'), isNotNull, reason: 'ghi chú của nhóm ở lại máy, lượt kéo sau đưa bản máy chủ về (Q400)');
    expect(await w.shared.outbox.byStatus(OutboxStatus.rejected), isEmpty);
    expect(await w.shared.outbox.byStatus(OutboxStatus.pending), isEmpty);
    expect(await w.shared.syncDeferred.all('notes'), ['n1'], reason: 'người xem vẫn phải thấy ghi chú của nhóm');

    final store = InMemoryDocStore();
    await SyncEngine(db: w.base, gateway: FirestoreRemoteGateway(store: store, uid: 'u1'), now: () => t0, jitter: () => 0.5).syncOnce();
    expect(await store.get('workspaces/p_u1/notes/moi'), isNotNull);
    expect(await store.get('workspaces/w1/notes/moi'), isNull);
  });

  test('thay đổi bị từ chối là TẠO mới (máy chủ chưa có) thì không xếp kéo lại', () async {
    final w = _World();
    final op = await w.rejected(kind: OutboxKind.create);
    await w.resolver().keepAsPersonalNote(op);
    expect(await w.shared.syncDeferred.all('notes'), isEmpty);
  });

  test('lỗi giữa chừng: không mất gì ở cả hai nơi', () async {
    final w = _World();
    final op = await w.rejected();
    await expectLater(w.resolver(personalRecorder: _ThrowingRecorder(w.base)).keepAsPersonalNote(op), throwsStateError);
    expect(await w.base.notes.byId('moi'), isNull);
    expect((await w.shared.notes.byId('n1'))!.doc.blocks.single.text, 'Chữ tôi đã gõ');
    expect((await w.shared.attachments.forNote('n1')), hasLength(1));
    expect(await w.shared.outbox.byStatus(OutboxStatus.rejected), hasLength(1));
  });

  test('qua provider thật: hành động lưu vào cá nhân ghi đúng DB gốc và hàng đợi cá nhân', () async {
    final w = _World();
    final op = await w.rejected();
    final c = ProviderContainer(overrides: [
      baseDatabaseProvider.overrideWithValue(w.base),
      appDatabaseProvider.overrideWithValue(w.shared),
      docStoreProvider.overrideWithValue(null),
    ]);
    addTearDown(c.dispose);
    final id = await c.read(rejectedActionsProvider).keepAsPersonalNote(op);
    expect((await w.base.notes.byId(id!))!.doc.blocks.single.text, 'Chữ tôi đã gõ');
    expect((await w.base.outbox.byStatus(OutboxStatus.pending)).single.entityId, id);
    expect(await w.shared.notes.byId('n1'), isNotNull);
  });

  Future<(ProviderContainer, List<String>)> page(WidgetTester tester, WorkspaceRole role, {bool dark = false}) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final calls = <String>[];
    const change = RejectedChange(opId: 'op1', title: 'Kế hoạch quý', reason: 'permission_denied', lines: ['Chữ tôi đã gõ'], canKeepAsNote: true);
    final c = ProviderContainer(overrides: [
      currentRoleProvider.overrideWith(() => _Role(role)),
      currentWorkspaceIdProvider.overrideWith(_Ws.new),
      rejectedChangeProvider('op1').overrideWith((ref) async => change),
      rejectedActionsProvider.overrideWithValue(RejectedActions(
        keepAsNewNote: (id) async {
          calls.add('chung');
          return 'x';
        },
        keepAsPersonalNote: (id) async {
          calls.add('ca-nhan');
          return 'moi';
        },
        discard: (_) async {},
        copy: (_) async {},
      )),
    ]);
    addTearDown(c.dispose);
    final router = GoRouter(routes: [
      GoRoute(path: '/', builder: (_, _) => const Scaffold(body: SyncRejectedPage(opId: 'op1'))),
      GoRoute(path: '/notes/edit/:id', builder: (_, s) => Scaffold(body: Text('SOAN ${s.pathParameters['id']}'))),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp.router(debugShowCheckedModeBanner: false, routerConfig: router, theme: buildTheme(dark ? Brightness.dark : Brightness.light), locale: const Locale('vi'), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales),
    ));
    await tester.pumpAndSettle();
    return (c, calls);
  }

  testWidgets('người xem: nút nói rõ nơi lưu, lưu vào cá nhân, mở ghi chú thì chuyển sang không gian cá nhân', (tester) async {
    final (c, calls) = await page(tester, WorkspaceRole.viewer);
    expect(find.text(vi.syncKeepMine), findsNothing);
    await tester.tap(find.text(vi.syncKeepPersonal));
    await tester.pumpAndSettle();
    expect(calls, ['ca-nhan']);
    expect(find.text(vi.syncRejKeptPersonalTitle), findsOneWidget);
    await tester.tap(find.text(vi.syncOpenNewNote));
    await tester.pumpAndSettle();
    expect(find.text('SOAN moi'), findsOneWidget);
    expect((c.read(currentWorkspaceIdProvider), c.read(currentRoleProvider)), ('local-ws', WorkspaceRole.owner));
  });

  testWidgets('người sửa: giữ luồng cũ, lưu ngay trong không gian chung', (tester) async {
    final (_, calls) = await page(tester, WorkspaceRole.editor);
    expect(find.text(vi.syncKeepPersonal), findsNothing);
    await tester.tap(find.text(vi.syncKeepMine));
    await tester.pumpAndSettle();
    expect(calls, ['chung']);
  });

  for (final dark in [false, true]) {
    testWidgets('ảnh: người xem ${dark ? 'tối' : 'sáng'}', (tester) async {
      await page(tester, WorkspaceRole.viewer, dark: dark);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/sync_rejected_viewer_${dark ? 'dark' : 'light'}.png'));
    });
  }
}

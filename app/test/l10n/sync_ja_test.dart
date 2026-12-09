import 'dart:async';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/sync/conflict_resolver.dart';
import 'package:best_note/data/sync/note_merge.dart';
import 'package:best_note/data/sync/rejected_resolver.dart';
import 'package:best_note/data/sync/sync_coordinator.dart';
import 'package:best_note/features/sync/sync_conflict_page.dart';
import 'package:best_note/features/sync/sync_pending_page.dart';
import 'package:best_note/features/sync/sync_rejected_page.dart';
import 'package:best_note/features/sync/sync_status_page.dart';
import 'package:best_note/features/sync/sync_text.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.editor;
}

OutboxOp op(String id, String entity, OutboxKind kind, String payload) =>
    OutboxOp(
      opId: id,
      entity: entity,
      entityId: id,
      kind: kind,
      payload: payload,
      baseRevision: 1,
      createdAt: DateTime.utc(2026, 11, 20),
    );

DocBlock b(String id, String text) =>
    DocBlock(id: id, kind: DocBlockKind.paragraph, text: text);

NoteConflict conflict() {
  final mine = NoteDocument(
    id: 'n1',
    title: '会議メモ',
    revision: 3,
    blocks: [b('a', '目標：12/10までにベータ版'), b('c', '範囲を確定（私）')],
  );
  final theirs = NoteDocument(
    id: 'n1',
    title: '会議メモ',
    revision: 2,
    blocks: [b('a', '目標：5社にベータ版を提供'), b('c', '範囲を確定（相手）')],
  );
  final o = OutboxOp(
    opId: 'op1',
    entity: 'note',
    entityId: 'n1',
    kind: OutboxKind.update,
    payload: '{}',
    baseRevision: 1,
    createdAt: DateTime.utc(2026, 11, 20),
    status: OutboxStatus.conflict,
    remote: '{}',
  );
  return NoteConflict(o, mergeDocuments(mine, theirs));
}

const rejected = RejectedChange(
  opId: 'op1',
  title: '忘年会メニュー',
  reason: '',
  lines: ['約24人。アレルギー確認。'],
  canKeepAsNote: true,
);

final queue = [
  op('1', 'note', OutboxKind.update, '{"title":"会議メモ"}'),
  op('2', 'member', OutboxKind.update, '{"role":"admin"}'),
  op('3', 'tag', OutboxKind.delete, '{"mergeInto":"t"}'),
  op('4', 'note', OutboxKind.delete, '{}'),
];

Future<void> show(
  WidgetTester tester,
  Widget page,
  String lang, {
  double scale = 1,
  bool dark = false,
  SyncStatus status = const SyncStatus(
    mode: SyncMode.pending,
    pending: 4,
    conflicts: 1,
    rejected: 1,
  ),
}) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final c = ProviderContainer(
    overrides: [
      syncStatusProvider.overrideWith((ref) => Stream.value(status)),
      syncQueueProvider.overrideWith((ref) async => queue),
      syncNowActionProvider.overrideWithValue(() async {}),
      noteConflictProvider('op1')
          .overrideWith((ref) => Future.value(conflict())),
      resolveConflictProvider.overrideWithValue((id, ch, t) async {}),
      rejectedChangeProvider('op1')
          .overrideWith((ref) => Future.value(rejected)),
      rejectedActionsProvider.overrideWithValue(
        RejectedActions(
          keepAsNewNote: (id) async => 'n',
          discard: (id) async {},
          copy: (id) async {},
        ),
      ),
      currentRoleProvider.overrideWith(_Role.new),
    ],
  );
  addTearDown(c.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      key: UniqueKey(),
      container: c,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: Locale(lang),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: buildTheme(dark ? Brightness.dark : Brightness.light),
        builder: (context, w) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: w!,
        ),
        home: Scaffold(body: page),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
}

/// Q56 đợt 7 (Đồng bộ: trung tâm, hàng đợi, xung đột, thay đổi bị từ chối).
void main() {
  setUpAll(loadTestFonts);

  test(
    'ba ngôn ngữ: mô tả thao tác, số nhiều và "lần cuối" đổi theo ngôn ngữ',
    () {
      final vi = lookupAppLocalizations(const Locale('vi')),
          en = lookupAppLocalizations(const Locale('en')),
          ja = lookupAppLocalizations(const Locale('ja'));
      expect(
        describeOp(
          vi,
          op('1', 'member', OutboxKind.update, '{"role":"admin"}'),
        ).subtitle,
        'Đổi vai trò thành Quản trị viên',
      );
      expect(
        describeOp(
          en,
          op('1', 'member', OutboxKind.update, '{"role":"admin"}'),
        ).subtitle,
        'Change role to Admin',
      );
      expect(
        describeOp(en, op('1', 'tag', OutboxKind.create, '{}')).subtitle,
        'Create tag',
      );
      expect(
        describeOp(ja, op('1', 'tag', OutboxKind.create, '{}')).subtitle,
        'タグを作成',
      );
      expect(
        (en.syncHeadPending(1), en.syncHeadPending(3), ja.syncHeadPending(3)),
        ('1 change waiting to send', '3 changes waiting to send', '送信待ちの変更3件'),
      );
      final at = DateTime.utc(2026, 11, 20, 3),
          now = DateTime.utc(2026, 11, 20, 5);
      expect(
        (
          formatLastSynced(en, null, now, 'UTC'),
          formatLastSynced(en, at, now, 'UTC'),
          formatLastSynced(ja, at, now, 'UTC'),
        ),
        ('Never synced', 'Last synced: 03:00 today', '最終同期：今日 03:00'),
      );
      expect(
        syncHeadline(
          ja,
          const SyncStatus(
            mode: SyncMode.pending,
            pending: 0,
            conflicts: 1,
            rejected: 2,
          ),
        ).text,
        '競合1件と拒否された変更2件の対応をお待ちしています。',
      );
    },
  );

  final pages = <String, Widget>{
    'trung tâm': const SyncStatusPage(),
    'hàng đợi': const SyncPendingPage(),
    'xung đột': const SyncConflictPage(opId: 'op1'),
    'bị từ chối': const SyncRejectedPage(opId: 'op1'),
  };
  for (final lang in ['ja', 'en']) {
    for (final dark in [false, true]) {
      for (final e in pages.entries) {
        testWidgets(
          '${e.key} ($lang, 200%, ${dark ? 'tối' : 'sáng'}): không tràn, không còn chữ Việt',
          (tester) async {
            await show(tester, e.value, lang, scale: 2, dark: dark);
            expect(tester.takeException(), isNull);
            final texts = tester
                .widgetList<Text>(find.byType(Text))
                .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '')
                .join('\n');
            expect(
              RegExp(r'Gộp|Hàng đợi|Đồng bộ|Thử lại|Quay lại|Xung đột|từ chối')
                  .hasMatch(texts),
              isFalse,
              reason: texts,
            );
          },
        );
      }
    }
  }
}

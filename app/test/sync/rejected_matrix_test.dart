import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_calendar_repository.dart';
import 'package:best_note/data/drift/drift_event_notes_repository.dart';
import 'package:best_note/data/drift/drift_folders_repository.dart';
import 'package:best_note/data/drift/drift_note_documents_repository.dart';
import 'package:best_note/data/drift/drift_tags_repository.dart';
import 'package:best_note/data/drift/drift_tasks_repository.dart';
import 'package:best_note/data/drift/drift_templates_repository.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/models/note_template.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/features/sync/sync_rejected_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../data/db/db_helper.dart';

/// Q396: mỗi loại × mỗi lý do cổng đẩy trả về, mở mục bị từ chối trên màn THẬT (kho, bộ xử lý và nút thật): nút nào hiện ra phải làm đúng lời
/// ghi trên nút. Bảng ở `docs/qa/REJECTED-ITEMS.md`.
const _entities = ['note', 'event', 'task', 'tag', 'folder', 'template', 'event_note', 'comment'];
const _reasons = ['_purged', '_not_found', '_too_large', 'permission_denied', 'bad_payload:x'];

const _title = 'Tên của tôi';

class _Editor extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.editor;
}

/// Xếp thao tác thật của loại [entity] vào hàng đợi rồi để máy chủ từ chối với [reason]. Trả mã thao tác đầu và chữ "Sao chép" phải lấy được.
Future<({String opId, String text})> _rejected(AppDatabase db, String entity, String reason) async {
  var seq = 0;
  final rec = OutboxRecorder(db, now: () => t0, newOpId: () => 'op${seq++}');
  var text = _title;
  switch (entity) {
    case 'note':
      await DriftNoteDocumentsRepository(db, now: () => t0, actorId: () => 'u1', newId: () => 'n', outbox: rec)
          .create(const NoteDocument(id: '', title: _title, blocks: [DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: 'Chữ trong ghi chú')]));
      text = '$_title\nChữ trong ghi chú';
    case 'event':
      await DriftCalendarRepository(db, outbox: rec, timeZone: () => 'UTC').createEvent(CalendarEvent.allDay(id: 'e', title: _title, startDate: DateTime.utc(2026, 3, 1)));
    case 'task':
      await DriftTasksRepository(db, outbox: rec, timeZone: () => 'UTC').create(DayTask.dated(id: 'k', title: _title, dueDate: DateTime.utc(2026, 3, 1)));
    case 'tag':
      await DriftTagsRepository(db, newId: () => 'g', outbox: rec).create(_title, 1);
    case 'folder':
      await DriftFoldersRepository(db, now: () => t0, actorId: () => 'u1', newId: () => 'f', outbox: rec).create(_title, 1);
    case 'template':
      await DriftTemplatesRepository(db, newId: () => 'm', outbox: rec).create(_title, const [TemplateBlock(TemplateBlockKind.paragraph, 'x')]);
    case 'event_note':
      await DriftCalendarRepository(db, timeZone: () => 'UTC').createEvent(CalendarEvent.allDay(id: 'e', title: 'Họp', startDate: DateTime.utc(2026, 3, 1)));
      await DriftNoteDocumentsRepository(db, now: () => t0, actorId: () => 'u1', newId: () => 'n').create(const NoteDocument(id: '', title: 'G', blocks: []));
      await DriftEventNotesRepository(db, outbox: rec).link(const EventNoteLink(eventId: 'e', occurrenceStartUtc: null, noteId: 'n'));
      text = '';
    case 'comment':
      await rec.record(entity: 'comment', entityId: 'c', kind: OutboxKind.create, payload: {'noteId': 'n', 'set': {'threadId': 'c', 'body': 'Lời của tôi'}}, baseRevision: -1);
      text = 'Lời của tôi';
  }
  final ops = await db.outbox.byStatus(OutboxStatus.pending);
  final op = ops.firstWhere((o) => o.entity == entity);
  await db.outbox.markRejected(op.opId, reason: reason.startsWith('_') ? '$entity$reason' : reason);
  return (opId: op.opId, text: text);
}

void main() {
  for (final entity in _entities) {
    for (final reason in _reasons) {
      final retryable = !reason.startsWith('_');
      for (final action in ['Sao chép', 'Bỏ', if (entity == 'note') 'Giữ bản của tôi', if (retryable) 'Thử lại']) {
        testWidgets('$entity × $reason × $action', (tester) async {
          await tester.binding.setSurfaceSize(const Size(402, 874));
          addTearDown(() => tester.binding.setSurfaceSize(null));
          String? clipboard;
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (c) async {
            if (c.method == 'Clipboard.setData') clipboard = (c.arguments as Map)['text'] as String;
            return null;
          });
          addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
          final db = memoryDb();
          final item = (await tester.runAsync(() => _rejected(db, entity, reason)))!;
          final container = ProviderContainer(overrides: [
            baseDatabaseProvider.overrideWithValue(db),
            appDatabaseProvider.overrideWithValue(db),
            currentRoleProvider.overrideWith(_Editor.new),
            // Như `rejectedActionsProvider` thật, bỏ bước làm mới bộ điều phối đồng bộ (cần cả bộ máy đồng bộ).
            rejectedActionsProvider.overrideWith((ref) {
              final resolver = ref.watch(rejectedResolverProvider);
              return RejectedActions(
                keepAsNewNote: resolver.keepAsNewNote,
                retry: resolver.retry,
                keepAsPersonalNote: resolver.keepAsPersonalNote,
                discard: resolver.discard,
                copy: (id) async {
                  final text = await resolver.copyText(id);
                  if (text != null) await Clipboard.setData(ClipboardData(text: text));
                },
              );
            }),
          ]);
          addTearDown(container.dispose);
          await tester.pumpWidget(UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: buildTheme(Brightness.light),
              home: Builder(builder: (ctx) => Scaffold(body: TextButton(onPressed: () => Navigator.of(ctx).push(MaterialPageRoute<void>(builder: (_) => Scaffold(body: SyncRejectedPage(opId: item.opId)))), child: const Text('mở')))),
            ),
          ));
          await tester.tap(find.text('mở'));
          await tester.pumpAndSettle();
          expect(find.text('Thử lại'), retryable ? findsOneWidget : findsNothing);

          // Liên kết không có chữ nào để chép nên không có nút (không đè bảng tạm bằng chuỗi rỗng).
          expect(find.text('Sao chép'), item.text.isEmpty ? findsNothing : findsOneWidget);
          expect(find.text('Bỏ'), findsOneWidget);
          expect(find.text('Giữ bản của tôi'), entity == 'note' ? findsOneWidget : findsNothing);

          if (action == 'Sao chép' && item.text.isEmpty) return;
          await tester.tap(find.text(action));
          await tester.pumpAndSettle();
          if (action == 'Bỏ') {
            await tester.tap(find.text('Bỏ').last); // xác nhận
            await tester.pumpAndSettle();
          }

          final left = (await tester.runAsync(() => db.outbox.byStatus(OutboxStatus.rejected)))!;
          switch (action) {
            case 'Thử lại':
              expect(left, isEmpty);
              expect((await tester.runAsync(() => db.outbox.byStatus(OutboxStatus.pending)))!.any((o) => o.opId == item.opId), isTrue);
              expect(find.text('mở'), findsOneWidget, reason: 'quay về màn trước');
            case 'Sao chép':
              expect(clipboard, startsWith(item.text));
              expect(left, hasLength(1), reason: 'sao chép không đổi hàng đợi');
            case 'Bỏ':
              expect(left, isEmpty);
              expect(find.text('Đã bỏ thay đổi'), findsOneWidget);
            case 'Giữ bản của tôi':
              expect(left, isEmpty);
              final kept = (await tester.runAsync(() => db.notes.listActive()))!.single.doc;
              expect((kept.title, kept.blocks.single.text), (_title, 'Chữ trong ghi chú'));
          }
        });
      }
    }
  }
}

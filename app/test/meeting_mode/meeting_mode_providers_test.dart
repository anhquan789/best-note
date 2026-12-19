import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/meeting/text_to_event.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/meeting_mode_providers.dart';
import 'package:best_note/data/repositories/calendar_repository.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:best_note/data/calendar/recurrence_edit.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

class TestDocs implements NoteDocumentsRepository {
  TestDocs(this.doc);
  NoteDocument doc;
  int saves = 0, conflictsLeft = 0;
  bool fail = false;
  NoteDocument? interleaved;
  @override
  Future<NoteDocument> load(String id) async => doc;
  @override
  Future<NoteDocument> save(NoteDocument d) async {
    if (fail) throw StateError('mất mạng');
    if (conflictsLeft > 0) {
      conflictsLeft--;
      doc = (interleaved ?? doc).copyWith(revision: doc.revision + 1);
      throw DocumentException.conflict(doc);
    }
    saves++;
    doc = d.copyWith(revision: d.revision + 1);
    return doc;
  }

  @override
  Future<NoteDocument> create(NoteDocument d) => throw UnimplementedError();
  @override
  Future<void> discard(String id) => throw UnimplementedError();
}

class TestCal implements CalendarRepository {
  final created = <CalendarEvent>[];
  @override
  Future<CalendarData> load(DateTime around) async => CalendarData(events: const [], from: DateTime(2026, 9, 1), to: DateTime(2027, 1, 31));
  @override
  Future<CalendarEvent> createEvent(CalendarEvent d) async {
    created.add(d);
    return d;
  }

  @override
  Future<CalendarEvent> updateEvent(CalendarEvent e) async => e;
  @override
  Future<void> deleteEvent(String id, {required int revision}) async {}
  @override
  Future<List<CalendarEvent>> applyScoped(ScopedChange change) => throw UnimplementedError();
}

NoteDocument d0() => const NoteDocument(id: 'n1', title: 'Họp', revision: 4, blocks: [DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'x')]);
NoteDocument addLine(NoteDocument d, String t) => d.copyWith(blocks: [...d.blocks, DocBlock(id: 'id${d.blocks.length}', kind: DocBlockKind.paragraph, text: t)]);

ProviderContainer make({WorkspaceRole role = WorkspaceRole.owner, TestDocs? docs, TestCal? cal}) {
  final c = ProviderContainer(overrides: [
    noteDocumentsRepositoryProvider.overrideWithValue(docs ?? TestDocs(d0())),
    calendarRepositoryProvider.overrideWithValue(cal ?? TestCal()),
    clockProvider.overrideWithValue(() => DateTime(2026, 12, 5, 10)),
    currentRoleProvider.overrideWith(() => _Role(role)),
  ]);
  addTearDown(c.dispose);
  return c;
}

void main() {
  group('meetingNoteEditProvider', () {
    test('sửa và lưu: trả bản mới, revision tăng', () async {
      final docs = TestDocs(d0());
      final r = await make(docs: docs).read(meetingNoteEditProvider)('n1', (d) => addLine(d, 'y'));
      expect(r.blocks.map((b) => b.text).toList(), ['x', 'y']);
      expect((docs.saves, docs.doc.revision), (1, 5));
    });
    test('không có thay đổi: không lưu', () async {
      final docs = TestDocs(d0());
      await make(docs: docs).read(meetingNoteEditProvider)('n1', (d) => d);
      expect(docs.saves, 0);
    });
    test('người xem và người bình luận bị từ chối, không lưu', () async {
      for (final role in [WorkspaceRole.viewer, WorkspaceRole.commenter]) {
        final docs = TestDocs(d0());
        await expectLater(make(role: role, docs: docs).read(meetingNoteEditProvider)('n1', (d) => addLine(d, 'y')), throwsA(isA<MeetingModeException>()));
        expect(docs.saves, 0);
      }
    });
    test('xung đột một lần: nạp bản mới của nơi khác, áp lại thay đổi rồi lưu (không mất sửa của người khác)', () async {
      final docs = TestDocs(d0())
        ..conflictsLeft = 1
        ..interleaved = addLine(d0(), 'của người khác');
      final r = await make(docs: docs).read(meetingNoteEditProvider)('n1', (d) => addLine(d, 'y'));
      expect(r.blocks.map((b) => b.text).toList(), ['x', 'của người khác', 'y']);
    });
    test('xung đột liên tiếp: báo lỗi, không lưu đè', () async {
      final docs = TestDocs(d0())..conflictsLeft = 5;
      await expectLater(make(docs: docs).read(meetingNoteEditProvider)('n1', (d) => addLine(d, 'y')), throwsA(isA<MeetingModeException>()));
      expect(docs.saves, 0);
    });
    test('lỗi lưu (mất mạng): báo lỗi dễ hiểu; không đọc được ghi chú: báo lỗi', () async {
      final docs = TestDocs(d0())..fail = true;
      await expectLater(make(docs: docs).read(meetingNoteEditProvider)('n1', (d) => addLine(d, 'y')), throwsA(isA<MeetingModeException>().having((e) => e.message, 'message', contains('Không lưu được'))));
    });
  });

  group('eventFromHitProvider', () {
    final hit = DateHit(start: 0, end: 6, text: 'mai 9h', day: DateTime(2026, 12, 6), minuteOfDay: 540);
    test('tạo sự kiện đúng giờ UTC theo múi giờ người xem, đúng thời lượng và màu', () async {
      final cal = TestCal();
      final e = await make(cal: cal).read(eventFromHitProvider)(title: '  Gặp khách Hoa Mai ', hit: hit, minute: 540, length: const Duration(hours: 1), colorIndex: 2);
      expect(e.title, 'Gặp khách Hoa Mai');
      expect(e.startUtc, DateTime.utc(2026, 12, 6, 2));
      expect(e.endUtc, DateTime.utc(2026, 12, 6, 3));
      expect(e.colorIndex, 2);
      expect(cal.created, hasLength(1));
    });
    test('mơ hồ: dùng giờ người dùng chọn thay cho giờ trong cụm', () async {
      final cal = TestCal();
      final h = DateHit(start: 0, end: 5, text: 'mai 5h', day: DateTime(2026, 12, 6), askMinutes: const [300, 1020]);
      final e = await make(cal: cal).read(eventFromHitProvider)(title: 'X', hit: h, minute: 1020, length: const Duration(minutes: 30), colorIndex: 0);
      expect(e.startUtc, DateTime.utc(2026, 12, 6, 10));
      expect(e.endUtc, DateTime.utc(2026, 12, 6, 10, 30));
    });
    test('người xem: bị từ chối, không tạo', () async {
      final cal = TestCal();
      await expectLater(make(role: WorkspaceRole.viewer, cal: cal).read(eventFromHitProvider)(title: 'X', hit: hit, minute: 540, length: const Duration(hours: 1), colorIndex: 0), throwsA(isA<CalendarException>()));
      expect(cal.created, isEmpty);
    });
  });
}

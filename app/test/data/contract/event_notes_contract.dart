import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/repositories/event_notes_repository.dart';
import 'package:flutter_test/flutter_test.dart';

final _o1 = DateTime.utc(2026, 11, 2, 2);
final _o2 = DateTime.utc(2026, 11, 9, 2);

EventNoteLink link(String event, String note, [DateTime? occurrence]) => EventNoteLink(eventId: event, occurrenceStartUtc: occurrence, noteId: note);

String show(List<EventNoteLink> l) => [for (final x in l) '${x.eventId}|${x.occurrenceStartUtc?.toUtc().toIso8601String() ?? 'series'}|${x.noteId}'].join(' ; ');

/// Hợp đồng chung của EventNotesRepository. [factory] trả về repository RỖNG, mới tinh cho mỗi test.
void eventNotesContract(String label, EventNotesRepository Function() factory) {
  group('EventNotesRepository hợp đồng ($label)', () {
    late EventNotesRepository repo;
    setUp(() => repo = factory());

    test('ban đầu rỗng', () async => expect(await repo.load(), isEmpty));

    test('gắn rồi tải: giữ nguyên sự kiện, ghi chú, thời điểm (UTC) của lần xảy ra, và null cho tờ cả chuỗi', () async {
      await repo.link(link('e1', 'n1', _o1));
      await repo.link(link('e1', 'n0'));
      final l = await repo.load();
      expect(show(l), 'e1|series|n0 ; e1|2026-11-02T02:00:00.000Z|n1');
      expect(l.last.occurrenceStartUtc!.isUtc, isTrue);
    });

    test('gắn lại cùng (sự kiện, lần xảy ra) thay liên kết cũ, không nhân đôi', () async {
      await repo.link(link('e1', 'n1', _o1));
      await repo.link(link('e1', 'n2', _o1));
      expect(show(await repo.load()), 'e1|2026-11-02T02:00:00.000Z|n2');
      await repo.link(link('e1', 'a'));
      await repo.link(link('e1', 'b'));
      expect((await repo.load()).where((x) => x.occurrenceStartUtc == null).map((x) => x.noteId), ['b']);
    });

    test('lần xảy ra so theo THỜI ĐIỂM, không theo múi giờ của đối tượng DateTime', () async {
      await repo.link(link('e1', 'n1', _o1));
      await repo.link(link('e1', 'n2', _o1.toLocal()));
      expect(await repo.load(), hasLength(1));
      expect((await repo.load()).single.noteId, 'n2');
    });

    test('tờ cả chuỗi và tờ từng lần cùng tồn tại; mỗi lần có tờ riêng', () async {
      await repo.link(link('e1', 'ser'));
      await repo.link(link('e1', 'a', _o1));
      await repo.link(link('e1', 'b', _o2));
      expect(await repo.load(), hasLength(3));
    });

    test('thứ tự tải ổn định: theo sự kiện, tờ cả chuỗi trước rồi các lần theo thời gian (không phụ thuộc thứ tự gắn)', () async {
      await repo.link(link('e2', 'z'));
      await repo.link(link('e1', 'b', _o2));
      await repo.link(link('e1', 'a', _o1));
      await repo.link(link('e1', 'ser'));
      expect(show(await repo.load()), 'e1|series|ser ; e1|2026-11-02T02:00:00.000Z|a ; e1|2026-11-09T02:00:00.000Z|b ; e2|series|z');
    });

    test('gỡ theo sự kiện: chỉ gỡ liên kết của sự kiện đó; sự kiện không có liên kết thì không lỗi', () async {
      await repo.link(link('e1', 'a', _o1));
      await repo.link(link('e1', 'ser'));
      await repo.link(link('e2', 'x'));
      await repo.unlinkEvent('e1');
      expect(show(await repo.load()), 'e2|series|x');
      await repo.unlinkEvent('khong-co');
      await repo.unlinkEvent('e1');
      expect(await repo.load(), hasLength(1));
    });

    test('gỡ theo ghi chú (xóa ghi chú): gỡ mọi liên kết trỏ tới nó ở mọi sự kiện; liên kết khác còn nguyên', () async {
      await repo.link(link('e1', 'shared', _o1));
      await repo.link(link('e2', 'shared'));
      await repo.link(link('e2', 'keep', _o2));
      await repo.unlinkNote('shared');
      expect(show(await repo.load()), 'e2|2026-11-09T02:00:00.000Z|keep');
      await repo.unlinkNote('khong-co');
      expect(await repo.load(), hasLength(1));
    });
  });
}

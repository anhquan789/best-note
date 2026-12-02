import 'dart:async';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/utils/ids.dart';
import 'package:best_note/data/calendar/recurrence_edit.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/repositories/calendar_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

ProviderContainer make(FakeCalendarRepository repo, {WorkspaceRole role = WorkspaceRole.owner}) {
  final c = ProviderContainer(overrides: [
    calendarRepositoryProvider.overrideWithValue(repo),
    clockProvider.overrideWithValue(() => DateTime(2026, 10, 26, 10)),
    currentRoleProvider.overrideWith(() => _Role(role)),
  ]);
  addTearDown(c.dispose);
  c.listen(calendarProvider, (_, _) {});
  return c;
}

final start = DateTime.utc(2026, 10, 27, 8);
final end = DateTime.utc(2026, 10, 27, 9);

final _uuidV4 = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$');

void main() {
  group('sửa/xóa sự kiện lặp theo phạm vi', () {
    final first = DateTime.utc(2026, 10, 26, 2);
    final second = DateTime.utc(2026, 11, 2, 2);
    CalendarEvent series() => CalendarEvent.timed(id: 'ser', title: 'Họp tuần', startUtc: first, endUtc: first.add(const Duration(hours: 1)), tz: 'Asia/Ho_Chi_Minh', rrule: 'FREQ=WEEKLY;COUNT=6');
    CalendarEvent edited(CalendarEvent s, {String title = 'Đã dời'}) => CalendarEvent.timed(id: s.id, title: title, startUtc: second, endUtc: second.add(const Duration(hours: 1)), tz: s.tz!, rrule: s.rrule, revision: s.revision);

    Future<(ProviderContainer, FakeCalendarRepository, CalendarEvent)> setup({WorkspaceRole role = WorkspaceRole.owner, bool failSave = false}) async {
      final repo = FakeCalendarRepository();
      final saved = await repo.createEvent(series());
      repo.failSave = failSave;
      final c = make(repo, role: role);
      await c.read(calendarProvider.future);
      return (c, repo, saved);
    }

    test('chỉ lần này: danh sách có chuỗi (thêm EXDATE) và sự kiện đơn lẻ mới; chỉ mục ngày phản ánh đúng', () async {
      final (c, _, s) = await setup();
      final change = await c.read(calendarProvider.notifier).editScoped(s.id, second, edited(s), EditScope.thisOnly);
      final data = c.read(calendarProvider).value!;
      final root = data.eventById('ser')!;
      expect(root.exdates.map((d) => d.toUtc()), [second]);
      expect(root.revision, s.revision + 1, reason: 'revision của bản đã lưu, không phải bản lạc quan');
      final one = data.eventById(change.upserts.firstWhere((e) => e.id != 'ser').id)!;
      expect((one.title, one.isRecurring), ('Đã dời', false));
      final index = c.read(eventIndexProvider)!;
      expect(index.on(DateTime(2026, 11, 2)).map((e) => e.title), contains('Đã dời'));
      expect(index.on(DateTime(2026, 11, 2)).map((e) => e.title), isNot(contains('Họp tuần')), reason: 'lần cũ đã bị loại khỏi chuỗi');
      expect(index.on(DateTime(2026, 11, 9)).map((e) => e.title), contains('Họp tuần'));
    });

    test('lạc quan: danh sách đổi ngay trước khi repository trả về', () async {
      final (c, _, s) = await setup();
      final f = c.read(calendarProvider.notifier).editScoped(s.id, second, edited(s), EditScope.thisOnly);
      expect(c.read(calendarProvider).value!.eventById('ser')!.exdates, hasLength(1));
      await f;
    });

    test('từ lần này trở đi và xóa theo phạm vi cập nhật danh sách', () async {
      final (c, _, s) = await setup();
      final n = c.read(calendarProvider.notifier);
      await n.editScoped(s.id, second, edited(s), EditScope.thisAndFollowing);
      final data = c.read(calendarProvider).value!;
      expect(data.eventById('ser')!.rrule, 'FREQ=WEEKLY;COUNT=1');
      expect(data.events.where((e) => e.title == 'Đã dời' && e.isRecurring), hasLength(1));
      final after = data.eventById('ser')!;
      await n.deleteScoped('ser', first, EditScope.all);
      expect(c.read(calendarProvider).value!.eventById('ser'), isNull);
      expect(after.id, 'ser');
    });

    test('xung đột: ném conflict, danh sách quay về bản mới của chuỗi và không giữ sự kiện mới', () async {
      final (c, repo, s) = await setup();
      repo.simulateRemoteEdit('ser', title: 'Người khác sửa');
      await expectLater(c.read(calendarProvider.notifier).editScoped(s.id, second, edited(s), EditScope.thisAndFollowing), throwsA(isA<CalendarException>().having((e) => e.isConflict, 'isConflict', true)));
      final data = c.read(calendarProvider).value!;
      expect(data.eventById('ser')!.title, 'Người khác sửa');
      expect(data.events.where((e) => e.title == 'Đã dời'), isEmpty);
    });

    test('revision người dùng đã thấy (edited.revision) mới là cơ sở so sánh, không phải bản đang có trong danh sách', () async {
      final (c, _, s) = await setup();
      final stale = CalendarEvent.timed(id: s.id, title: 'Đã dời', startUtc: second, endUtc: second.add(const Duration(hours: 1)), tz: s.tz!, rrule: s.rrule, revision: s.revision - 1);
      await expectLater(c.read(calendarProvider.notifier).editScoped(s.id, second, stale, EditScope.thisOnly), throwsA(isA<CalendarException>().having((e) => e.isConflict, 'isConflict', true)));
      expect(c.read(calendarProvider).value!.eventById('ser')!.exdates, isEmpty);
    });

    test('repository lỗi: hoàn lại đúng danh sách ban đầu', () async {
      final (c, _, s) = await setup(failSave: true);
      List<(String, int, String?)> snap() => ([for (final e in c.read(calendarProvider).value!.events) (e.id, e.exdates.length, e.rrule)]..sort((a, b) => a.$1.compareTo(b.$1)));
      final before = snap();
      await expectLater(c.read(calendarProvider.notifier).editScoped(s.id, second, edited(s), EditScope.thisOnly), throwsA(isA<CalendarException>()));
      await expectLater(c.read(calendarProvider.notifier).deleteScoped(s.id, second, EditScope.all), throwsA(isA<CalendarException>()));
      expect(snap(), before, reason: 'cùng tập sự kiện (thứ tự có thể đổi khi thêm lại)');
    });

    test('người xem và người bình luận không sửa/xóa theo phạm vi được', () async {
      for (final role in [WorkspaceRole.viewer, WorkspaceRole.commenter]) {
        final (c, _, s) = await setup(role: role);
        await expectLater(c.read(calendarProvider.notifier).editScoped(s.id, second, edited(s), EditScope.all), throwsA(isA<CalendarException>()), reason: '$role');
        await expectLater(c.read(calendarProvider.notifier).deleteScoped(s.id, second, EditScope.all), throwsA(isA<CalendarException>()), reason: '$role');
        expect(c.read(calendarProvider).value!.eventById('ser'), isNotNull);
      }
    });

    test('kiểm tên và giờ kết thúc của bản sửa; sự kiện không có trong danh sách là lỗi', () async {
      final (c, _, s) = await setup();
      final n = c.read(calendarProvider.notifier);
      await expectLater(n.editScoped(s.id, second, edited(s, title: '  '), EditScope.thisOnly), throwsA(isA<CalendarException>()));
      final bad = CalendarEvent.timed(id: s.id, title: 'x', startUtc: second, endUtc: second, tz: s.tz!, rrule: s.rrule, revision: s.revision);
      await expectLater(n.editScoped(s.id, second, bad, EditScope.thisOnly), throwsA(isA<CalendarException>()));
      await expectLater(n.editScoped('khong-co', second, edited(s), EditScope.thisOnly), throwsA(isA<CalendarException>()));
      await expectLater(n.deleteScoped('khong-co', second, EditScope.all), throwsA(isA<CalendarException>()));
    });
  });

  test('tạo sự kiện: hiện ngay (lạc quan) rồi thay bằng bản đã lưu có id thật', () async {
    final c = make(FakeCalendarRepository());
    await c.read(calendarProvider.future);
    final before = c.read(calendarProvider).value!.events.length;
    final f = c.read(calendarProvider.notifier).createTimed(title: '  Họp mới  ', startUtc: start, endUtc: end, tz: 'Asia/Ho_Chi_Minh');
    final during = c.read(calendarProvider).value!.events;
    expect(during, hasLength(before + 1));
    expect(during.last.id, matches(_uuidV4), reason: 'mã thật do máy khách sinh ngay từ đầu');
    expect(during.last.title, 'Họp mới', reason: 'tên được cắt khoảng trắng');
    final saved = await f;
    final after = c.read(calendarProvider).value!.events;
    expect(after, hasLength(before + 1));
    expect(saved.id, during.last.id, reason: 'mã không đổi sau khi lưu');
    expect(after.where((e) => e.id == saved.id), hasLength(1));
  });

  test('sự kiện mới nằm trong chỉ mục theo ngày của người xem', () async {
    final c = make(FakeCalendarRepository());
    await c.read(calendarProvider.future);
    await c.read(calendarProvider.notifier).createTimed(title: 'Mới', startUtc: start, endUtc: end, tz: 'Asia/Ho_Chi_Minh');
    final index = c.read(eventIndexProvider)!;
    expect(index.on(DateTime(2026, 10, 27)).map((e) => e.title), contains('Mới'));
  });

  test('repository lỗi: hoàn lại danh sách và ném CalendarException', () async {
    final c = make(FakeCalendarRepository(FakeCalendarScenario.normal, true));
    await c.read(calendarProvider.future);
    final before = c.read(calendarProvider).value!.events.map((e) => e.id).toList();
    await expectLater(c.read(calendarProvider.notifier).createTimed(title: 'Lỗi', startUtc: start, endUtc: end, tz: 'UTC'), throwsA(isA<CalendarException>()));
    expect(c.read(calendarProvider).value!.events.map((e) => e.id).toList(), before);
  });

  test('lỗi lạ (không phải CalendarException) cũng hoàn lại và đổi thành thông báo thân thiện', () async {
    final c = make(_Boom());
    await c.read(calendarProvider.future);
    await expectLater(c.read(calendarProvider.notifier).createTimed(title: 'X', startUtc: start, endUtc: end, tz: 'UTC'), throwsA(isA<CalendarException>().having((e) => e.message, 'message', contains('Kiểm tra mạng'))));
    expect(c.read(calendarProvider).value!.events.any((e) => e.title == 'X'), isFalse);
  });

  test('người xem và người bình luận không tạo được (kiểm quyền trong notifier)', () async {
    for (final role in [WorkspaceRole.viewer, WorkspaceRole.commenter]) {
      final c = make(FakeCalendarRepository(), role: role);
      await c.read(calendarProvider.future);
      await expectLater(c.read(calendarProvider.notifier).createTimed(title: 'X', startUtc: start, endUtc: end, tz: 'UTC'), throwsA(isA<CalendarException>()), reason: '$role');
      expect(c.read(calendarProvider).value!.events.any((e) => e.title == 'X'), isFalse);
    }
  });

  test('kiểm tên: rỗng, toàn khoảng trắng, quá dài (đếm theo ký tự, kể cả emoji)', () async {
    final c = make(FakeCalendarRepository());
    await c.read(calendarProvider.future);
    final n = c.read(calendarProvider.notifier);
    for (final bad in ['', '   ', 'a' * (maxEventTitle + 1), '😀' * (maxEventTitle + 1)]) {
      await expectLater(n.createTimed(title: bad, startUtc: start, endUtc: end, tz: 'UTC'), throwsA(isA<CalendarException>()), reason: bad.length.toString());
    }
    await n.createTimed(title: '😀' * maxEventTitle, startUtc: start, endUtc: end, tz: 'UTC');
  });

  test('giờ kết thúc phải sau giờ bắt đầu', () async {
    final c = make(FakeCalendarRepository());
    await c.read(calendarProvider.future);
    await expectLater(c.read(calendarProvider.notifier).createTimed(title: 'X', startUtc: end, endUtc: start, tz: 'UTC'), throwsA(isA<CalendarException>()));
    await expectLater(c.read(calendarProvider.notifier).createTimed(title: 'X', startUtc: start, endUtc: start, tz: 'UTC'), throwsA(isA<CalendarException>()));
  });

  test('lịch chưa tải xong thì từ chối (không ghi đè trạng thái)', () async {
    final c = ProviderContainer(overrides: [
      calendarRepositoryProvider.overrideWithValue(FakeCalendarRepository(FakeCalendarScenario.loading)),
      currentRoleProvider.overrideWith(() => _Role(WorkspaceRole.owner)),
    ]);
    addTearDown(c.dispose);
    c.listen(calendarProvider, (_, _) {});
    await expectLater(c.read(calendarProvider.notifier).createTimed(title: 'X', startUtc: start, endUtc: end, tz: 'UTC'), throwsA(isA<CalendarException>()));
    expect(c.read(calendarProvider).isLoading, isTrue);
  });

  test('hai lần tạo liên tiếp không ghi đè nhau', () async {
    final c = make(FakeCalendarRepository());
    await c.read(calendarProvider.future);
    final n = c.read(calendarProvider.notifier);
    final a = n.createTimed(title: 'A', startUtc: start, endUtc: end, tz: 'UTC');
    final b = n.createTimed(title: 'B', startUtc: start.add(const Duration(hours: 2)), endUtc: end.add(const Duration(hours: 2)), tz: 'UTC');
    await Future.wait([a, b]);
    final titles = c.read(calendarProvider).value!.events.map((e) => e.title).toList();
    expect(titles, containsAll(['A', 'B']));
    expect(titles.where((t) => t == 'A' || t == 'B'), hasLength(2));
    expect(c.read(calendarProvider).value!.events.map((e) => e.id).toSet(), hasLength(c.read(calendarProvider).value!.events.length), reason: 'không có mã trùng');
  });

  test('thử lại cùng mã sau lỗi mạng không tạo trùng (idempotent)', () async {
    final repo = FakeCalendarRepository(FakeCalendarScenario.normal, true);
    final c = make(repo);
    await c.read(calendarProvider.future);
    final n = c.read(calendarProvider.notifier);
    const id = '11111111-1111-4111-8111-111111111111';
    await expectLater(n.createTimed(id: id, title: 'Họp', startUtc: start, endUtc: end, tz: 'UTC'), throwsA(isA<CalendarException>()));
    repo.failSave = false;
    await n.createTimed(id: id, title: 'Họp', startUtc: start, endUtc: end, tz: 'UTC');
    await n.createTimed(id: id, title: 'Họp (sửa)', startUtc: start, endUtc: end, tz: 'UTC');
    final mine = c.read(calendarProvider).value!.events.where((e) => e.id == id).toList();
    expect(mine, hasLength(1));
    expect(mine.single.title, 'Họp', reason: 'cùng mã: không ghi đè, trả về bản đang lưu (idempotent thật sự)');
    final fresh = make(repo);
    final loaded = await fresh.read(calendarProvider.future);
    expect(loaded.events.where((e) => e.id == id), hasLength(1), reason: 'repository cũng chỉ giữ một bản');
  });

  test('newUuid: đúng dạng UUID v4 và không trùng', () {
    final ids = {for (var i = 0; i < 2000; i++) newUuid()};
    expect(ids, hasLength(2000));
    expect(ids.every(_uuidV4.hasMatch), isTrue);
  });

  group('sửa / xóa / hoàn tác', () {
    CalendarEvent timed(String id, String title, {int hour = 8}) => CalendarEvent.timed(id: id, title: title, startUtc: DateTime.utc(2026, 10, 27, hour), endUtc: DateTime.utc(2026, 10, 27, hour + 1), tz: 'UTC');

    test('sửa: cập nhật ngay, lưu bản cắt khoảng trắng, repository nhớ lại khi tải lại', () async {
      final repo = FakeCalendarRepository();
      final c = make(repo);
      final data = await c.read(calendarProvider.future);
      final e2 = data.eventById('e2')!;
      final next = CalendarEvent.timed(id: 'e2', title: '  Mới  ', startUtc: e2.startUtc!, endUtc: e2.endUtc!, tz: e2.tz!, colorIndex: 5, revision: e2.revision);
      final f = c.read(calendarProvider.notifier).edit(next);
      expect(c.read(calendarProvider).value!.eventById('e2')!.title, 'Mới', reason: 'lạc quan');
      await f;
      final again = await make(repo).read(calendarProvider.future);
      expect(again.eventById('e2')!.title, 'Mới');
      expect(again.eventById('e2')!.colorIndex, 5);
      expect(again.events.where((e) => e.id == 'e2'), hasLength(1));
    });

    test('sửa: quyền, tên, giờ kết thúc, sự kiện không còn đều bị từ chối và không đổi dữ liệu', () async {
      final viewer = make(FakeCalendarRepository(), role: WorkspaceRole.viewer);
      await viewer.read(calendarProvider.future);
      final e = viewer.read(calendarProvider).value!.eventById('e2')!;
      await expectLater(viewer.read(calendarProvider.notifier).edit(CalendarEvent.timed(id: 'e2', title: 'X', startUtc: e.startUtc!, endUtc: e.endUtc!, tz: e.tz!)), throwsA(isA<CalendarException>()));
      final c = make(FakeCalendarRepository());
      await c.read(calendarProvider.future);
      final n = c.read(calendarProvider.notifier);
      final s = e.startUtc!, en = e.endUtc!;
      await expectLater(n.edit(CalendarEvent.timed(id: 'e2', title: '  ', startUtc: s, endUtc: en, tz: 'UTC')), throwsA(isA<CalendarException>()));
      await expectLater(n.edit(CalendarEvent.timed(id: 'e2', title: 'X', startUtc: s, endUtc: s, tz: 'UTC')), throwsA(isA<CalendarException>()), reason: 'độ dài 0');
      await expectLater(n.edit(timed('khong-co', 'X')), throwsA(isA<CalendarException>()));
      expect(c.read(calendarProvider).value!.eventById('e2')!.title, 'Khách hàng Nhật: demo');
    });

    test('sửa lỗi repository: hoàn lại bản cũ', () async {
      final repo = FakeCalendarRepository(FakeCalendarScenario.normal, true);
      final c = make(repo);
      final data = await c.read(calendarProvider.future);
      final e = data.eventById('e2')!;
      await expectLater(c.read(calendarProvider.notifier).edit(CalendarEvent.timed(id: 'e2', title: 'Hỏng', startUtc: e.startUtc!, endUtc: e.endUtc!, tz: e.tz!)), throwsA(isA<CalendarException>()));
      expect(c.read(calendarProvider).value!.eventById('e2')!.title, 'Khách hàng Nhật: demo');
    });

    test('xóa: biến mất ngay, trả về sự kiện đã xóa, tải lại không còn; hoàn tác đưa lại đúng một bản', () async {
      final repo = FakeCalendarRepository();
      final c = make(repo);
      await c.read(calendarProvider.future);
      final n = c.read(calendarProvider.notifier);
      final f = n.delete('e2');
      expect(c.read(calendarProvider).value!.eventById('e2'), isNull, reason: 'lạc quan');
      final removed = await f;
      expect(removed.id, 'e2');
      expect((await make(repo).read(calendarProvider.future)).eventById('e2'), isNull);
      await n.restore(removed);
      await n.restore(removed); // hoàn tác lặp không tạo trùng
      expect(c.read(calendarProvider).value!.events.where((e) => e.id == 'e2'), hasLength(1));
      expect((await make(repo).read(calendarProvider.future)).events.where((e) => e.id == 'e2'), hasLength(1));
    });

    test('xóa: quyền, không tồn tại, lỗi repository (hoàn lại)', () async {
      final viewer = make(FakeCalendarRepository(), role: WorkspaceRole.viewer);
      await viewer.read(calendarProvider.future);
      await expectLater(viewer.read(calendarProvider.notifier).delete('e2'), throwsA(isA<CalendarException>()));
      expect(viewer.read(calendarProvider).value!.eventById('e2'), isNotNull);
      final c = make(FakeCalendarRepository());
      await c.read(calendarProvider.future);
      await expectLater(c.read(calendarProvider.notifier).delete('khong-co'), throwsA(isA<CalendarException>()));
      final bad = make(FakeCalendarRepository(FakeCalendarScenario.normal, true));
      await bad.read(calendarProvider.future);
      await expectLater(bad.read(calendarProvider.notifier).delete('e2'), throwsA(isA<CalendarException>()));
      expect(bad.read(calendarProvider).value!.eventById('e2'), isNotNull);
    });

    test('hoàn tác khi repository lỗi: không để lại sự kiện treo', () async {
      final repo = FakeCalendarRepository();
      final c = make(repo);
      await c.read(calendarProvider.future);
      final removed = await c.read(calendarProvider.notifier).delete('e2');
      repo.failSave = true;
      await expectLater(c.read(calendarProvider.notifier).restore(removed), throwsA(isA<CalendarException>()));
      expect(c.read(calendarProvider).value!.eventById('e2'), isNull);
    });

    CalendarEvent mine(CalendarEvent e, String title) => e.copyWith(title: title);

    test('revision tăng sau mỗi lần ghi (tạo 1, sửa +1)', () async {
      final c = make(FakeCalendarRepository());
      final data = await c.read(calendarProvider.future);
      final e2 = data.eventById('e2')!;
      expect(e2.revision, 1);
      final saved = await c.read(calendarProvider.notifier).edit(mine(e2, 'Lần 1'));
      expect(saved.revision, 2);
      final again = await c.read(calendarProvider.notifier).edit(mine(saved, 'Lần 2'));
      expect(again.revision, 3);
      final created = await c.read(calendarProvider.notifier).createTimed(title: 'Mới', startUtc: DateTime.utc(2026, 10, 28, 3), endUtc: DateTime.utc(2026, 10, 28, 4), tz: 'UTC');
      expect(created.revision, 1);
    });

    test('sửa khi người khác đã sửa trước: ném conflict, danh sách quay về bản mới, không ghi đè', () async {
      final repo = FakeCalendarRepository();
      final c = make(repo);
      final data = await c.read(calendarProvider.future);
      final seen = data.eventById('e2')!; // revision 1 người dùng đã thấy
      repo.simulateRemoteEdit('e2', title: 'Bản của Linh'); // revision 2 ở máy chủ
      Object? err;
      try {
        await c.read(calendarProvider.notifier).edit(mine(seen, 'Bản của tôi'));
      } catch (e) {
        err = e;
      }
      expect(err, isA<CalendarException>().having((e) => e.isConflict, 'isConflict', isTrue).having((e) => e.remote!.title, 'remote.title', 'Bản của Linh'));
      final shown = c.read(calendarProvider).value!.eventById('e2')!;
      expect(shown.title, 'Bản của Linh');
      expect(shown.revision, 2);
      expect((await make(repo).read(calendarProvider.future)).eventById('e2')!.title, 'Bản của Linh', reason: 'máy chủ không bị ghi đè');
    });

    test('"Giữ bản của tôi": gọi lại với revision của bản mới thì ghi đè có chủ ý', () async {
      final repo = FakeCalendarRepository();
      final c = make(repo);
      final seen = (await c.read(calendarProvider.future)).eventById('e2')!;
      repo.simulateRemoteEdit('e2', title: 'Bản của Linh');
      late CalendarException conflict;
      try {
        await c.read(calendarProvider.notifier).edit(mine(seen, 'Bản của tôi'));
      } on CalendarException catch (e) {
        conflict = e;
      }
      final saved = await c.read(calendarProvider.notifier).edit(mine(seen, 'Bản của tôi').copyWith(revision: conflict.remote!.revision));
      expect(saved.title, 'Bản của tôi');
      expect(saved.revision, 3);
      expect((await make(repo).read(calendarProvider.future)).eventById('e2')!.title, 'Bản của tôi');
    });

    test('xóa khi người khác vừa sửa: ném conflict, KHÔNG xóa, danh sách giữ bản mới; "Vẫn xóa" xóa đúng bản mới', () async {
      final repo = FakeCalendarRepository();
      final c = make(repo);
      final seen = (await c.read(calendarProvider.future)).eventById('e2')!;
      repo.simulateRemoteEdit('e2', title: 'Bản của Linh');
      late CalendarException conflict;
      try {
        await c.read(calendarProvider.notifier).delete('e2');
      } on CalendarException catch (e) {
        conflict = e;
      }
      expect(conflict.isConflict, isTrue);
      expect(seen.revision, 1);
      expect(c.read(calendarProvider).value!.eventById('e2')!.title, 'Bản của Linh');
      expect((await make(repo).read(calendarProvider.future)).eventById('e2'), isNotNull, reason: 'máy chủ vẫn còn sự kiện');
      final removed = await c.read(calendarProvider.notifier).delete('e2', revision: conflict.remote!.revision);
      expect(removed.title, 'Bản của Linh');
      expect((await make(repo).read(calendarProvider.future)).eventById('e2'), isNull);
    });

    test('hoàn tác xóa giữ revision tăng đơn điệu', () async {
      final repo = FakeCalendarRepository();
      final c = make(repo);
      await c.read(calendarProvider.future);
      final removed = await c.read(calendarProvider.notifier).delete('e2');
      await c.read(calendarProvider.notifier).restore(removed);
      expect(c.read(calendarProvider).value!.eventById('e2')!.revision, greaterThan(removed.revision));
    });

    test('hoàn lại khi lỗi KHÔNG ghi đè thay đổi mới hơn lên cùng sự kiện (sửa tiếp trong lúc chờ)', () async {
      final repo = _Gated();
      final c = make(repo);
      final seen = (await c.read(calendarProvider.future)).eventById('e2')!;
      final n = c.read(calendarProvider.notifier);
      final first = n.edit(seen.copyWith(title: 'Lần 1 (sẽ lỗi)'));
      await Future<void>.delayed(Duration.zero);
      expect(c.read(calendarProvider).value!.eventById('e2')!.title, 'Lần 1 (sẽ lỗi)');
      // Người dùng sửa tiếp khi lần 1 còn đang chờ: lần 2 thành công (revision đúng vì lần 1 chưa tới máy chủ).
      final second = await n.edit(seen.copyWith(title: 'Lần 2'));
      expect(second.title, 'Lần 2');
      repo.releaseFirst(); // lần 1 giờ mới báo lỗi
      await expectLater(first, throwsA(isA<CalendarException>()));
      final shown = c.read(calendarProvider).value!.eventById('e2')!;
      expect(shown.title, 'Lần 2', reason: 'không bị hoàn lại về bản gốc làm mất lần sửa 2');
      expect(shown.revision, second.revision);
    });

    test('hoàn lại khi lỗi vẫn hoạt động bình thường nếu không có thay đổi nào khác', () async {
      final repo = _Gated();
      final c = make(repo);
      final seen = (await c.read(calendarProvider.future)).eventById('e2')!;
      final f = c.read(calendarProvider.notifier).edit(seen.copyWith(title: 'Sẽ lỗi'));
      await Future<void>.delayed(Duration.zero);
      repo.releaseFirst();
      await expectLater(f, throwsA(isA<CalendarException>()));
      expect(c.read(calendarProvider).value!.eventById('e2')!.title, seen.title);
    });

    test('xóa lỗi: sự kiện được hoàn lại đúng một bản', () async {
      final repo = FakeCalendarRepository(FakeCalendarScenario.normal, true);
      final c = make(repo);
      await c.read(calendarProvider.future);
      await expectLater(c.read(calendarProvider.notifier).delete('e2'), throwsA(isA<CalendarException>()));
      expect(c.read(calendarProvider).value!.events.where((e) => e.id == 'e2'), hasLength(1));
    });

    test('chỉ mục theo ngày theo kịp sau khi sửa ngày và sau khi xóa', () async {
      final c = make(FakeCalendarRepository());
      final data = await c.read(calendarProvider.future);
      final e = data.eventById('e4')!; // Retro sprint 12, ngày mai 10:00 giờ Hà Nội
      expect(c.read(eventIndexProvider)!.on(DateTime(2026, 10, 27)).map((x) => x.id), contains('e4'));
      await c.read(calendarProvider.notifier).edit(CalendarEvent.timed(id: 'e4', title: e.title, startUtc: e.startUtc!.add(const Duration(days: 2)), endUtc: e.endUtc!.add(const Duration(days: 2)), tz: e.tz!, revision: e.revision));
      expect(c.read(eventIndexProvider)!.on(DateTime(2026, 10, 27)).map((x) => x.id), isNot(contains('e4')));
      expect(c.read(eventIndexProvider)!.on(DateTime(2026, 10, 29)).map((x) => x.id), contains('e4'));
      await c.read(calendarProvider.notifier).delete('e4');
      expect(c.read(eventIndexProvider)!.on(DateTime(2026, 10, 29)).map((x) => x.id), isNot(contains('e4')));
    });
  });
}

class _Boom extends FakeCalendarRepository {
  @override
  Future<CalendarEvent> createEvent(CalendarEvent draft) async => throw StateError('boom');
}

/// Repository mà lần gọi updateEvent ĐẦU TIÊN chờ rồi báo lỗi khi được thả, các lần sau chạy bình thường.
class _Gated extends FakeCalendarRepository {
  final _gate = Completer<void>();
  bool _first = true;

  void releaseFirst() => _gate.complete();

  @override
  Future<CalendarEvent> updateEvent(CalendarEvent event) async {
    if (_first) {
      _first = false;
      await _gate.future;
      throw const CalendarException('Không lưu được sự kiện. Kiểm tra mạng rồi thử lại.');
    }
    return super.updateEvent(event);
  }

}

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/utils/ids.dart';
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
    expect(mine.single.title, 'Họp (sửa)', reason: 'cùng mã là upsert');
    final fresh = make(repo);
    final loaded = await fresh.read(calendarProvider.future);
    expect(loaded.events.where((e) => e.id == id), hasLength(1), reason: 'repository cũng chỉ giữ một bản');
  });

  test('newUuid: đúng dạng UUID v4 và không trùng', () {
    final ids = {for (var i = 0; i < 2000; i++) newUuid()};
    expect(ids, hasLength(2000));
    expect(ids.every(_uuidV4.hasMatch), isTrue);
  });
}

class _Boom extends FakeCalendarRepository {
  @override
  Future<CalendarEvent> createEvent(CalendarEvent draft) async => throw StateError('boom');
}

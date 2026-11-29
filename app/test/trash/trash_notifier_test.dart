import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/models/note.dart';
import 'package:best_note/data/repositories/trash_repository.dart';
import 'package:best_note/data/providers/trash_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _t0 = DateTime(2026, 11, 29, 12);

TrashedNote note(String id, int daysAgo, {Duration extra = Duration.zero}) =>
    TrashedNote(id: id, title: id, preview: '', deletedBy: 'A', trashedAt: _t0.subtract(Duration(days: daysAgo)).subtract(extra));

/// Repository có thể được lệnh thất bại sau [okCalls] lần gọi thành công.
class TestRepo implements TrashRepository {
  TestRepo(this.items, {this.okCalls = 1000});
  final List<TrashedNote> items;
  int okCalls;
  final calls = <String>[];

  Future<void> _op(String name, String id) async {
    if (okCalls-- <= 0) throw const TrashException('Mất mạng');
    calls.add('$name:$id');
  }

  @override
  Future<List<TrashedNote>> load() async => items;
  @override
  Future<void> restore(String id) => _op('restore', id);
  @override
  Future<void> undoRestore(String id) => _op('undo', id);
  @override
  Future<void> purge(String id) => _op('purge', id);
}

class _Offline extends OfflineNotifier {
  @override
  bool build() => true;
}

Future<ProviderContainer> make(TestRepo repo, {bool offline = false}) async {
  final c = ProviderContainer(overrides: [
    trashRepositoryProvider.overrideWithValue(repo),
    clockProvider.overrideWithValue(() => _t0),
    if (offline) offlineProvider.overrideWith(_Offline.new),
  ]);
  addTearDown(c.dispose);
  await c.read(trashProvider.future);
  return c;
}

List<String> ids(ProviderContainer c) => c.read(trashProvider).requireValue.map((n) => n.id).toList();

void main() {
  group('hạn thùng rác tính từ trashedAt và đồng hồ', () {
    test('còn 7 ngày, còn 1 ngày, hết hạn', () {
      expect(note('a', 23).daysLeft(_t0), 7);
      expect(note('b', 29).daysLeft(_t0), 1);
      expect(note('c', 30).daysLeft(_t0), 0);
      expect(note('c', 30).isExpired(_t0), isTrue);
      expect(note('d', 29, extra: const Duration(hours: 23)).daysLeft(_t0), 1, reason: 'còn 1 giờ vẫn là "còn 1 ngày"');
      expect(note('e', 31).daysLeft(_t0), 0);
    });

    test('qua nửa đêm: cùng ghi chú, đồng hồ đi tiếp thì hạn giảm', () {
      final n = note('a', 28);
      expect(n.daysLeft(_t0), 2);
      expect(n.daysLeft(_t0.add(const Duration(days: 1))), 1);
      expect(n.isExpired(_t0.add(const Duration(days: 2))), isTrue);
    });

    test('tải: bỏ mục đã hết hạn, sắp mới nhất trước', () async {
      final c = await make(TestRepo([note('old', 29), note('expired', 30), note('new', 1)]));
      expect(ids(c), ['new', 'old']);
    });
  });

  group('lỗi repository: hoàn lại danh sách và báo lỗi', () {
    for (final (name, run) in <(String, Future<void> Function(ProviderContainer))>[
      ('restore', (c) => c.read(trashProvider.notifier).restore(c.read(trashProvider).requireValue.first)),
      ('purge', (c) => c.read(trashProvider.notifier).purge(c.read(trashProvider).requireValue.first)),
      ('restoreAll', (c) => c.read(trashProvider.notifier).restoreAll()),
      ('purgeAll', (c) => c.read(trashProvider.notifier).purgeAll()),
    ]) {
      test('$name lỗi ngay: danh sách nguyên vẹn, ném TrashException', () async {
        final c = await make(TestRepo([note('a', 1), note('b', 2), note('c', 3)], okCalls: 0));
        await expectLater(run(c), throwsA(isA<TrashException>()));
        expect(ids(c), ['a', 'b', 'c']);
      });
    }

    test('restoreAll lỗi giữa chừng: phần đã xong biến mất, phần chưa xử lý trở lại', () async {
      final repo = TestRepo([note('a', 1), note('b', 2), note('c', 3)], okCalls: 1);
      final c = await make(repo);
      await expectLater(c.read(trashProvider.notifier).restoreAll(), throwsA(isA<TrashException>()));
      expect(repo.calls, ['restore:a']);
      expect(ids(c), ['b', 'c']);
    });

    test('purgeAll lỗi giữa chừng tương tự', () async {
      final repo = TestRepo([note('a', 1), note('b', 2), note('c', 3)], okCalls: 2);
      final c = await make(repo);
      await expectLater(c.read(trashProvider.notifier).purgeAll(), throwsA(isA<TrashException>()));
      expect(repo.calls, ['purge:a', 'purge:b']);
      expect(ids(c), ['c']);
    });

    test('lỗi lạ (không phải TrashException) cũng được hoàn lại và đổi thành TrashException', () async {
      final repo = ThrowingRepo([note('a', 1)]);
      final c = await make(repo);
      await expectLater(c.read(trashProvider.notifier).restore(c.read(trashProvider).requireValue.first), throwsA(isA<TrashException>()));
      expect(ids(c), ['a']);
    });
  });

  group('ngoại tuyến: notifier tự chặn xóa vĩnh viễn', () {
    test('purge và purgeAll ném lỗi, không gọi repository, danh sách giữ nguyên', () async {
      final repo = TestRepo([note('a', 1), note('b', 2)]);
      final c = await make(repo, offline: true);
      final n = c.read(trashProvider.notifier);
      await expectLater(n.purge(c.read(trashProvider).requireValue.first), throwsA(isA<TrashException>()));
      await expectLater(n.purgeAll(), throwsA(isA<TrashException>()));
      expect(repo.calls, isEmpty);
      expect(ids(c), ['a', 'b']);
    });

    test('khôi phục vẫn làm được khi ngoại tuyến', () async {
      final repo = TestRepo([note('a', 1)]);
      final c = await make(repo, offline: true);
      await c.read(trashProvider.notifier).restore(c.read(trashProvider).requireValue.first);
      expect(repo.calls, ['restore:a']);
      expect(ids(c), isEmpty);
    });
  });

  test('hoàn tác lỗi giữa chừng: chỉ ghi chú đã xử lý trở lại, phần còn lại vẫn đã khôi phục', () async {
    final repo = TestRepo([note('a', 1), note('b', 2), note('c', 3)]);
    final c = await make(repo);
    final all = [...c.read(trashProvider).requireValue];
    await c.read(trashProvider.notifier).restoreAll();
    repo.okCalls = 1; // chỉ một lần undo thành công
    await expectLater(c.read(trashProvider.notifier).undoRestore(all), throwsA(isA<TrashException>()));
    expect(ids(c), ['a']);
    expect(repo.calls.where((e) => e.startsWith('undo')), ['undo:a']);
  });

  test('hoàn tác lỗi ngay: danh sách vẫn trống', () async {
    final repo = TestRepo([note('a', 1)]);
    final c = await make(repo);
    final all = [...c.read(trashProvider).requireValue];
    await c.read(trashProvider.notifier).restoreAll();
    repo.okCalls = 0;
    await expectLater(c.read(trashProvider.notifier).undoRestore(all), throwsA(isA<TrashException>()));
    expect(ids(c), isEmpty);
  });

  test('hoàn tác khôi phục đưa ghi chú trở lại đúng thứ tự', () async {
    final repo = TestRepo([note('a', 1), note('b', 2)]);
    final c = await make(repo);
    final all = [...c.read(trashProvider).requireValue];
    await c.read(trashProvider.notifier).restoreAll();
    expect(ids(c), isEmpty);
    await c.read(trashProvider.notifier).undoRestore(all);
    expect(ids(c), ['a', 'b']);
    expect(repo.calls, containsAllInOrder(['restore:a', 'restore:b', 'undo:a', 'undo:b']));
  });
}

class ThrowingRepo extends TestRepo {
  ThrowingRepo(super.items);
  @override
  Future<void> restore(String id) async => throw StateError('lạ');
}

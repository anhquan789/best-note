import 'dart:async';

import 'package:best_note/data/comments/cloud_comments_repository.dart';
import 'package:best_note/data/comments/comments.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/repositories/comments_repository.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

const _root = 'workspaces/w1/notes/n1/comments';

class _Store extends InMemoryDocStore {
  int listens = 0;

  @override
  Stream<List<DocSnap>> watch(String collectionPath, {required int limit}) {
    listens++;
    return super.watch(collectionPath, limit: limit);
  }
}

/// Hẹn giờ giả: ghi lại khoảng chờ, test tự cho chạy.
class _Timers {
  final made = <_FakeTimer>[];
  Timer call(Duration d, void Function() run) {
    final t = _FakeTimer(d, run);
    made.add(t);
    return t;
  }

  List<int> get seconds => [for (final t in made) t.delay.inSeconds];
  void fire() => made.last.run();
}

class _FakeTimer implements Timer {
  _FakeTimer(this.delay, this.run);
  final Duration delay;
  final void Function() run;
  bool cancelled = false;
  @override
  void cancel() => cancelled = true;
  @override
  bool get isActive => !cancelled;
  @override
  int get tick => 0;
}

Future<void> _pump() => Future<void>.delayed(const Duration(milliseconds: 20));

Future<void> _put(InMemoryDocStore s, String id, String body) =>
    s.commit([DocWrite.set('$_root/$id', {'threadId': id, 'blockId': 'b1', 'quote': 'Đoạn', 'by': 'u2', 'body': body, 'at': DateTime.utc(2026, 5, 1)}, merge: false)]);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late _Store store;
  late _Timers timers;
  var locked = false;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory(), workspaceId: 'w1');
    addTearDown(db.close);
    store = _Store();
    timers = _Timers();
    locked = false;
  });

  CloudCommentsRepository repo() => CloudCommentsRepository(
        store: store,
        wid: 'w1',
        uid: 'u1',
        db: db,
        timer: timers.call,
        isNoteExcluded: (_) => locked,
        outbox: OutboxRecorder(db, now: () => DateTime.utc(2026, 5, 2), newOpId: () => 'op'),
      );

  (List<int>, List<Object>, StreamSubscription<List<CommentThread>>) listen() {
    final seen = <int>[];
    final errors = <Object>[];
    final sub = repo().watch('n1').listen((t) => seen.add(t.length), onError: errors.add);
    addTearDown(sub.cancel);
    return (seen, errors, sub);
  }

  test('lỗi tạm thời: nghe lại sau khi chờ, bình luận mới hiện; không báo lỗi lên màn', () async {
    final (seen, errors, _) = listen();
    await _pump();
    store.failWatchers(const DocUnavailable());
    await _pump();
    expect((store.watchers, store.listens), (0, 1));
    expect(timers.seconds, [2]);
    await _put(store, 't1', 'Đến lúc mất mạng');
    timers.fire();
    await _pump();
    expect((store.watchers, store.listens, seen.last), (1, 2, 1));
    expect(errors, isEmpty);
  });

  test('lỗi liên tiếp: chờ gấp đôi đến trần 60 giây; nhận được dữ liệu thì tính lại từ đầu', () async {
    listen();
    await _pump();
    for (var i = 0; i < 7; i++) {
      // Lỗi ngay khi vừa nghe lại, trước khi có dữ liệu.
      store.failOnListen = const DocUnavailable();
      if (i == 0) {
        store.failWatchers(const DocUnavailable());
      } else {
        timers.fire();
      }
      await _pump();
    }
    expect(timers.seconds, [2, 4, 8, 16, 32, 60, 60]);
    store.failOnListen = null;
    timers.fire();
    await _pump();
    store.failWatchers(const DocUnavailable());
    await _pump();
    expect(timers.seconds.last, 2);
  });

  test('mất quyền: không nghe lại', () async {
    final (_, errors, _) = listen();
    await _pump();
    store.revoke();
    await _pump();
    expect(errors.single, isA<CommentException>());
    expect(timers.made, isEmpty);
    expect(store.watchers, 0);
  });

  test('hai lỗi liền nhau chỉ hẹn một lần; không bao giờ có hai người nghe', () async {
    listen();
    await _pump();
    store.failWatchers(const DocUnavailable());
    store.failWatchers(const DocUnavailable());
    await _pump();
    expect(timers.made, hasLength(1));
    timers.fire();
    timers.fire();
    await _pump();
    expect((store.watchers, store.listens), (1, 2));
  });

  test('đóng màn: hủy hẹn giờ; hẹn giờ lỡ chạy cũng không nghe lại', () async {
    final (_, _, sub) = listen();
    await _pump();
    store.failWatchers(const DocUnavailable());
    await _pump();
    await sub.cancel();
    expect(timers.made.single.cancelled, isTrue);
    timers.fire();
    await _pump();
    expect((store.watchers, store.listens), (0, 1));
  });

  test('khóa ghi chú trong lúc chờ: không nghe lại', () async {
    listen();
    await _pump();
    store.failWatchers(const DocUnavailable());
    await _pump();
    locked = true;
    timers.fire();
    await _pump();
    expect((store.watchers, store.listens), (0, 1));
  });
}

import 'dart:convert';
import 'dart:math';

import 'package:best_note/data/comments/cloud_comments_repository.dart';
import 'package:best_note/data/comments/comments.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_calendar_repository.dart';
import 'package:best_note/data/drift/drift_event_notes_repository.dart';
import 'package:best_note/data/drift/drift_folders_repository.dart';
import 'package:best_note/data/drift/drift_note_actions_repository.dart';
import 'package:best_note/data/drift/drift_note_documents_repository.dart';
import 'package:best_note/data/drift/drift_tags_repository.dart';
import 'package:best_note/data/drift/drift_tasks_repository.dart';
import 'package:best_note/data/drift/drift_templates_repository.dart';
import 'package:best_note/data/drift/drift_trash_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/models/note_template.dart';
import 'package:best_note/data/sync/conflict_resolver.dart';
import 'package:best_note/data/sync/field_conflict_resolver.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/pull_engine.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:best_note/data/sync/workspace_hub.dart';
import 'package:drift/native.dart';

import 'disk_full.dart';

import 'rules_user_store.dart';

/// Q370: thế giới nhỏ để chạy ngẫu nhiên: ba máy, hai người (u1 có hai máy), mỗi người một không gian cá nhân, chung một không gian `wS`.
var shared = 'wS';

/// Hai người của thế giới đang chạy (mỗi thế giới đặt lại trong [World.start]).
var u1 = 'u1', u2 = 'u2';

/// Máy chủ mà thế giới chạy trên đó. [realRules]: kho tự áp Rules thật nên [Net] không giả lập quyền nữa (Q383).
class Backend {
  Backend({required this.admin, required this.userStore, required this.account, this.realRules = false});
  final LiveDocStore admin;
  final LiveDocStore Function(String uid) userStore;

  /// Tạo người dùng cho nhãn `u1`/`u2`, trả uid.
  final Future<String> Function(String label) account;
  final bool realRules;
}

Backend memoryBackend() {
  final store = InMemoryDocStore();
  final users = <String, RulesUserStore>{};
  return Backend(admin: store, userStore: (uid) => users[uid] ??= RulesUserStore(store, uid), account: (label) async => label);
}

/// Một bước của kịch bản: sinh sẵn từ hạt giống, nên bỏ bớt bước để rút gọn mà các bước còn lại không đổi.
class Step {
  Step(this.kind, this.device, this.inShared, this.a, this.b);
  final String kind;
  final int device, a, b;
  final bool inShared;
  @override
  String toString() => '$kind(máy ${['A1', 'A2', 'B'][device]}${inShared ? ', chung' : ''}, $a, $b)';
}

const _kinds = {
  'create': 8, 'edit': 12, 'addBlock': 5, 'title': 3, 'trash': 4, 'restore': 3, 'folder': 3, 'move': 3, 'tag': 2, 'color': 2, 'delTag': 1, 'renameTag': 2, 'purge': 2, 'resolve': 3, 'delEvent': 2, 'delTask': 2, 'renameFolder': 3, 'newTemplate': 2, 'editTemplate': 2, 'delTemplate': 1, 'undoTemplate': 1, 'editEvent': 5, 'editTask': 5, 'comment': 6, 'reply': 6, 'editComment': 6, 'delComment': 4, 'resolveComment': 3, 'delFolder': 1,
  'event': 4, 'task': 4, 'link': 2, 'sync': 22, 'send': 6, 'race': 8, 'role': 2, 'remove': 1, 'invite': 2, 'fullWrite': 2, 'fullSync': 1,
};

List<Step> script(int seed, {int length = 40}) {
  final r = Random(seed * 2654435761 % 0x7fffffff);
  final total = _kinds.values.reduce((x, y) => x + y);
  return [
    for (var i = 0; i < length; i++)
      () {
        var n = r.nextInt(total);
        final kind = _kinds.entries.firstWhere((e) => (n -= e.value) < 0).key;
        return Step(kind, r.nextInt(3), r.nextBool(), r.nextInt(1 << 20), r.nextInt(1 << 20));
      }(),
  ];
}

/// Kho của MỘT máy: kiểm quyền như Rules (rút gọn) và chen lỗi mạng theo lượt gọi.
class Net implements LiveDocStore, PagedDocStore {
  Net(this.world, this.uid);
  final World world;
  final String uid;

  var calls = 0;
  int failFrom = -1, loseReplyAt = -1;
  var denyAll = false;

  /// Chỉ gửi, chưa kéo: lượt đọc theo trang (chỉ bên kéo dùng) đứt.
  var noPull = false;

  /// Tắt app ngay sau lượt ghi mất phản hồi: chụp hàng đợi đúng lúc đó, mọi lượt gọi sau đều hỏng.
  var kill = false;
  Future<List<Map<String, Object?>>>? _atDeath;

  void _die() {
    if (!kill || _atDeath != null) return;
    failFrom = calls + 1;
    _atDeath = device.db.customSelect('SELECT op_id, attempts, last_error, next_attempt_at FROM outbox').get().then((rows) => [for (final r in rows) r.data]);
  }

  /// Mở lại app: những gì app "ghi thêm" về các thao tác sau khi đã chết thì bỏ; không còn thao tác nào đang bay.
  Future<void> restart() async {
    final rows = await _atDeath;
    _atDeath = null;
    kill = false;
    device.db.opsInFlight.clear();
    for (final r in rows ?? const []) {
      await device.db.customStatement('UPDATE outbox SET attempts = ?, last_error = ?, next_attempt_at = ? WHERE op_id = ?', [r['attempts'], r['last_error'], r['next_attempt_at'], r['op_id']]);
    }
  }

  late final Device device;

  /// Khác null: trước mỗi lời gọi (và sau mỗi lần đọc trong giao dịch) nhường một số lượt ngẫu nhiên, để hai lượt đồng bộ chạy xen nhau (Q399).
  /// Số lượt lấy từ hạt giống nên chạy lại ra đúng thứ tự cũ.
  Random? interleave;
  Future<void> _pause() async {
    final r = interleave;
    if (r == null) return;
    for (var i = r.nextInt(4); i > 0; i--) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  void heal() {
    failFrom = -1;
    loseReplyAt = -1;
    denyAll = false;
    noPull = false;
  }

  bool _read(String path) {
    final s = path.split('/');
    if (s[0] == 'users') return s[1] == uid;
    return s[1] == 'p_$uid' || (s[1] == shared && world.roles[uid] != null);
  }

  bool _write(String path) {
    final s = path.split('/');
    if (s[0] == 'users') return false;
    return s[1] == 'p_$uid' || (s[1] == shared && (world.roles[uid] == 'owner' || world.roles[uid] == 'editor'));
  }

  /// Trả true nếu lượt này phải "mất phản hồi" sau khi làm xong.
  bool _call(String path, {bool write = false}) {
    final n = ++calls;
    if (failFrom >= 0 && n >= failFrom) throw const DocUnavailable();
    if (denyAll || (!world.backend.realRules && !(write ? _write(path) : _read(path)))) throw DocPermissionDenied(op: write ? 'write' : 'read', path: path);
    return n == loseReplyAt;
  }

  LiveDocStore get _store => world.backend.userStore(uid);
  PagedDocStore get _paged => _store as PagedDocStore;

  /// Kho từ chối trong khi người dùng CÓ quyền là Rules chặt hơn app tưởng: ghi lại để điều kiện cuối báo.
  Future<T> _checked<T>(List<String> paths, bool write, Future<T> Function() call) async {
    try {
      return await call();
    } on DocPermissionDenied {
      if (!denyAll && paths.isNotEmpty && paths.every(write ? _write : _read)) world.violations.add('${device.name}: ${write ? 'ghi' : 'đọc'} ${paths.join(', ')} bị từ chối');
      rethrow;
    } on DocInvalid catch (e) {
      world.violations.add('${device.name}: ${paths.join(', ')} không hợp lệ: $e');
      rethrow;
    }
  }

  @override
  Future<Map<String, Object?>?> get(String path) async {
    await _pause();
    _call(path);
    return _checked([path], false, () => _store.get(path));
  }

  @override
  Future<List<DocSnap>> where(String collectionPath, String field, Object? isEqualTo) async {
    await _pause();
    _call(collectionPath);
    return _checked([collectionPath], false, () => _store.where(collectionPath, field, isEqualTo));
  }

  @override
  Future<List<DocSnap>> list(String collectionPath, {required int limit}) async {
    await _pause();
    _call(collectionPath);
    return _checked([collectionPath], false, () => _store.list(collectionPath, limit: limit));
  }

  @override
  Future<List<DocSnap>> pageByUpdated(String collectionPath, {DocCursor? after, required int limit}) async {
    await _pause();
    if (noPull) throw const DocUnavailable();
    _call(collectionPath);
    return _checked([collectionPath], false, () => _paged.pageByUpdated(collectionPath, after: after, limit: limit));
  }

  @override
  Future<List<DocSnap>> pageById(String collectionPath, {String? afterId, required int limit}) async {
    await _pause();
    if (noPull) throw const DocUnavailable();
    _call(collectionPath);
    return _checked([collectionPath], false, () => _paged.pageById(collectionPath, afterId: afterId, limit: limit));
  }

  @override
  Future<void> commit(List<DocWrite> writes) async {
    await _pause();
    var lose = false;
    for (final w in writes) {
      lose |= _call(w.path, write: true);
    }
    // Như Rules: không bình luận được vào ghi chú đã xóa hẳn (người dùng thấy mục bị từ chối, không phải từ chối oan).
    var purgedNote = false;
    for (final w in writes) {
      if (w.path.contains('/comments/')) purgedNote |= (await world.server.get(w.path.split('/comments/').first))?['purged'] == true;
    }
    if (purgedNote) throw DocPermissionDenied(op: 'write', path: writes.first.path);
    // Như Rules: lời của bình luận đã xóa không ghi được nữa (sửa từ máy khác thành mục bị từ chối; gửi lại lệnh xóa thì cổng đẩy hiểu là đã gửi).
    // Không phải từ chối oan.
    var onDeleted = false;
    for (final w in writes) {
      if (w.path.contains('/comments/') && w.data.containsKey('body')) onDeleted |= (await world.server.get(w.path))?['deleted'] == true;
    }
    if (onDeleted) throw DocPermissionDenied(op: 'write', path: writes.first.path);
    // Lệnh tạo bình luận gửi trùng (hai lượt đồng bộ chồng nhau, Q399): Rules không cho ghi đè, cổng đẩy đọc lại thấy đã tới thì coi là xong.
    for (final w in writes) {
      if (w.path.contains('/comments/') && w.data.containsKey('threadId')) {
        final cur = await world.server.get(w.path);
        if (cur != null && cur['body'] == w.data['body'] && cur['by'] == uid) throw DocPermissionDenied(op: 'write', path: w.path);
      }
    }
    await _checked([for (final w in writes) w.path], true, () => _store.commit(writes));
    if (lose) {
      _die();
      throw const DocUnavailable();
    }
  }

  @override
  Future<T> runTransaction<T>(Future<T> Function(DocTxn txn) body) async {
    var lose = false;
    final touched = <String>[];
    final out = await _checked(touched, true, () => _store.runTransaction((txn) => body(_Txn(txn, this, (l) => lose |= l, touched.add))));
    if (lose) {
      _die();
      throw const DocUnavailable();
    }
    return out;
  }

  @override
  Stream<List<DocSnap>> watch(String collectionPath, {required int limit}) => throw UnimplementedError();
}

class _Txn implements DocTxn {
  _Txn(this.inner, this.net, this.lost, this.touched);
  final _seen = <String, Map<String, Object?>?>{};

  /// Phần `casMeta` của Rules cho ghi chú, sự kiện, việc, để bài trong bộ nhớ cũng bắt được: `lastBumps` 1..100, `opIds` tối đa 20,
  /// revision mới bằng revision cũ (tạo mới: 0) cộng `lastBumps`.
  void _casMeta(String path, Map<String, Object?> data) {
    final parts = path.split('/');
    if (parts.length != 4 || !const ['notes', 'events', 'tasks'].contains(parts[2]) || !_seen.containsKey(path)) return;
    final bumps = data['lastBumps'], revision = data['revision'], ids = data['opIds'];
    final old = (_seen[path]?['revision'] as int?) ?? 0;
    if (bumps is! int || bumps < 1 || bumps > 100 || (ids != null && (ids is! List || ids.length > 20)) || revision != old + bumps) {
      net.world.violations.add('${net.device.name}: ghi $path sai casMeta (revision $old → $revision, lastBumps $bumps, opIds ${ids is List ? ids.length : ids})');
    }
  }
  final void Function(String) touched;
  final DocTxn inner;
  final Net net;
  final void Function(bool) lost;

  @override
  Future<Map<String, Object?>?> get(String path) {
    net._call(path);
    touched(path);
    return inner.get(path).then((data) async {
      _seen[path] = data;
      await net._pause(); // khe đọc → ghi: máy khác ghi xen thì giao dịch chạy lại
      return data;
    });
  }

  @override
  void set(String path, Map<String, Object?> data, {bool merge = true}) {
    lost(net._call(path, write: true));
    touched(path);
    _casMeta(path, data);
    inner.set(path, data, merge: merge);
  }
}

class Device {
  Device(this.world, this.name, this.uid) : db = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_$uid') {
    net = Net(world, uid)..device = this;
  }
  final World world;
  final String name, uid;
  final AppDatabase db;
  late final Net net;

  AppDatabase view(bool inShared) => inShared ? AppDatabase.view(db, shared) : db;

  Future<void> sync() async {
    net.calls = 0;
    final now = world.now;
    OutboxRecorder rec(AppDatabase d) => OutboxRecorder(d, now: now, newOpId: world.id);
    final notes = ConflictResolver(db, recorder: rec(db), now: now), fields = FieldConflictResolver(db, recorder: rec(db), now: now);
    // Đúng thứ tự của bộ điều phối: đẩy cá nhân, rồi kéo cá nhân, rồi từng không gian chung qua hub.
    try {
      final push = await SyncEngine(db: db, gateway: FirestoreRemoteGateway(store: net, uid: uid), now: now, jitter: () => 0.5, autoMerge: (op) async => await notes.tryAutoMerge(op) || await fields.tryAutoMerge(op)).syncOnce();
      if (push.stoppedOffline) return;
      await PullEngine(db: db, store: net, uid: uid).pull();
    } catch (e) {
      world.note('$name: cá nhân: $e');
    }
    final held = await world.tokensIn(view(true));
    try {
      final report = await WorkspaceSyncHub(base: db, store: net, uid: uid, now: now).syncAll();
      if (report.purged.contains(shared)) {
        world.excused.addAll(held); // đã báo mất quyền (kèm số thay đổi chưa gửi)
        world.attrs.removeWhere((_, v) => v.wid == shared && v.devices.contains(name));
        world.tagAttrs.removeWhere((_, v) => v.wid == shared && v.devices.contains(name));
        world.folderAttrs.removeWhere((_, v) => v.wid == shared && v.devices.contains(name));
        world.templateAttrs.removeWhere((_, v) => v.wid == shared && v.devices.contains(name));
        world.comments.removeWhere((_, v) => v.devices.contains(name));
        world.purged.removeWhere((id, wid) => wid == shared && world.purger[id] == name);
        world.eventAttrs.removeWhere((_, v) => v.wid == shared && v.devices.contains(name));
        world.taskAttrs.removeWhere((_, v) => v.wid == shared && v.devices.contains(name));
        world.deleted.removeWhere((_, v) => v.wid == shared && v.device == name);
      }
    } catch (e) {
      world.note('$name: chung: $e');
    }
  }
}

final _token = RegExp(r'‹\d+›');

class World {
  World([Backend? backend]) : backend = backend ?? memoryBackend();
  final Backend backend;
  LiveDocStore get server => backend.admin;

  /// Lần kho từ chối trong khi người dùng có quyền.
  final violations = <String>[];
  final roles = <String, String?>{};
  late final List<Device> devices;

  /// Mọi chữ người dùng đã gõ và ghi được vào máy.
  final written = <String>{};

  /// Thuộc tính ghi chú người dùng đã đổi (khóa: mã ghi chú và tên trường): những máy nào đổi và giá trị cuối cùng.
  final attrs = <(String, String), ({Set<String> devices, Object? value, String wid})>{};
  void changed(Device d, AppDatabase db, String noteId, String field, Object? value) =>
      attrs[(noteId, field)] = (devices: {...?attrs[(noteId, field)]?.devices, d.name}, value: value, wid: db.workspaceId);

  /// Tên, màu thư mục người dùng đã đổi.
  final folderAttrs = <(String, String), ({Set<String> devices, Object? value, String wid})>{};

  /// Trường sự kiện, việc người dùng đã đổi.
  final eventAttrs = <(String, String), ({Set<String> devices, Object? value, String wid})>{}, taskAttrs = <(String, String), ({Set<String> devices, Object? value, String wid})>{};

  void _field(Map<(String, String), ({Set<String> devices, Object? value, String wid})> into, Device d, AppDatabase db, String recordId, String field, Object? value, Object? old) {
    if (value != old) into[(recordId, field)] = (devices: {...?into[(recordId, field)]?.devices, d.name}, value: value, wid: db.workspaceId);
  }

  /// Bình luận đã ghi được vào máy: mã → ghi chú, người viết, lời của từng lần viết và những máy đã viết.
  final comments = <String, ({String noteId, String uid, List<String> bodies, Set<String> devices})>{};
  final deletedComments = <String>{};

  CloudCommentsRepository commentsOf(Device d) {
    final db = d.view(true);
    return CloudCommentsRepository(store: d.net, wid: shared, uid: d.uid, db: db, outbox: OutboxRecorder(db, now: now, newOpId: id));
  }

  void wrote(Device d, String commentId, String noteId, String body) {
    final old = comments[commentId];
    comments[commentId] = (noteId: noteId, uid: d.uid, bodies: [...?old?.bodies, body], devices: {...?old?.devices, d.name});
  }

  Future<void> _comment(Device d, Step s, String kind) async {
    if (roles[d.uid] == 'viewer' || roles[d.uid] == null) return; // giao diện ẩn nút
    if ((await d.view(true).notes.listActive()).isEmpty) await _write(d, Step('create', s.device, true, s.a, s.b), 'create');
    final notes = await d.view(true).notes.listActive();
    if (notes.isEmpty) return;
    final repo = commentsOf(d);
    var note = notes[s.a % notes.length];
    var threads = await repo.load(note.id);
    // Sửa, xóa: chọn ghi chú có lời của chính mình.
    if (kind == 'editComment' || kind == 'delComment') {
      for (final n in notes) {
        final found = [for (final t in await repo.load(n.id)) if (t.comments.any((c) => c.authorId == d.uid && !c.deleted)) t];
        if (found.isNotEmpty) {
          (note, threads) = (n, found);
          break;
        }
      }
    }
    threads.sort((x, y) => x.id.compareTo(y.id));
    final body = 'bl‹${_n++}›';
    if (kind == 'comment' || threads.isEmpty) {
      if (kind != 'comment' && kind != 'reply') return;
      final tid = id();
      await repo.save(CommentThread(id: tid, noteId: note.id, blockId: note.doc.blocks.isEmpty ? 'b' : note.doc.blocks.first.id, quote: 'q', createdAt: now(), comments: [Comment(id: tid, authorId: d.uid, body: body, createdAt: now())]));
      wrote(d, tid, note.id, body);
      return;
    }
    final t = threads[s.b % threads.length];
    if (kind == 'reply') {
      final cid = id();
      await repo.save(t.copyWith(comments: [...t.comments, Comment(id: cid, authorId: d.uid, body: body, createdAt: now())]));
      wrote(d, cid, note.id, body);
    } else if (kind == 'resolveComment') {
      await repo.save(CommentThread(id: t.id, noteId: note.id, blockId: t.blockId, quote: t.quote, createdAt: t.createdAt, comments: t.comments, resolved: !t.resolved));
    } else {
      final mine = [for (final c in t.comments) if (c.authorId == d.uid && !c.deleted) c];
      if (mine.isEmpty) return;
      final c = mine[(s.a >> 3) % mine.length];
      final next = kind == 'delComment' ? c.copyWith(body: '', deleted: true) : c.copyWith(body: body);
      await repo.save(t.copyWith(comments: [for (final x in t.comments) x.id == c.id ? next : x]));
      if (kind == 'delComment') {
        deletedComments.add(c.id);
      } else {
        wrote(d, c.id, note.id, body);
      }
    }
  }

  /// Luồng bình luận người dùng thấy trên [d] (mạng lành).
  Future<List<String>> threadsOn(Device d, String noteId) async => [
        for (final t in await commentsOf(d).load(noteId))
          '${t.id} ${t.resolved} ${[for (final c in t.comments) '${c.id}:${c.deleted ? '(xóa)' : c.body}']}',
      ]..sort();

  Future<String?> _checkComments() async {
    final held = <String>{}; // mã bình luận còn ở mục bị từ chối hay xung đột: có lý do
    for (final d in devices) {
      for (final status in [OutboxStatus.rejected, OutboxStatus.conflict]) {
        for (final o in await d.view(true).outbox.byStatus(status)) {
          if (o.entity == 'comment') held.add(o.entityId);
        }
      }
    }
    for (final d in devices) {
      final stuckNotes = {for (final status in [OutboxStatus.rejected, OutboxStatus.conflict]) for (final o in await d.view(true).outbox.byStatus(status)) if (o.entity == 'note') o.entityId};
      for (final o in await d.view(true).outbox.byStatus(OutboxStatus.pending)) {
        if (o.entity == 'comment' && stuckNotes.contains((jsonDecode(o.payload) as Map)['noteId'])) held.add(o.entityId);
      }
    }
    final seen = <String, int>{};
    for (final MapEntry(key: cid, value: c) in comments.entries) {
      final doc = await server.get('workspaces/$shared/notes/${c.noteId}/comments/$cid');
      final note = await server.get('workspaces/$shared/notes/${c.noteId}');
      if (held.contains(cid) || note == null || note['purged'] == true) continue;
      // Trả lời của một luồng mà bình luận gốc còn bị giữ thì cũng chờ theo.
      if (doc == null) {
        if (held.isNotEmpty) continue;
        return 'mất bình luận $cid (${c.bodies.last}) của ghi chú ${c.noteId}';
      }
      if (deletedComments.contains(cid)) {
        if (doc['deleted'] != true) return 'bình luận $cid đã xóa mà máy chủ vẫn còn: ${doc['body']}';
        continue;
      }
      if (!c.bodies.contains(doc['body'])) return 'bình luận $cid mang lời lạ: ${doc['body']}';
      if (c.devices.length == 1 && doc['body'] != c.bodies.last) return 'bình luận $cid mất lần sửa cuối của ${c.devices.single}: ${doc['body']} thay vì ${c.bodies.last}';
      seen['${doc['body']}'] = (seen['${doc['body']}'] ?? 0) + 1;
    }
    final twice = seen.entries.where((e) => e.value > 1);
    if (twice.isNotEmpty) return 'bình luận bị nhân đôi: ${twice.first.key}';
    for (final noteId in {for (final c in comments.values) c.noteId}) {
      List<String>? first;
      for (final d in devices) {
        if (roles[d.uid] == null || await d.view(true).notes.byId(noteId) == null) continue;
        d.net.heal();
        final mine = [for (final line in await threadsOn(d, noteId)) if (!held.any(line.contains)) line];
        first ??= mine;
        if (jsonEncode(mine) != jsonEncode(first)) return 'bình luận của $noteId hiện khác nhau:\n  ${d.name}: $mine\n  máy trước: $first';
      }
    }
    return null;
  }

  /// Mô tả, màu, tên mẫu người dùng đã đổi.
  final templateAttrs = <(String, String), ({Set<String> devices, Object? value, String wid})>{};

  /// Mẫu mỗi máy vừa xóa, để hoàn tác.
  final trashedTemplates = <String, List<(NoteTemplate, String)>>{};

  /// Sự kiện, việc, thư mục, mẫu người dùng đã xóa (mã → nơi và máy): không bao giờ sống lại.
  final deleted = <String, ({String wid, String collection, String device})>{};

  /// Ghi chú → những máy đã đổi nó.
  final writers = <String, Set<String>>{};

  Future<Map<String, String>> _noteState(AppDatabase db) async => {
        for (final n in [...await db.notes.listActive(), ...await db.notes.listTrashed()]) n.id: '${n.isTrashed} ${n.colorIndex} ${n.tagIds} ${n.doc.folderId} ${n.doc.title} ${[for (final b in n.doc.blocks) b.text]}',
      };

  /// Tên, màu thẻ người dùng đã đổi: như [attrs] nhưng cho thẻ.
  final tagAttrs = <(String, String), ({Set<String> devices, Object? value, String wid})>{};

  /// Ghi chú người dùng đã xóa hẳn (mã → không gian): máy chủ phải xóa và không máy nào được có lại.
  final purged = <String, String>{};
  final purger = <String, String>{};

  /// Gỡ xung đột ghi chú [o] theo một trong ba lựa chọn của người dùng; phần bị bỏ theo lựa chọn thì không tính là mất.
  Future<void> resolveConflict(Device d, AppDatabase db, OutboxOp o, int choice) async {
    final resolver = ConflictResolver(db, recorder: OutboxRecorder(db, now: now, newOpId: id), now: now);
    final dropped = <String>{};
    void scan(String x) => dropped.addAll(_token.allMatches(x).map((m) => m[0]!));
    if (choice % 3 == 1) scan(o.remote ?? '');
    if (choice % 3 == 2) {
      final local = await db.notes.byId(o.entityId);
      if (local != null) scan('${local.doc.title} ${[for (final b in local.doc.blocks) b.text]}');
      for (final status in OutboxStatus.values) {
        for (final x in await db.outbox.byStatus(status)) {
          if (x.entity == 'note' && x.entityId == o.entityId) scan(x.payload);
        }
      }
    }
    try {
      switch (choice % 3) {
        case 0:
          await resolver.resolve(o.opId);
        case 1:
          await resolver.keepMine(o.opId);
        case 2:
          await resolver.keepTheirs(o.opId);
          attrs.removeWhere((k, v) => k.$1 == o.entityId && v.devices.contains(d.name));
      }
      excused.addAll(dropped);
      purged.remove(o.entityId); // người dùng vừa quyết ở màn xung đột: lệnh xóa hẳn xếp sau (nếu có) bị bỏ theo
    } on StateError {
      // không còn gộp được (bản chụp đã bị bỏ)
    }
  }

  /// Chữ nằm trong dữ liệu máy đã bị xóa kèm thông báo mất quyền.
  final excused = <String>{};
  final log = <String>[];
  var _n = 0, _time = DateTime.utc(2026, 1, 1);

  String id() => 'x${_n++}';
  DateTime now() => _time = _time.add(const Duration(seconds: 1));
  void note(String line) => log.add(line);

  Future<void> start() async {
    u1 = await backend.account('u1');
    u2 = await backend.account('u2');
    shared = backend.realRules ? 'wS_$u1' : 'wS';
    roles.addAll({u1: 'owner', u2: 'editor'});
    devices = [Device(this, 'A1', u1), Device(this, 'A2', u1), Device(this, 'B', u2)];
    await server.commit([DocWrite.set('workspaces/$shared', {'name': 'Chung', 'ownerUid': u1, 'kind': 'shared', 'updatedAt': serverTimestamp}, merge: false)]);
    for (final uid in [u1, u2]) {
      await FirestoreRemoteGateway(store: backend.userStore(uid), uid: uid).ensurePersonalWorkspace('Nhà');
      await setRole(uid, roles[uid]);
    }
    for (final d in devices) {
      await d.sync();
    }
  }

  Future<void> close() async {
    for (final d in devices) {
      await d.db.close();
    }
  }

  Future<void> setRole(String uid, String? role) async {
    roles[uid] = role;
    await server.commit([
      if (role == null) ...[DocWrite.delete('workspaces/$shared/members/$uid'), DocWrite.delete('users/$uid/memberships/$shared')] else ...[
        DocWrite.set('workspaces/$shared/members/$uid', {'role': role}, merge: false),
        DocWrite.set('users/$uid/memberships/$shared', {'wid': shared, 'role': role}, merge: false),
      ],
    ]);
  }

  /// Mã chữ còn nằm trong ghi chú hay hàng đợi của [db] (đúng không gian đó).
  Future<Set<String>> tokensIn(AppDatabase db) async {
    final found = <String>{};
    void scan(String s) => found.addAll(_token.allMatches(s).map((m) => m[0]!));
    for (final n in [...await db.notes.listActive(), ...await db.notes.listTrashed()]) {
      scan(n.doc.title);
      for (final b in n.doc.blocks) {
        scan(b.text);
      }
    }
    for (final status in OutboxStatus.values) {
      for (final o in await db.outbox.byStatus(status)) {
        scan(o.payload);
        scan(o.remote ?? '');
      }
    }
    return found;
  }

  Future<void> run(Step s) async {
    final d = devices[s.device];
    log.add('$s');
    switch (s.kind) {
      case 'comment' || 'reply' || 'editComment' || 'delComment' || 'resolveComment':
        try {
          await _comment(d, s, s.kind);
        } catch (e) {
          log.add('  không bình luận được: $e');
        }
      case 'sync':
        d.net.heal();
        // Đa phần mạng tốt; thỉnh thoảng đứt từ một lượt gọi, mất một phản hồi, hay bị từ chối cả lượt.
        switch (s.a % 8) {
          case 0:
            d.net.failFrom = 1 + s.b % 12;
          case 1 || 2:
            d.net.loseReplyAt = 1 + s.b % 12;
          case 4:
            d.net.loseReplyAt = 1 + s.b % 12;
            d.net.kill = true;
          case 3:
            d.net.denyAll = true;
        }
        if (s.b % 3 == 0) await d.db.outbox.clearBackoffAll();
        await d.sync();
        await d.net.restart();
        d.net.heal();
      case 'race':
        // Hai lượt đồng bộ chạy cùng lúc, xen nhau từng lời gọi: hai máy, hoặc (b chia hết cho 4) hai lượt chồng nhau trên một máy.
        final other = s.b % 4 == 0 ? d : devices[(s.device + 1 + s.a % 2) % devices.length];
        final order = Random(s.a * 31 + s.b);
        for (final x in {d, other}) {
          x.net.heal();
          x.net.interleave = order;
        }
        try {
          await Future.wait([d.sync(), other.sync()]);
        } finally {
          d.net.interleave = other.net.interleave = null;
        }
      case 'send':
        d.net.heal();
        d.net.noPull = true;
        await d.sync();
        d.net.heal();
        // Người dùng gõ tiếp ngay, trước lượt kéo sau.
        if (s.b.isEven) await run(Step('edit', s.device, s.inShared, s.a, s.b >> 1));
      case 'role':
        if (roles[u2] != null) await setRole(u2, s.a.isEven ? 'viewer' : 'editor');
      case 'remove':
        if (roles[u2] != null) await setRole(u2, null);
      case 'invite':
        if (roles[u2] == null) await setRole(u2, 'editor');
      case 'fullWrite' || 'fullSync':
        await fillDisk(d.db);
        try {
          if (s.kind == 'fullSync') {
            d.net.heal();
            await d.sync();
          } else {
            await _write(d, s, const ['create', 'edit', 'trash', 'event'][s.a % 4]);
          }
        } catch (e) {
          log.add('  hết chỗ: ${e.runtimeType}');
        } finally {
          await freeDisk(d.db);
        }
      default:
        try {
          final before = [await _noteState(d.view(false)), await _noteState(d.view(true))];
          await _write(d, s, s.kind);
          for (final (i, sh) in [false, true].indexed) {
            for (final e in (await _noteState(d.view(sh))).entries) {
              if (before[i][e.key] != e.value) (writers[e.key] ??= {}).add(d.name);
            }
          }
        } catch (e) {
          log.add('  không ghi được: ${e.runtimeType}'); // người dùng thấy lỗi (không tìm thấy, đang trong thùng rác...)
        }
    }
  }

  Future<void> _write(Device d, Step s, String kind) async {
    // Đã bị gỡ mà máy đã biết thì giao diện không còn không gian chung để ghi.
    final inShared = s.inShared && !(roles[d.uid] == null && (await d.view(true).notes.listActive()).isEmpty);
    final db = d.view(inShared);
    final rec = OutboxRecorder(db, now: now, newOpId: id);
    final documents = DriftNoteDocumentsRepository(db, now: now, actorId: () => d.uid, newId: id, outbox: rec);
    final actions = DriftNoteActionsRepository(db, newId: id, now: now, actorId: () => d.uid, outbox: rec);
    final folders = DriftFoldersRepository(db, now: now, actorId: () => d.uid, newId: id, outbox: rec);
    final active = await db.notes.listActive();
    T? pick<T>(List<T> l, int n) => l.isEmpty ? null : l[n % l.length];
    String token() => '‹${_n++}›';
    switch (kind) {
      case 'create':
        final t = token();
        await documents.create(NoteDocument(id: '', title: 'G', blocks: [DocBlock(id: id(), kind: DocBlockKind.paragraph, text: t)]));
        written.add(t);
      case 'edit' || 'addBlock' || 'title':
        final n = pick(active, s.a);
        if (n == null) return;
        final t = token();
        final blocks = [...n.doc.blocks];
        if (kind == 'edit' && blocks.isNotEmpty) {
          final i = s.b % blocks.length;
          blocks[i] = blocks[i].copyWith(text: '${blocks[i].text} $t');
        } else if (kind != 'title') {
          blocks.insert(s.b % (blocks.length + 1), DocBlock(id: id(), kind: DocBlockKind.paragraph, text: t));
        }
        await documents.save(n.doc.copyWith(title: kind == 'title' ? 'T${s.b % 9}' : n.doc.title, blocks: blocks));
        if (kind != 'title') written.add(t);
      case 'trash':
        final n = pick(active, s.a);
        if (n != null) await actions.trash(n.id);
      case 'restore':
        final n = pick(await db.notes.listTrashed(), s.a);
        if (n != null) await DriftTrashRepository(db, now: now, actorId: () => d.uid, outbox: rec).restore(n.id);
      case 'folder':
        await folders.create('F${s.a % 5}', s.b % 8);
      case 'move':
        final n = pick(active, s.a), f = pick(await db.folders.all(), s.b);
        if (n != null) {
          await actions.moveToFolder(n.id, f?.id ?? '');
          if ((f?.id ?? '') != n.doc.folderId) changed(d, db, n.id, 'folderId', f?.id ?? '');
        }
      case 'delFolder':
        final f = pick(await db.folders.all(), s.a);
        if (f != null) {
          await folders.delete(f.id, notesToTrash: s.b.isEven);
          deleted[f.id] = (wid: db.workspaceId, collection: 'folders', device: d.name);
        }
      case 'renameFolder':
        final f = pick(await db.folders.all(), s.a);
        if (f != null) {
          final name = s.b.isEven ? 'F${s.b % 5}' : f.name, color = s.b % 8;
          await folders.update(f.id, name: name, colorIndex: color);
          for (final (field, value, old) in [('name', name as Object, f.name as Object), ('colorIndex', color, f.colorIndex)]) {
            if (value != old) folderAttrs[(f.id, field)] = (devices: {...?folderAttrs[(f.id, field)]?.devices, d.name}, value: value, wid: db.workspaceId);
          }
        }
      case 'tag':
        final n = pick(active, s.a);
        final tag = pick(await db.tags.all(), s.b) ?? await DriftTagsRepository(db, newId: id, outbox: rec).create('t${s.b % 5}', 1);
        if (n != null) {
          await actions.setTags(n.id, [tag.id]);
          if (n.tagIds.join(',') != tag.id) changed(d, db, n.id, 'tagIds', [tag.id]);
        }
      case 'delTag':
        final tag = pick(await db.tags.all(), s.a);
        if (tag != null) await DriftTagsRepository(db, newId: id, outbox: rec).delete(tag.id);
      case 'renameTag':
        final tag = pick(await db.tags.all(), s.a);
        if (tag != null) {
          final name = s.b.isEven ? 't${s.b % 5}' : tag.name, color = s.b % 3;
          await DriftTagsRepository(db, newId: id, outbox: rec).update(tag.id, name: name, colorIndex: color);
          for (final (field, value, old) in [('name', name as Object, tag.name as Object), ('colorIndex', color, tag.colorIndex)]) {
            if (value != old) tagAttrs[(tag.id, field)] = (devices: {...?tagAttrs[(tag.id, field)]?.devices, d.name}, value: value, wid: db.workspaceId);
          }
        }
      case 'purge':
        final n = pick(await db.notes.listTrashed(), s.a);
        if (n == null) return;
        await DriftTrashRepository(db, now: now, actorId: () => d.uid, outbox: rec).purge(n.id);
        excused.addAll(_token.allMatches('${n.doc.title} ${[for (final b in n.doc.blocks) b.text]}').map((m) => m[0]!));
        attrs.removeWhere((k, _) => k.$1 == n.id);
        purged[n.id] = db.workspaceId;
        purger[n.id] = d.name;
      case 'resolve':
        final o = pick([for (final x in await db.outbox.byStatus(OutboxStatus.conflict)) if (x.entity == 'note') x], s.a);
        if (o != null) await resolveConflict(d, db, o, s.b);
      case 'delEvent':
        final e = pick(await db.events.all(), s.a);
        if (e == null) return;
        await DriftCalendarRepository(db, outbox: rec, timeZone: () => 'UTC').deleteEvent(e.id, revision: e.revision);
        deleted[e.id] = (wid: db.workspaceId, collection: 'events', device: d.name);
      case 'delTask':
        final t = pick(await db.tasks.all(), s.a);
        if (t == null) return;
        await DriftTasksRepository(db, outbox: rec, timeZone: () => 'UTC').remove(t.id);
        deleted[t.id] = (wid: db.workspaceId, collection: 'tasks', device: d.name);
      case 'newTemplate':
        await DriftTemplatesRepository(db, newId: id, outbox: rec).create('M${s.a % 5}', const []);
      case 'editTemplate':
        final repo = DriftTemplatesRepository(db, newId: id, outbox: rec);
        final m = pick(await db.templates.all(), s.a);
        if (m == null) return;
        final name = s.b % 3 == 0 ? 'M${s.b % 7}' : m.name, color = s.b % 3 == 1 ? s.b % 8 : m.colorIndex, description = s.b % 3 == 2 ? 'mô tả ${s.b % 9}' : m.description;
        await repo.rename(m.id, name);
        await repo.restyle(m.id, description: description, icon: m.icon, colorIndex: color);
        for (final (field, value, old) in [('name', name as Object, m.name as Object), ('colorIndex', color, m.colorIndex), ('description', description, m.description)]) {
          if (value != old) templateAttrs[(m.id, field)] = (devices: {...?templateAttrs[(m.id, field)]?.devices, d.name}, value: value, wid: db.workspaceId);
        }
      case 'delTemplate':
        final m = pick(await db.templates.all(), s.a);
        if (m == null) return;
        await DriftTemplatesRepository(db, newId: id, outbox: rec).delete(m.id);
        (trashedTemplates[d.name] ??= []).add((m, db.workspaceId));
        deleted[m.id] = (wid: db.workspaceId, collection: 'templates', device: d.name);
      case 'undoTemplate':
        final mine = [for (final x in trashedTemplates[d.name] ?? const <(NoteTemplate, String)>[]) if (x.$2 == db.workspaceId) x];
        if (mine.isEmpty) return;
        final (m, _) = mine.last;
        await DriftTemplatesRepository(db, newId: id, outbox: rec).restore(m, index: 0);
        trashedTemplates[d.name]!.removeWhere((x) => x.$1.id == m.id);
        deleted.remove(m.id);
        templateAttrs.removeWhere((k, _) => k.$1 == m.id);
      case 'color':
        final n = pick(active, s.a);
        if (n != null) {
          final color = 1 + s.b % 5;
          await actions.setStyle(n.id, colorIndex: color, icon: n.icon);
          if (color != n.colorIndex) changed(d, db, n.id, 'colorIndex', color);
        }
      case 'event':
        final repo = DriftCalendarRepository(db, outbox: rec, timeZone: () => 'UTC');
        final e = s.a % 3 == 0 ? null : pick(await db.events.all(), s.b);
        if (e == null) {
          await repo.createEvent(CalendarEvent.allDay(id: id(), title: 'S${s.a % 100}', startDate: DateTime.utc(2026, 3, 1 + s.b % 20)));
        } else if (s.a % 7 == 0) {
          await repo.deleteEvent(e.id, revision: e.revision);
          deleted[e.id] = (wid: db.workspaceId, collection: 'events', device: d.name);
        } else {
          await repo.updateEvent(e.copyWith(title: 'S${s.a % 100}'));
          _field(eventAttrs, d, db, e.id, 'title', 'S${s.a % 100}', e.title);
        }
      case 'task':
        final repo = DriftTasksRepository(db, outbox: rec, timeZone: () => 'UTC');
        final t = s.a % 3 == 0 ? null : pick(await db.tasks.all(), s.b);
        if (t == null) {
          await repo.create(DayTask.dated(id: id(), title: 'V${s.a % 100}', dueDate: DateTime.utc(2026, 3, 1 + s.b % 20)));
        } else if (s.a % 7 == 0) {
          await repo.remove(t.id);
          deleted[t.id] = (wid: db.workspaceId, collection: 'tasks', device: d.name);
        } else {
          await repo.update(t.copyWith(done: !t.done));
          _field(taskAttrs, d, db, t.id, 'done', !t.done, t.done);
        }
      case 'editEvent':
        final repo = DriftCalendarRepository(db, outbox: rec, timeZone: () => 'UTC');
        final e = pick(await db.events.all(), s.a);
        if (e == null) return;
        final field = const ['title', 'location', 'colorIndex'][s.b % 3];
        final Object value = field == 'colorIndex' ? (s.b >> 2) % 8 : '${field[0]}${(s.b >> 2) % 50}';
        await repo.updateEvent(e.copyWith(title: field == 'title' ? value as String : null, location: field == 'location' ? value as String : null, colorIndex: field == 'colorIndex' ? value as int : null));
        _field(eventAttrs, d, db, e.id, field, value, {'title': e.title, 'location': e.location, 'colorIndex': e.colorIndex}[field]);
      case 'editTask':
        final repo = DriftTasksRepository(db, outbox: rec, timeZone: () => 'UTC');
        final t = pick(await db.tasks.all(), s.a);
        if (t == null || t.dueDate == null) return;
        if (s.b % 3 == 0) {
          await repo.update(t.copyWith(done: !t.done));
          _field(taskAttrs, d, db, t.id, 'done', !t.done, t.done);
        } else {
          final title = s.b % 3 == 1 ? 'V${(s.b >> 2) % 50}' : t.title;
          final due = s.b % 3 == 2 ? DateTime.utc(2026, 4, 1 + (s.b >> 2) % 25) : t.dueDate!;
          await repo.update(DayTask.dated(id: t.id, title: title, dueDate: due, done: t.done, revision: t.revision, assigneeId: t.assigneeId, noteId: t.noteId, blockId: t.blockId, remindMinutes: t.remindMinutes));
          _field(taskAttrs, d, db, t.id, 'title', title, t.title);
          _field(taskAttrs, d, db, t.id, 'dueDate', due.toIso8601String().substring(0, 10), t.dueDate!.toIso8601String().substring(0, 10));
        }
      case 'link':
        final e = pick(await db.events.all(), s.a), n = pick(active, s.b);
        if (e != null && n != null) await DriftEventNotesRepository(db, outbox: rec).link(EventNoteLink(eventId: e.id, occurrenceStartUtc: null, noteId: n.id));
    }
  }

  /// Cho mạng lành, mời lại B làm biên tập, rồi đồng bộ (gỡ xung đột ghi chú bằng "giữ cả hai") tới khi không còn gì đổi.
  Future<void> settle() async {
    if (roles[u2] != 'editor') await setRole(u2, 'editor');
    var last = '';
    for (var round = 0; round < 12; round++) {
      for (final d in devices) {
        d.net.heal();
        await d.db.outbox.clearBackoffAll();
        await d.sync();
        for (final inShared in [false, true]) {
          final db = d.view(inShared);
          for (final o in await db.outbox.byStatus(OutboxStatus.conflict)) {
            if (o.entity == 'note') await resolveConflict(d, db, o, o.opId.codeUnits.fold(0, (a, b) => a + b));
          }
        }
      }
      // Kể cả máy chủ: bản gộp vừa gửi lên mà máy khác chưa kéo thì màn hình các máy chưa đổi.
      final state = jsonEncode([
        for (final d in devices) for (final s in [false, true]) await shape(d.view(s)),
        // Và hàng đợi: bản gộp vừa xếp mà chưa gửi thì chưa yên, dù màn hình chưa đổi.
        for (final d in devices) for (final s in [false, true]) for (final status in OutboxStatus.values) [for (final o in await d.view(s).outbox.byStatus(status)) o.opId],
        for (final wid in ['p_$u1', 'p_$u2', shared])
          for (final c in PullEngine.collections) [for (final d in await server.list('workspaces/$wid/$c', limit: maxQueryLimit)) '${d.id} ${d.data}'],
      ]);
      if (state == last) return;
      last = state;
    }
    throw StateError('đồng bộ không yên sau 12 vòng');
  }

  /// Thứ người dùng thấy, mỗi mục một dòng "loại mã nội dung".
  Future<List<String>> shape(AppDatabase db, {Set<String> hidden = const {}, Set<String> heldNames = const {}}) async {
    final folders = {for (final f in await db.folders.all()) f.id: f.name};
    // Máy đang giữ một thẻ cùng tên chưa lên được máy chủ thì thẻ của máy chủ mang đuôi ở riêng máy đó: so theo tên gốc.
    String plain(String name) {
      final base = name.replaceFirst(RegExp(r' \(x\d+\)$'), '');
      return heldNames.contains(base) ? base : name;
    }

    final tags = {for (final t in await db.tags.all()) t.id: plain(t.name)};
    return [
      for (final n in [...await db.notes.listActive(), ...await db.notes.listTrashed()])
        'G ${n.id} ${n.isTrashed ? 'thùng rác' : ''} "${n.doc.title}" ${[for (final b in n.doc.blocks) b.text]} @${hidden.contains(n.doc.folderId) ? '' : folders[n.doc.folderId] ?? ''} #${[for (final t in n.tagIds) if (!hidden.contains(t)) tags[t]]..sort()}',
      for (final f in folders.entries) 'F ${f.key} ${f.value}',
      for (final t in tags.entries) 'T ${t.key} ${t.value}',
      for (final m in await db.templates.all()) 'M ${m.id} ${m.name} ${m.description} ${m.colorIndex}',
      for (final e in await db.events.all()) 'E ${e.id} ${e.title}',
      for (final t in await db.tasks.all()) 'V ${t.id} ${t.title} ${t.done}',
      for (final l in await db.eventNotes.all()) if (await db.events.byId(l.eventId) != null) 'L ${l.eventId} ${l.noteId}',
    ]..sort();
  }

  /// null = đạt; không thì mô tả chỗ sai.
  Future<String?> check() async {
    if (violations.isNotEmpty) return 'Rules từ chối khi có quyền:\n  ${violations.take(3).join('\n  ')}';
    // 1. Không mất chữ trong im lặng.
    final found = <String>{...excused};
    for (final wid in ['p_$u1', 'p_$u2', shared]) {
      for (final d in await server.list('workspaces/$wid/notes', limit: maxQueryLimit)) {
        found.addAll(_token.allMatches('${jsonEncode(d.data['blocks'] ?? const [])}${d.data['title']}').map((m) => m[0]!));
      }
    }
    for (final d in devices) {
      for (final s in [false, true]) {
        final db = d.view(s);
        for (final status in OutboxStatus.values) {
          for (final o in await db.outbox.byStatus(status)) {
            found.addAll(_token.allMatches('${o.payload}${o.remote}').map((m) => m[0]!));
          }
        }
      }
    }
    final lost = written.difference(found);
    if (lost.isNotEmpty) return 'mất chữ ${lost.join(' ')} mà không có xung đột, bị từ chối hay báo mất quyền';

    // 1b. Thuộc tính chỉ MỘT máy đổi thì máy chủ phải có giá trị cuối của máy đó, trừ khi còn chờ người dùng quyết hay thư mục đã bị xóa.
    final waiting = <String>{};
    for (final d in devices) {
      for (final s in [false, true]) {
        for (final status in [OutboxStatus.conflict, OutboxStatus.rejected]) {
          for (final o in await d.view(s).outbox.byStatus(status)) {
            waiting.addAll(o.entityId.split('|'));
          }
        }
      }
    }
    for (final MapEntry(key: (noteId, field), value: change) in attrs.entries) {
      if (change.devices.length != 1 || waiting.contains(noteId)) continue;
      final doc = await server.get('workspaces/${change.wid}/notes/$noteId');
      if (doc == null || doc['purged'] == true) continue;
      final value = change.value;
      if (field == 'folderId' && value != '' && (await server.get('workspaces/${change.wid}/folders/$value'))?['purged'] != false) continue;
      if (value is List && waiting.any(value.contains)) continue;
      if (value is List && value.isNotEmpty && (await server.get('workspaces/${change.wid}/tags/${value.first}'))?['purged'] != false) continue; // thẻ đã xóa
      final got = doc[field] ?? (field == 'folderId' ? '' : field == 'tagIds' ? const <Object?>[] : 0);
      if (jsonEncode(got) != jsonEncode(value)) return '${change.devices.single} đổi $field của $noteId thành $value, không máy nào khác đổi, mà máy chủ là $got';
    }

    for (final (collection, changes) in [('tags', tagAttrs), ('folders', folderAttrs), ('templates', templateAttrs), ('events', eventAttrs), ('tasks', taskAttrs)]) {
      for (final MapEntry(key: (recordId, field), value: change) in changes.entries) {
        if (change.devices.length != 1 || waiting.contains(recordId)) continue;
        final doc = await server.get('workspaces/${change.wid}/$collection/$recordId');
        if (doc == null || doc['purged'] == true) continue;
        if (doc[field] != change.value) return '${change.devices.single} đổi $field của $collection $recordId thành ${change.value}, không máy nào khác đổi, mà máy chủ là ${doc[field]}';
      }
    }

    // 1c. Đã xóa hẳn thì máy chủ xóa và không máy nào còn. Chỉ được có lại khi máy KHÁC cũng đã sửa nó (về thùng rác với chữ của máy kia).
    for (final MapEntry(key: noteId, value: wid) in purged.entries) {
      if (waiting.contains(noteId)) continue;
      final doc = await server.get('workspaces/$wid/notes/$noteId');
      final back = doc != null && doc['purged'] != true;
      if (back && (writers[noteId] ?? const <String>{}).any((w) => w != purger[noteId])) continue;
      if (back) return 'ghi chú $noteId đã xóa hẳn mà máy chủ vẫn còn, không máy nào khác sửa nó';
      for (final d in devices) {
        for (final s in [false, true]) {
          final db = d.view(s);
          if (db.workspaceId == wid && await db.notes.byId(noteId) != null) return 'ghi chú $noteId đã xóa hẳn mà ${d.name} vẫn còn';
        }
      }
    }

    // 1d. Sự kiện, việc đã xóa không bao giờ sống lại; không có màn gỡ xung đột cho chúng nên không được kẹt ở đó.
    for (final d in devices) {
      for (final s in [false, true]) {
        for (final o in await d.view(s).outbox.byStatus(OutboxStatus.conflict)) {
          if (o.entity == 'event' || o.entity == 'task') return '${d.name}: còn kẹt xung đột ${o.entity} ${o.kind.name} ${o.entityId}';
        }
      }
    }
    for (final MapEntry(key: recordId, value: gone) in deleted.entries) {
      if (waiting.contains(recordId)) continue;
      final doc = await server.get('workspaces/${gone.wid}/${gone.collection}/$recordId');
      if (doc != null && doc['purged'] != true) return '${gone.collection} $recordId đã xóa mà máy chủ vẫn còn';
      for (final d in devices) {
        for (final s in [false, true]) {
          final db = d.view(s);
          if (db.workspaceId != gone.wid) continue;
          final still = switch (gone.collection) {
            'events' => await db.events.byId(recordId) != null,
            'tasks' => await db.tasks.byId(recordId) != null,
            'templates' => (await db.templates.all()).any((t) => t.id == recordId),
            _ => (await db.folders.all()).any((f) => f.id == recordId),
          };
          if (still) return '${gone.collection} $recordId đã xóa mà ${d.name} vẫn còn';
        }
      }
    }

    final comment = await _checkComments();
    if (comment != null) return comment;

    // 2. Hàng đợi rỗng hoặc có lý do; 3. các máy giống nhau (trừ bản ghi còn chờ người dùng quyết).
    final held = <String>{};
    for (final d in devices) {
      for (final s in [false, true]) {
        // Chờ sau một thao tác bị từ chối hay xung đột của CÙNG bản ghi thì có lý do: phải giữ thứ tự.
        final stuck = <String>{};
        for (final status in [OutboxStatus.conflict, OutboxStatus.rejected]) {
          for (final o in await d.view(s).outbox.byStatus(status)) {
            // Sự kiện, việc không có màn gỡ xung đột (Q394): mạng lành thì không được còn mục nào.
            if (status == OutboxStatus.conflict && (o.entity == 'event' || o.entity == 'task')) return '${d.name}: ${o.entity} ${o.entityId} kẹt ở trạng thái xung đột (${o.kind.name})';
            stuck.add('${o.entity} ${o.entityId}');
            held.addAll(o.entityId.split('|'));
          }
        }
        for (final o in await d.view(s).outbox.byStatus(OutboxStatus.pending)) {
          // Bình luận đợi thao tác tạo ghi chú của nó (vì máy chủ từ chối bình luận của ghi chú chưa có).
          if (o.entity == 'comment' && stuck.contains('note ${(jsonDecode(o.payload) as Map)['noteId']}')) {
            held.add(o.entityId);
            continue;
          }
          if (!stuck.contains('${o.entity} ${o.entityId}')) return '${d.name}: còn thao tác chờ không lý do: ${o.entity} ${o.kind.name} ${o.entityId} ${o.lastError ?? ''}';
        }
      }
    }
    final heldNames = {
      for (final d in devices)
        for (final s in [false, true])
          for (final t in await d.view(s).tags.all())
            if (held.contains(t.id)) t.name.replaceFirst(RegExp(r' \(x\d+\)$'), ''),
    };
    Future<List<String>> visible(AppDatabase db) async => [for (final line in await shape(db, hidden: held, heldNames: heldNames)) if (!line.split(' ').any(held.contains)) line];
    for (final (x, y, s) in [(0, 1, false), (0, 1, true), (0, 2, true)]) {
      final left = await visible(devices[x].view(s)), right = await visible(devices[y].view(s));
      if (jsonEncode(left) != jsonEncode(right)) {
        final only = left.toSet().difference(right.toSet()), other = right.toSet().difference(left.toSet());
        return '${devices[x].name} và ${devices[y].name} khác nhau ở ${s ? 'không gian chung' : 'cá nhân'}:\n  chỉ ${devices[x].name}: ${only.take(4).join('\n    ')}\n  chỉ ${devices[y].name}: ${other.take(4).join('\n    ')}';
      }
    }
    return null;
  }
}

/// Chạy một kịch bản; trả null nếu đạt.
Future<String?> play(List<Step> steps, {List<String>? log, Backend? backend}) async {
  final world = World(backend);
  try {
    await world.start();
    for (final s in steps) {
      await world.run(s);
    }
    await world.settle();
    return await world.check();
  } catch (e, st) {
    return 'ném ${e.runtimeType}: $e\n${'$st'.split('\n').take(6).join('\n')}';
  } finally {
    log?.addAll(world.log);
    await world.close();
  }
}

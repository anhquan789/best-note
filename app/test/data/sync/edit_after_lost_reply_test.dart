import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_note_actions_repository.dart';
import 'package:best_note/data/drift/drift_note_documents_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/remote_gateway.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

/// Q370: máy chủ đã nhận nhưng máy không biết (mất phản hồi, tắt app giữa lượt). Sửa tiếp thì KHÔNG được gộp vào thao tác đã gửi: lần gửi lại
/// được coi là trùng và phần mới sẽ mất mà không ai hay.
class _Gateway implements RemoteGateway {
  _Gateway(this.real);
  final RemoteGateway real;

  /// Số lượt kế tiếp đứt TRƯỚC khi tới máy chủ.
  var dropBefore = 0;

  /// Chạy sau khi máy chủ đã nhận, trước khi "phản hồi về"; ném = mất phản hồi.
  Future<void> Function()? afterApply;

  @override
  Future<PushResult> push(OutboxOp op) async {
    if (dropBefore > 0) {
      dropBefore--;
      throw const RemoteUnavailable();
    }
    final r = await real.push(op);
    final hook = afterApply;
    afterApply = null;
    await hook?.call();
    return r;
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

void main() {
  late AppDatabase db;
  late InMemoryDocStore store;
  late _Gateway net;
  late DriftNoteDocumentsRepository notes;
  var seq = 0;

  setUp(() async {
    db = memoryDb();
    store = InMemoryDocStore();
    final real = FirestoreRemoteGateway(store: store, uid: 'u1');
    await real.ensurePersonalWorkspace('Nhà');
    net = _Gateway(real);
    final rec = OutboxRecorder(db, now: () => t0, newOpId: () => 'op${seq++}');
    notes = DriftNoteDocumentsRepository(db, now: () => t0, actorId: () => 'u1', newId: () => 'n${seq++}', outbox: rec);
  });

  Future<SyncReport> sync() async {
    await db.outbox.clearBackoff();
    return SyncEngine(db: db, gateway: net, now: () => t0, jitter: () => 0.5).syncOnce();
  }

  Future<NoteDocument> create(String text) => notes.create(NoteDocument(id: '', title: 'G', blocks: [DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: text)]));
  Future<void> edit(String id, String text) async {
    final d = await notes.load(id);
    await notes.save(d.copyWith(blocks: [d.blocks.single.copyWith(text: text)]));
  }

  Future<String> onServer(String id) async => '${((await store.get('workspaces/p_u1/notes/$id'))!['blocks']! as List).single['text']}';
  Future<String> onDevice(String id) async => (await db.notes.byId(id))!.doc.blocks.single.text;

  Future<void> expectBothSay(String id, String text) async {
    await sync();
    expect((await db.outbox.counts()).conflict, 0);
    expect(await onServer(id), text);
    expect(await onDevice(id), text);
  }

  test('mất phản hồi của lượt tạo rồi sửa tiếp: phần sửa vẫn lên máy chủ', () async {
    final n = await create('một');
    net.afterApply = () async => throw const RemoteUnavailable();
    await sync();
    await edit(n.id, 'một hai');
    await expectBothSay(n.id, 'một hai');
  });

  test('mất phản hồi của lượt sửa rồi sửa tiếp: phần sửa sau vẫn lên máy chủ', () async {
    final n = await create('một');
    await sync();
    await edit(n.id, 'hai');
    net.afterApply = () async => throw const RemoteUnavailable();
    await sync();
    await edit(n.id, 'hai ba');
    await expectBothSay(n.id, 'hai ba');
  });

  test('tắt app lúc đang gửi (chưa kịp ghi gì về lượt đó) rồi mở lại và sửa: phần sửa vẫn lên máy chủ', () async {
    final n = await create('một');
    net.afterApply = () async {
      db.opsInFlight.clear(); // mở lại app: không còn biết thao tác nào đang bay
      await edit(n.id, 'một hai');
      throw const RemoteUnavailable();
    };
    await sync();
    await expectBothSay(n.id, 'một hai');
  });

  test('tắt app lúc đang gửi ghi chú mới rồi bỏ nó đi: không coi như "chưa từng gửi"', () async {
    final n = await create('một');
    var neverSent = true;
    net.afterApply = () async {
      db.opsInFlight.clear();
      neverSent = await db.outbox.neverSent('note', n.id);
      throw const RemoteUnavailable();
    };
    await sync();
    expect(neverSent, isFalse);
  });

  test('mất phản hồi của lượt tạo rồi bỏ ghi chú: máy chủ cũng xóa, không hiện lại', () async {
    final n = await create('một');
    net.afterApply = () async => throw const RemoteUnavailable();
    await sync();
    await notes.discard(n.id);
    await sync();
    expect((await store.get('workspaces/p_u1/notes/${n.id}'))!['purged'], isTrue);
    expect((await db.outbox.counts()).pending, 0);
  });

  for (final received in [true, false]) {
    test('lượt đã gộp ba lần sửa bị đứt, máy chủ ${received ? 'đã' : 'chưa'} nhận: sửa tiếp không sinh xung đột', () async {
      final n = await create('một');
      await edit(n.id, 'hai');
      await edit(n.id, 'ba');
      if (received) {
        net.afterApply = () async => throw const RemoteUnavailable();
      } else {
        net.dropBefore = 1;
      }
      await sync();
      await edit(n.id, 'bốn');
      await edit(n.id, 'năm');
      await expectBothSay(n.id, 'năm');
      expect((await db.outbox.counts()).pending, 0);
    });
  }

  test('mất phản hồi hai lần liên tiếp, sửa xen giữa: vẫn đủ', () async {
    final n = await create('một');
    net.afterApply = () async => throw const RemoteUnavailable();
    await sync();
    await edit(n.id, 'hai');
    net.afterApply = () async => throw const RemoteUnavailable();
    await sync();
    await edit(n.id, 'ba');
    await expectBothSay(n.id, 'ba');
  });

  test('mất phản hồi rồi sửa và đưa vào thùng rác: máy chủ có chữ mới và đã vào thùng rác', () async {
    final n = await create('một');
    net.afterApply = () async => throw const RemoteUnavailable();
    await sync();
    await edit(n.id, 'hai');
    await DriftNoteActionsRepository(db, newId: () => 'k${seq++}', now: () => t0, actorId: () => 'u1', outbox: OutboxRecorder(db, now: () => t0, newOpId: () => 'op${seq++}')).trash(n.id);
    await sync();
    final doc = (await store.get('workspaces/p_u1/notes/${n.id}'))!;
    expect('${(doc['blocks']! as List).single['text']}', 'hai');
    expect(doc['trashedAt'], isNotNull);
    expect((await db.outbox.counts()).pending, 0);
  });

  test('thao tác tạo đã gửi thì không còn tính là "chưa gửi" (bộ chuyển dữ liệu dựa vào đó để gửi lệnh xóa)', () async {
    final n = await create('một');
    expect(await db.outbox.neverSent('note', n.id), isTrue);
    net.afterApply = () async => throw const RemoteUnavailable();
    await sync();
    expect(await db.outbox.neverSent('note', n.id), isFalse);
  });

  test('chưa gửi lần nào thì các lần sửa vẫn gộp thành một thao tác', () async {
    final n = await create('một');
    await edit(n.id, 'hai');
    await edit(n.id, 'ba');
    expect(await db.outbox.byStatus(OutboxStatus.pending), hasLength(1));
  });
}

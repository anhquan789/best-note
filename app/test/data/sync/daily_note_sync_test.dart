import 'package:best_note/data/daily/daily_note.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

import 'pull_engine_test.dart' show Device;

/// Q168: ghi chú hằng ngày đi qua outbox và đồng bộ như `notes` (không thêm bộ sưu tập Rules): hai máy thấy cùng một ghi chú cho một ngày.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late InMemoryDocStore store;
  setUp(() => store = InMemoryDocStore());
  final day = DateTime(2026, 12, 21);
  final id = dailyNoteId(day);

  var seq = 0;
  String bid(String p) => '$p-${seq++}';

  Future<void> createOn(Device d, String text) => d.notes.create(dailyDocument(id: id, title: 'Ghi chú hằng ngày', text: text, newBlockId: () => bid(d.name)));

  Future<String> textOf(Device d) async => dailyNoteText((await d.db.notes.byId(id))!.doc);

  test('máy A tạo và gõ, máy B kéo về: cùng mã, cùng chữ; B sửa, A kéo về thấy bản sửa', () async {
    final a = Device('A', store), b = Device('B', store);
    await createOn(a, 'Mục tiêu\n- chốt báo giá');
    final r = await a.sync();
    expect(r.rejected, 0);
    await b.pull.pull();
    expect(await textOf(b), 'Mục tiêu\n- chốt báo giá');

    final cur = (await b.db.notes.byId(id))!.doc;
    await b.notes.save(cur.copyWith(blocks: dailyDocument(id: id, title: cur.title, text: 'Mục tiêu\n- chốt báo giá\n- gọi Kuma', newBlockId: () => bid('B-new')).blocks));
    expect((await b.sync()).rejected, 0);
    await a.pull.pull();
    expect(await textOf(a), 'Mục tiêu\n- chốt báo giá\n- gọi Kuma');
    expect((await a.db.notes.byId(id))!.doc.revision, (await b.db.notes.byId(id))!.doc.revision);
  });

  test('mỗi ngày một ghi chú riêng: hai ngày khác nhau không đè nhau', () async {
    final a = Device('A', store), b = Device('B', store);
    await createOn(a, 'Ngày 21');
    await a.notes.create(dailyDocument(id: dailyNoteId(DateTime(2026, 12, 22)), title: 't', text: 'Ngày 22', newBlockId: () => bid('A-b22')));
    await a.sync();
    await b.pull.pull();
    expect(dailyNoteText((await b.db.notes.byId('daily-2026-12-21'))!.doc), 'Ngày 21');
    expect(dailyNoteText((await b.db.notes.byId('daily-2026-12-22'))!.doc), 'Ngày 22');
  });

  test('hai máy cùng tạo ghi chú của một ngày khi ngoại tuyến: vào hàng xung đột (không mất chữ, không bị từ chối); giữ bản của mình thì hai máy hội tụ', () async {
    final a = Device('A', store), b = Device('B', store);
    await createOn(a, 'Chữ của A');
    await createOn(b, 'Chữ của B');
    expect((await a.sync()).rejected, 0);
    final rb = await b.sync();
    expect(rb.rejected, 0, reason: 'không bị từ chối');
    expect(rb.conflicts + rb.autoMerged, 1, reason: 'cùng mã nên là một xung đột của ghi chú, xử lý như mọi ghi chú');
    final ops = await b.db.outbox.byStatus(OutboxStatus.conflict);
    if (ops.isNotEmpty) {
      expect(await textOf(b), 'Chữ của B', reason: 'chữ đang soạn ở máy B chưa bị mất trước khi người dùng chọn');
      await b.conflicts.keepMine(ops.single.opId);
      expect((await b.sync()).rejected, 0);
    } else {
      expect(await textOf(b), allOf(contains('Chữ của A'), contains('Chữ của B')), reason: 'tự gộp: giữ cả hai');
      expect((await b.sync()).rejected, 0);
    }
    await a.pull.pull();
    expect(await textOf(a), await textOf(b), reason: 'hai máy hội tụ về cùng một nội dung');
    expect(await textOf(a), contains('Chữ của B'));
  });
}

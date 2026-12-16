@Tags(['emulator'])
library;

import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_doc_store.dart';
import 'pull_engine_test.dart' show Device, titles;

/// Hai `AppDatabase` + Firestore Emulator hội tụ qua đẩy (cổng) và kéo (con trỏ phân trang).
void main() {
  final skip = emulatorSkipReason;
  var n = 0;
  String uid() => 'pull${DateTime.now().microsecondsSinceEpoch}_${n++}';

  test('hai máy: A tạo, B kéo (trang nhỏ), B sửa và xóa, A kéo: cùng nội dung', () async {
    final store = EmulatorDocStore();
    final u = uid();
    final a = Device('A', store, uid: u, pageSize: 2), b = Device('B', store, uid: u, pageSize: 2);
    final f = await a.folders.create('Dự án', 1);
    final n1 = await a.create('Một', folderId: f.id);
    await a.create('Hai');
    await a.create('Ba');
    await a.sync();
    final r = await b.pull.pull();
    expect(r.applied, 4);
    expect(r.pages, greaterThanOrEqualTo(3), reason: 'phân trang 2 tài liệu mỗi trang');
    expect(await titles(b.db), ['Ba', 'Hai', 'Một']);
    await b.notes.save((await b.notes.load(n1.id)).copyWith(title: 'Một (B sửa)'));
    await b.sync();
    await a.pull.pull();
    expect(await titles(a.db), ['Ba', 'Hai', 'Một (B sửa)']);
    expect((await a.db.notes.byId(n1.id))!.doc.revision, (await b.db.notes.byId(n1.id))!.doc.revision);
    await b.actions.trash(n1.id);
    await b.trash.purge(n1.id);
    await b.sync();
    final r2 = await a.pull.pull();
    expect(r2.removed, 1);
    expect(await titles(a.db), ['Ba', 'Hai']);
  }, skip: skip);

  test('hai máy sửa cùng ghi chú khi ngoại tuyến: máy đẩy sau gặp xung đột thật trên Emulator', () async {
    final store = EmulatorDocStore();
    final u = uid();
    final a = Device('A', store, uid: u), b = Device('B', store, uid: u);
    final n1 = await a.create('Gốc');
    await a.sync();
    await b.pull.pull();
    await a.notes.save((await a.notes.load(n1.id)).copyWith(title: 'A'));
    await a.sync();
    await b.notes.save((await b.notes.load(n1.id)).copyWith(title: 'B'));
    final r = await b.sync();
    expect(r.conflicts + r.autoMerged, 1);
  }, skip: skip);

  test('con trỏ đọc lại đúng từ Emulator (micro giây) và kéo lần hai không đọc lại gì', () async {
    final store = EmulatorDocStore();
    final u = uid();
    final a = Device('A', store, uid: u), b = Device('B', store, uid: u);
    await a.create('Một');
    await a.sync();
    await b.pull.pull();
    final r = await b.pull.pull();
    expect((r.applied, r.pages), (0, 0));
  }, skip: skip);

}

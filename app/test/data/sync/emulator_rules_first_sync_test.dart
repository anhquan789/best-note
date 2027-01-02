@Tags(['emulator'])
library;

import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_doc_store.dart';
import 'pull_engine_test.dart' show Device;

/// Lượt đồng bộ ĐẦU TIÊN của người dùng mới, với Rules THẬT (Emulator áp dụng Rules vì gửi thẻ đăng nhập của người đó, không dùng "Bearer owner").
/// Các test Emulator khác bỏ qua Rules nên không bắt được lỗi `DocPermissionDenied` ở lần đăng nhập đầu trên Firebase thật.
void main() {
  final skip = emulatorSkipReason;
  var n = 0;
  String uid() => 'first${DateTime.now().microsecondsSinceEpoch}_${n++}';

  test('ensurePersonalWorkspace từ trạng thái RỖNG với Rules thật: tạo được, lần hai không làm gì', () async {
    final u = uid();
    final gw = FirestoreRemoteGateway(store: EmulatorDocStore(asUid: u), uid: u);
    expect(await gw.ensurePersonalWorkspace('Không gian của tôi'), true);
    expect(await gw.ensurePersonalWorkspace('Không gian của tôi'), false);
  }, skip: skip);

  test('tên dài toàn emoji/chữ Hán ngoài BMP (Q167): app cắt theo đơn vị UTF-16 nên Rules thật nhận', () async {
    for (final unit in ['😀', '𠮷', 'あ', 'ệ']) {
      final u = uid();
      final gw = FirestoreRemoteGateway(store: EmulatorDocStore(asUid: u), uid: u);
      expect(await gw.ensurePersonalWorkspace(unit * 120), true, reason: unit);
    }
  }, skip: skip);

  test('hành trình lần đầu với Rules thật: chuẩn bị không gian, đẩy ghi chú + việc, máy thứ hai kéo về đủ', () async {
    final u = uid();
    final store = EmulatorDocStore(asUid: u);
    await FirestoreRemoteGateway(store: store, uid: u).ensurePersonalWorkspace('Nhà');
    final a = Device('A', store, uid: u), b = Device('B', store, uid: u);
    final note = await a.create('Ghi chú đầu tiên', text: 'Nội dung');
    await a.tasks.create(DayTask.dated(id: 'k1', title: 'Việc đầu', dueDate: DateTime.utc(2026, 12, 21)));
    final r = await a.sync();
    expect(r.rejected, 0, reason: 'Rules không được từ chối thao tác nào của lượt đầu');
    expect(r.stoppedOffline, false);
    expect((await a.db.outbox.counts()).pending, 0);
    await b.pull.pull();
    expect((await b.db.notes.byId(note.id))!.doc.title, 'Ghi chú đầu tiên');
    expect((await b.db.tasks.byId('k1'))!.title, 'Việc đầu');
  }, skip: skip);

  test('máy mới đăng nhập: chuẩn bị không gian rồi kéo về trên dữ liệu rỗng thật, không ném lỗi quyền', () async {
    final u = uid();
    final store = EmulatorDocStore(asUid: u);
    await FirestoreRemoteGateway(store: store, uid: u).ensurePersonalWorkspace('Nhà');
    final b = Device('B', store, uid: u);
    await b.pull.pull(); // mọi bộ sưu tập đều rỗng
    expect(await b.db.notes.listActive(), isEmpty);
  }, skip: skip);

  test('thư mục, thùng rác, khôi phục, xóa thư mục kèm ghi chú: máy thứ hai thấy đúng, không thao tác nào bị Rules từ chối', () async {
    final u = uid();
    final store = EmulatorDocStore(asUid: u);
    await FirestoreRemoteGateway(store: store, uid: u).ensurePersonalWorkspace('Nhà');
    final a = Device('A', store, uid: u), b = Device('B', store, uid: u);
    final folder = await a.folders.create('Dự án', 1);
    final n1 = await a.create('Trong thư mục', folderId: folder.id);
    final n2 = await a.create('Sẽ bỏ');
    var r = await a.sync();
    expect((r.rejected, r.stoppedOffline), (0, false));
    await b.pull.pull();
    expect((await b.db.notes.byId(n1.id))!.doc.folderId, folder.id);
    await a.actions.trash(n2.id);
    await a.sync();
    await b.pull.pull();
    expect((await b.db.notes.byId(n2.id))!.isTrashed, true);
    await a.trash.restore(n2.id);
    await a.folders.delete(folder.id, notesToTrash: true);
    r = await a.sync();
    expect((r.rejected, r.stoppedOffline), (0, false));
    await b.pull.pull();
    expect((await b.db.notes.byId(n2.id))!.isTrashed, false);
    expect((await b.db.notes.byId(n1.id))!.isTrashed, true);
    expect(await b.db.folders.all(), isEmpty);
  }, skip: skip);
}

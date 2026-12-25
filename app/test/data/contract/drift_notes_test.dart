import 'package:best_note/core/utils/note_time.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/drift/drift_notes_repository.dart';
import 'package:best_note/data/models/member.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

void main() {
  final now = DateTime.utc(2026, 11, 20, 8); // 15:00 thứ Sáu giờ Việt Nam
  late dynamic db;
  late DriftNotesRepository repo;
  setUp(() async {
    db = memoryDb();
    repo = DriftNotesRepository(db, now: () => now, timeZone: () => 'Asia/Ho_Chi_Minh');
    await db.members.upsert(const Member(id: 'u1', name: 'Quân Phạm', initial: 'Q', colorIndex: 2, role: WorkspaceRole.owner));
  });

  test('rỗng khi chưa có ghi chú', () async {
    expect((await repo.loadNotes()).notes, isEmpty);
  });

  test('chỉ lấy ghi chú còn hoạt động, ghim trước rồi mới sửa gần nhất', () async {
    await db.notes.insert(note('cu', updatedAt: DateTime.utc(2026, 11, 1)));
    await db.notes.insert(note('moi', updatedAt: DateTime.utc(2026, 11, 19)));
    await db.notes.insert(note('ghim', pinned: true, updatedAt: DateTime.utc(2026, 10, 1)));
    await db.notes.insert(note('rac'));
    await db.notes.softDelete('rac', by: 'u1', at: now);
    expect((await repo.loadNotes()).notes.map((n) => n.id), ['ghim', 'moi', 'cu']);
  });

  test('ánh xạ trường: tiêu đề, thư mục, thẻ, màu, ghim, thời gian tương đối', () async {
    await db.folders.insert(folder('f1'));
    await db.tags.insert(tag('t1', 'kế-hoạch'));
    await db.notes.insert(note('n1', title: 'Họp', folderId: 'f1', tagIds: ['t1'], colorIndex: 4, pinned: true, updatedAt: DateTime.utc(2026, 11, 19, 3)));
    final n = (await repo.loadNotes()).notes.single;
    expect(n.title, 'Họp');
    expect(n.folderId, 'f1');
    expect(n.tagIds, ['t1']);
    expect(n.colorIndex, 4);
    expect(n.pinned, isTrue);
    expect(n.time, NoteTime.none, reason: 'nhãn tính lúc vẽ, không lưu sẵn trong dữ liệu (Q248)');
    expect(n.timeAt(now, 'Asia/Ho_Chi_Minh'), const NoteTime(NoteTimeKind.yesterday));
    expect(n.collab, 0, reason: 'hiện diện cộng tác chỉ có khi online (A3/M1)');
  });

  test('xem trước: ghép các khối có chữ, bỏ khối rỗng, cắt ở 140 ký tự kèm …', () async {
    await db.notes.insert(note('n1', blocks: const [
      DocBlock(id: 'a', kind: DocBlockKind.heading, text: 'Mục tiêu'),
      DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: '   '),
      DocBlock(id: 'c', kind: DocBlockKind.paragraph, text: 'Ra bản beta.'),
    ]));
    await db.notes.insert(note('n2', blocks: [DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'x' * 300)]));
    await db.notes.insert(note('n3', blocks: const []));
    final byId = {for (final n in (await repo.loadNotes()).notes) n.id: n};
    expect(byId['n1']!.preview, 'Mục tiêu Ra bản beta.');
    expect(byId['n2']!.preview, '${'x' * 140}…');
    expect(byId['n3']!.preview, '');
  });

  test('tác giả lấy từ thành viên (tên, chữ cái, màu); tác giả không còn thì có giá trị dự phòng, không sập', () async {
    await db.notes.insert(note('n1')); // authorId u1
    final other = note('n2');
    await db.notes.insert(other.copyWith(doc: other.doc));
    await db.raw("update notes set author_id = 'da-roi' where id = 'n2'");
    final byId = {for (final n in (await repo.loadNotes()).notes) n.id: n};
    expect(byId['n1']!.by.name, 'Quân Phạm');
    expect(byId['n1']!.by.short, 'Q');
    expect(byId['n1']!.by.colorIndex, 2);
    expect(byId['n2']!.by.isFormer, isTrue, reason: 'tác giả đã rời là giá trị có kiểu; chữ theo ngôn ngữ lúc hiển thị');
    expect(byId['n2']!.by.short, '?');
  });
}

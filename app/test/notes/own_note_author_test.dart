import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/drift/drift_notes_repository.dart';
import 'package:best_note/data/models/member.dart';
import 'package:best_note/data/models/note.dart' show NoteUser;
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/l10n/app_localizations_en.dart';
import 'package:best_note/l10n/app_localizations_ja.dart';
import 'package:best_note/l10n/app_localizations_vi.dart';
import 'package:best_note/l10n/note_text_l10n.dart';
import 'package:flutter_test/flutter_test.dart';

import '../data/db/db_helper.dart';

NoteRecord _by(String id, String author) => NoteRecord(doc: NoteDocument(id: id, title: 'Ghi chú $id', blocks: const []), updatedAt: t0, authorId: author);

/// Q379 tìm ra: ghi chú của CHÍNH người dùng hiện "Thành viên cũ" và ảnh "?" ở danh sách (cả bản dùng thử một người), vì tác giả
/// lấy từ bảng thành viên mà chính mình chỉ được thêm vào khi mở màn Thành viên/Hồ sơ.
void main() {
  test('ghi chú của mình mà bảng thành viên chưa có mình: là "bạn", không phải thành viên cũ', () async {
    final db = memoryDb();
    await db.notes.upsert(_by('mine', 'local'));
    await db.notes.upsert(_by('theirs', 'someone-else'));
    final byId = {for (final n in (await DriftNotesRepository(db, meId: 'local').loadNotes()).notes) n.id: n.by};
    expect(byId['mine']!.isMe, isTrue);
    expect(byId['mine']!.isFormer, isFalse);
    expect(byId['theirs']!.isFormer, isTrue, reason: 'tác giả khác không có trong bảng vẫn là thành viên cũ');
    expect(byId['theirs']!.isMe, isFalse);
  });

  test('mình đã có dòng thành viên nhưng chưa đặt tên: vẫn là "bạn", không hiện tên trống', () async {
    final db = memoryDb();
    await db.members.upsert(const Member(id: 'local', name: '', initial: '?', colorIndex: 0, role: WorkspaceRole.owner));
    await db.notes.upsert(_by('mine', 'local'));
    final by = (await DriftNotesRepository(db, meId: 'local').loadNotes()).notes.single.by;
    expect(by.isMe, isTrue);
  });

  test('mình đã đặt tên: hiện tên đó', () async {
    final db = memoryDb();
    await db.members.upsert(const Member(id: 'local', name: 'Lan Anh', initial: 'L', colorIndex: 2, role: WorkspaceRole.owner));
    await db.notes.upsert(_by('mine', 'local'));
    final by = (await DriftNotesRepository(db, meId: 'local').loadNotes()).notes.single.by;
    expect(by.isMe, isFalse);
    expect(by.name, 'Lan Anh');
  });

  test('chữ hiện ra theo ngôn ngữ: "Bạn"/"You"/"あなた" và chữ cái đầu của nó', () {
    const by = NoteUser.me();
    expect(AppLocalizationsVi().noteAuthorName(by), AppLocalizationsVi().commentsMe);
    expect(AppLocalizationsEn().noteAuthorName(by), 'You');
    expect(AppLocalizationsJa().noteAuthorName(by), AppLocalizationsJa().commentsMe);
    expect(AppLocalizationsEn().noteAuthorInitial(by), 'Y');
    for (final l in [AppLocalizationsVi(), AppLocalizationsEn(), AppLocalizationsJa()]) {
      expect(l.noteAuthorName(by), isNot(l.commentsUnknownAuthor));
      expect(l.noteAuthorInitial(by), isNot('?'));
    }
  });
}

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/drift/drift_notes_repository.dart';
import 'package:best_note/data/models/member.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/l10n/app_localizations_en.dart';
import 'package:best_note/l10n/app_localizations_ja.dart';
import 'package:best_note/l10n/app_localizations_vi.dart';
import 'package:best_note/l10n/note_text_l10n.dart';
import 'package:flutter_test/flutter_test.dart';

import '../data/db/db_helper.dart';

NoteRecord _by(String id, String author) => NoteRecord(doc: NoteDocument(id: id, title: 'Ghi chú $id', blocks: const []), updatedAt: t0, authorId: author);

Member _m(String id, String name) => Member(id: id, name: name, initial: name.isEmpty ? '?' : name[0], colorIndex: 1, role: WorkspaceRole.editor);

/// Q382 tìm ra: ở không gian chung, ghi chú của người KHÁC (đang là thành viên) hiện "Thành viên cũ" trong danh sách, vì tác giả chỉ tra ở
/// bảng thành viên trên máy mà bảng đó không có thành viên của không gian chung (họ nằm trên máy chủ).
void main() {
  Future<Map<String, dynamic>> by(Future<List<Member>> Function()? peers, {String me = 'a'}) async {
    final db = memoryDb();
    for (final n in [_by('nb', 'b'), _by('nc', 'c'), _by('nd', 'd'), _by('na', 'a')]) {
      await db.notes.upsert(n);
    }
    final notes = (await DriftNotesRepository(db, meId: me, peers: peers).loadNotes()).notes;
    return {for (final n in notes) n.id: n.by};
  }

  test('thành viên của không gian chung hiện tên của họ, không phải "Thành viên cũ"', () async {
    final r = await by(() async => [_m('a', ''), _m('b', 'Binh Tran'), _m('c', '')]);
    expect(r['nb'].isFormer, isFalse);
    expect(r['nb'].name, 'Binh Tran');
    expect(r['nc'].isFormer, isFalse, reason: 'thành viên chưa đặt tên vẫn là thành viên');
    expect(r['nd'].isFormer, isTrue, reason: 'người không còn trong danh sách mới là thành viên cũ');
    expect(r['na'].isMe, isTrue);
  });

  test('thành viên chưa đặt tên hiện "Chưa đặt tên" như màn Thành viên, theo ngôn ngữ', () async {
    final c = (await by(() async => [_m('c', '')]))['nc'] as dynamic;
    for (final l in [AppLocalizationsVi(), AppLocalizationsEn(), AppLocalizationsJa()]) {
      expect(l.noteAuthorName(c), l.membersPageNoName);
      expect(l.noteAuthorName(c), isNot(l.commentsUnknownAuthor));
      expect(l.noteAuthorName(c), isNotEmpty);
    }
  });

  test('không đọc được danh sách thành viên (mất mạng): danh sách ghi chú vẫn mở, không báo lỗi', () async {
    final r = await by(() async => throw Exception('offline'));
    expect(r.keys, hasLength(4));
    expect(r['na'].isMe, isTrue);
  });
}

import 'dart:ui' show Locale;

import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/models/note.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/models/stored_texts.dart';
import 'package:best_note/data/notes/attachment_policy.dart';
import 'package:best_note/data/notes/note_actions.dart';
import 'package:best_note/data/notes/note_views.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/l10n/note_text_l10n.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q65: chuỗi LƯU vào dữ liệu chốt theo ngôn ngữ lúc tạo (lấy từ ARB), không còn tiếng Việt cứng ở tầng dữ liệu.
void main() {
  final vi = lookupAppLocalizations(const Locale('vi')), en = lookupAppLocalizations(const Locale('en')), ja = lookupAppLocalizations(const Locale('ja'));
  final tvi = StoredTexts.of(vi), ten = StoredTexts.of(en), tja = StoredTexts.of(ja);

  NoteRecord rec(String title) => NoteRecord(doc: NoteDocument(id: 'n1', title: title, folderId: '', revision: 1, blocks: const []), updatedAt: DateTime.utc(2026, 12, 1), authorId: 'u');
  String copy(String title, StoredTexts t) => duplicateNote(rec(title), newId: () => 'x', now: DateTime.utc(2026, 12, 2), actorId: 'u', texts: t).doc.title;

  test('bộ chữ lưu theo ngôn ngữ', () {
    expect((tvi.copyWord, ten.copyWord, tja.copyWord), ('bản sao', 'copy', 'コピー'));
    expect((tvi.fileFallback, ten.fileFallback, tja.fileFallback), ('tệp', 'file', 'ファイル'));
    expect((tvi.smartFolderFallback, ten.smartFolderFallback, tja.smartFolderFallback), ('Thư mục thông minh', 'Smart folder', 'スマートフォルダ'));
    expect(tvi.teamTemplateDescription, 'Mẫu của team.');
    expect(ten.teamTemplateDescription, isNot(tvi.teamTemplateDescription));
    expect(tja.teamTemplateDescription, isNot(tvi.teamTemplateDescription));
    expect(StoredTexts.vi.copyWord, 'bản sao');
  });

  test('nhân đôi ghi chú: hậu tố theo ngôn ngữ lúc tạo, đếm tiếp trong cùng ngôn ngữ', () {
    expect(copy('Plan', ten), 'Plan (copy)');
    expect(copy('Plan (copy)', ten), 'Plan (copy 2)');
    expect(copy('Plan (copy 2)', ten), 'Plan (copy 3)');
    expect(copy('', ten), '(copy)');
    expect(copy('計画', tja), '計画 (コピー)');
    expect(copy('計画 (コピー)', tja), '計画 (コピー 2)');
    expect(copy('Họp', tvi), 'Họp (bản sao)');
    expect(copy('Plan (bản sao)', ten), 'Plan (bản sao) (copy)', reason: 'đổi ngôn ngữ không sửa dữ liệu đã lưu; hậu tố ngôn ngữ khác coi như một phần tên');
  });

  test('tên tệp dự phòng và tên thư mục thông minh dự phòng theo ngôn ngữ', () {
    expect(sanitizeFileName('', fallback: ten.fileFallback), 'file');
    expect(sanitizeFileName('...', fallback: tja.fileFallback), 'ファイル');
    expect(sanitizeFileName('', fallback: tvi.fileFallback), 'tệp');
    expect(smartFolderName('  ', fallback: ten.smartFolderFallback), 'Smart folder');
    expect(smartFolderName(' Khách  hàng ', fallback: ten.smartFolderFallback), 'Khách hàng');
  });

  test('tác giả đã rời là giá trị có kiểu, đổi chữ theo ngôn ngữ lúc hiển thị', () {
    const former = NoteUser.former();
    expect(former.isFormer, isTrue);
    expect(const NoteUser('Quân Phạm', 'Q', 0).isFormer, isFalse);
    expect((vi.noteAuthorName(former), en.noteAuthorName(former), ja.noteAuthorName(former)), ('Thành viên cũ', 'Former member', '元メンバー'));
    expect(en.noteAuthorName(const NoteUser('Linh Trần', 'L', 3)), 'Trần');
  });
}

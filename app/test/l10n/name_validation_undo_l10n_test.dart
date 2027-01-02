import 'dart:io';
import 'dart:ui' show Locale;

import 'package:best_note/data/providers/folders_providers.dart';
import 'package:best_note/data/providers/tags_providers.dart';
import 'package:best_note/data/providers/templates_providers.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/l10n/error_l10n.dart';
import 'package:best_note/l10n/note_text_l10n.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q61 lát 7: lời nhắc kiểm tên thẻ/thư mục/mẫu và nhãn "còn N ngày" lấy chữ từ ARB.
void main() {
  final vi = lookupAppLocalizations(const Locale('vi')), en = lookupAppLocalizations(const Locale('en')), ja = lookupAppLocalizations(const Locale('ja'));

  test('tên thẻ: rỗng, quá dài, trùng đều dịch được', () {
    final empty = validateTagName('  ', const [])!;
    expect(empty, 'Hãy nhập tên thẻ');
    expect(en.errMsg(empty), en.errTagNameEmpty);
    expect(ja.errMsg(empty), ja.errTagNameEmpty);
    expect(en.errMsg(empty), isNot(empty));
    final long = validateTagName('a' * (maxTagName + 2), const [])!;
    expect(en.errMsg(long), en.wsfNameTooLong(maxTagName, 2));
    expect(ja.errMsg(long), ja.wsfNameTooLong(maxTagName, 2));
  });

  test('mọi thông báo "đã có"/"hãy nhập" của thẻ, thư mục, mẫu có bản en/ja khác vi', () {
    final msgs = <String>[
      validateFolderName('', const [])!,
      validateTemplateName('', const [])!,
      vi.errFolderNameTaken,
      vi.errTemplateNameTaken,
      vi.errTagTaken,
    ];
    expect(msgs, ['Hãy nhập tên thư mục', 'Hãy nhập tên mẫu', 'Đã có thư mục tên này', 'Đã có mẫu tên này', 'Đã có thẻ này']);
    for (final m in msgs) {
      expect(vi.errMsg(m), m);
      expect(en.errMsg(m), isNot(m), reason: m);
      expect(ja.errMsg(m), isNot(m), reason: m);
    }
    expect(en.errMsg(validateFolderName('a' * (maxFolderName + 1), const [])!), en.wsfNameTooLong(maxFolderName, 1));
    expect(ja.errMsg(validateTemplateName('a' * (maxTemplateName + 3), const [])!), ja.wsfNameTooLong(maxTemplateName, 3));
  });

  test('"còn N ngày/giờ/phút" theo ngôn ngữ, số nhiều đúng ở en', () {
    String all(AppLocalizations l) => [
          l.undoRemainingText(const Duration(days: 6, hours: 23)),
          l.undoRemainingText(const Duration(days: 1)),
          l.undoRemainingText(const Duration(hours: 5, minutes: 30)),
          l.undoRemainingText(const Duration(minutes: 1)),
          l.undoRemainingText(const Duration(minutes: 12)),
          l.undoRemainingText(const Duration(seconds: 30)),
        ].join('|');
    expect(all(vi), 'còn 6 ngày|còn 1 ngày|còn 5 giờ|còn 1 phút|còn 12 phút|sắp hết hạn');
    expect(all(en), '6 days left|1 day left|5 hours left|1 minute left|12 minutes left|expiring soon');
    expect(all(ja), '残り6日|残り1日|残り5時間|残り1分|残り12分|まもなく期限切れ');
  });

  test('các tệp không còn chuỗi có dấu ngoài chú thích', () {
    final diacritic = RegExp(r'[\x27\x22][^\x27\x22\n]*[àáảãạăắằẳẵặâấầẩẫậèéẻẽẹêếềểễệìíỉĩịòóỏõọôốồổỗộơớờởỡợùúủũụưứừửữựỳýỷỹỵđ][^\x27\x22\n]*[\x27\x22]', caseSensitive: false);
    for (final p in ['lib/data/providers/tags_providers.dart', 'lib/data/providers/folders_providers.dart', 'lib/data/providers/templates_providers.dart', 'lib/data/workspace/danger_policy.dart']) {
      final code = [for (final l in File(p).readAsLinesSync()) if (!l.trimLeft().startsWith('//')) l.replaceAll(RegExp(r'//.*'), '')].join('\n');
      expect(diacritic.hasMatch(code), isFalse, reason: p);
    }
  });
}

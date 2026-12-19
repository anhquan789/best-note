import 'dart:io';
import 'dart:ui' show Locale;

import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/l10n/formats.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q64: ngày, giờ, số, dung lượng hiển thị theo `intl` và ngôn ngữ ứng dụng; không ghép tay ở `features/**`.
/// Mẫu ghép tay bị cấm: ngày/tháng nối bằng "/", giờ/phút đệm 0 bằng padLeft, số thập phân bằng toStringAsFixed.
final _banned = <(String, RegExp)>[
  ('ngày/tháng ghép tay', RegExp(r'\$\{[\w.!]+\.day\}\s*/\s*\$\{[\w.!]+\.month\}|\$\{[\w.!]+\.month\}\s*/\s*\$\{[\w.!]+\.day\}')),
  ('giờ/phút đệm 0 bằng padLeft', RegExp(r'\.(?:hour|minute)\.toString\(\)\.padLeft|~/ 60\)\.toString\(\)\.padLeft|\btwo\((?:\w+\.)?(?:hour|minute|day|month)\)')),
  ('số thập phân bằng toStringAsFixed', RegExp(r'toStringAsFixed')),
];

List<String> _violations(String src) => [
      for (final l in src.split('\n'))
        if (!l.trimLeft().startsWith('//'))
          for (final (name, re) in _banned)
            if (re.hasMatch(l)) '$name: ${l.trim()}',
    ];

void main() {
  setUpAll(initFormats);
  const vi = Locale('vi'), en = Locale('en'), ja = Locale('ja');
  final d = DateTime(2026, 12, 5, 9, 5);

  test('bộ dò: dương (bắt mẫu ghép tay) và âm (không bắt mã đúng)', () {
    expect(_violations(r"final s = '${d.day}/${d.month}';"), hasLength(1));
    expect(_violations(r"final s = '${a.month}/${a.day}/${a.year}';"), hasLength(1));
    expect(_violations("final s = h.toString().padLeft(2, '0') + w.hour.toString().padLeft(2, '0');"), hasLength(1));
    expect(_violations("final s = v.toStringAsFixed(1);"), hasLength(1));
    expect(_violations("final s = formatMonthDay(l.localeName, d);\nfinal t = (s % 60).toString();"), isEmpty);
    expect(_violations("// '\${d.day}/\${d.month}' trong chú thích"), isEmpty);
  });

  test('giờ: 24 giờ HH:mm ở cả ba ngôn ngữ', () {
    for (final l in ['vi', 'en', 'ja']) {
      expect(formatClock(l, 9, 5), '09:05', reason: l);
      expect(formatClock(l, 23, 59), '23:59', reason: l);
    }
  });

  test('ngày/tháng: vi ngày trước, en và ja tháng trước', () {
    expect((formatMonthDay('vi', d), formatMonthDay('en', d), formatMonthDay('ja', d)), ('5/12', '12/5', '12/5'));
  });

  test('ngày đầy đủ dạng số theo intl: vi d/M/y, en M/d/y, ja y/M/d', () {
    expect((formatNumericDate('vi', d), formatNumericDate('en', d), formatNumericDate('ja', d)), ('5/12/2026', '12/5/2026', '2026/12/5'));
  });

  test('số thập phân: dấu phẩy ở vi, dấu chấm ở en/ja; bỏ số 0 thừa', () {
    expect((formatDecimal('vi', 4.5), formatDecimal('en', 4.5), formatDecimal('ja', 4.5)), ('4,5', '4.5', '4.5'));
    expect((formatDecimal('vi', 0.72, digits: 2), formatDecimal('en', 0.72, digits: 2)), ('0,72', '0.72'));
    expect(formatDecimal('vi', 20, digits: 2), '20');
    expect(formatDecimal('en', 1234.5), '1,234.5');
  });

  test('dung lượng tệp theo ngôn ngữ', () {
    expect((formatByteSize('vi', 512), formatByteSize('en', 512)), ('512 B', '512 B'));
    expect((formatByteSize('vi', 1536), formatByteSize('en', 1536), formatByteSize('ja', 1536)), ('1,5 KB', '1.5 KB', '1.5 KB'));
    expect(formatByteSize('en', 3 * 1024 * 1024), '3.0 MB');
  });

  test('ngôn ngữ lạ rơi về vi, không sập', () {
    expect(formatMonthDay('fr', d), formatMonthDay('vi', d));
  });

  test('chữ nhật/Locale: formatDate cũ vẫn dùng được', () {
    expect(formatDate(vi, d), isNotEmpty);
    expect(formatDate(en, d), contains('2026'));
    expect(formatDate(ja, d), contains('2026'));
    expect(AppLocalizations.supportedLocales.map((l) => l.languageCode), containsAll(['vi', 'en', 'ja']));
  });

  test('features/** và core/widgets/** không còn ghép tay ngày giờ số', () {
    final bad = <String>[];
    for (final dir in ['lib/features', 'lib/core/widgets']) {
      for (final f in Directory(dir).listSync(recursive: true)) {
        if (f is! File || !f.path.endsWith('.dart')) continue;
        for (final v in _violations(f.readAsStringSync())) {
          bad.add('${f.path}: $v');
        }
      }
    }
    expect(bad, isEmpty, reason: bad.join('\n'));
  });
}

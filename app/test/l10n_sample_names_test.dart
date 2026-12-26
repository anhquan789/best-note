import 'dart:convert';
import 'dart:io';

import 'package:best_note/data/models/builtin_templates.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';

/// Q242: tên mẫu của bản thiết kế không được lọt vào câu người dùng thật thấy (ARB ba ngôn ngữ).
final _sampleNames = RegExp(r'Hoa Mai|Quân|\bQuan\b|\bLinh\b|田中|佐藤|Phòng Sen|Lotus Room|蓮の間');

/// Khóa được giữ tên mẫu, kèm lý do. Khóa không còn chứa tên mẫu thì phải bỏ khỏi đây (test dưới kiểm).
const _allowed = <String, String>{
  'wsfNameHint': 'gợi ý mờ trong ô nhập tên không gian',
  'settingsTextPreviewBody': 'đoạn xem trước cỡ chữ',
  'settingsTextPreviewTask': 'đoạn xem trước cỡ chữ',
  'notifFlowPreviewTaskTitle': 'thông báo minh họa ở màn xin quyền',
  'authDemoRoom': 'thẻ lịch minh họa ở màn chào',
  'taskDoneAssignee': 'màn thử "Hoàn thành việc đến hạn", toàn dữ liệu minh họa',
  'editSimImeInsert': 'màn thử bộ gõ (khu thử nghiệm)',
  'editSimImeInsertText': 'màn thử bộ gõ (khu thử nghiệm)',
  'editSimImeDeferred': 'màn thử bộ gõ (khu thử nghiệm)',
  'editSimImeApplied': 'màn thử bộ gõ (khu thử nghiệm)',
  'editSimMergeLead': 'màn thử gộp ngoại tuyến (khu thử nghiệm)',
  'editSimMergeTheirsHead': 'màn thử gộp ngoại tuyến (khu thử nghiệm)',
  'editSimMergeKeepTheirs': 'màn thử gộp ngoại tuyến (khu thử nghiệm)',
  'editSimBlockTheirs': 'màn thử gộp ngoại tuyến (khu thử nghiệm)',
};

Map<String, String> _arb(String lang) {
  final raw = jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map<String, dynamic>;
  return {for (final e in raw.entries) if (!e.key.startsWith('@')) e.key: e.value as String};
}

void main() {
  for (final lang in ['vi', 'en', 'ja']) {
    test('ARB $lang không chứa tên mẫu ngoài danh sách ngoại lệ', () {
      final bad = [for (final e in _arb(lang).entries) if (_sampleNames.hasMatch(e.value) && !_allowed.containsKey(e.key)) '${e.key}: ${e.value}'];
      expect(bad, isEmpty);
    });
  }

  test('danh sách ngoại lệ không có khóa thừa', () {
    final arbs = [for (final l in ['vi', 'en', 'ja']) _arb(l)];
    final stale = _allowed.keys.where((k) => !arbs.any((a) => _sampleNames.hasMatch(a[k] ?? '')));
    expect(stale, isEmpty);
  });

  for (final lang in ['vi', 'en', 'ja']) {
    test('mẫu có sẵn ($lang) để chỗ trống trong ngoặc vuông thay cho tên người, phòng', () {
      final l = lookupAppLocalizations(Locale(lang));
      expect(l.tplMeetAttendeesBody, startsWith('['));
      expect(l.tplMinWhoBody, startsWith('['));
      final text = [for (final t in builtInTemplatesFor(l)) for (final b in t.blocks) b.text].join('\n');
      expect(_sampleNames.hasMatch(text), isFalse, reason: text);
    });
  }
}

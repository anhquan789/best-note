import 'dart:io';

import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/l10n/error_l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q56 đợt 12: thông báo lỗi tầng `data/` (tiếng Việt trong `*Exception.message`) đổi theo ngôn ngữ ở nơi hiển thị.
const _vi = Locale('vi'), _en = Locale('en'), _ja = Locale('ja');
final _viet = RegExp(r'[À-ỹ]');

/// Tệp có thông báo kỹ thuật cho lập trình viên (không hiện cho người dùng) hoặc dữ liệu giả chỉ dùng khi dev.
bool _technical(String path) => const [
  'rrule.dart',
  'zip_store.dart',
  'ics.dart',
  'json_export.dart',
  'setting_scopes.dart',
  'calendar_window.dart',
  'app_database.dart',
  'fake_reminder_scheduler.dart',
  'workspace_rules.dart',
  'workspace_archive.dart',
  'fake_privacy_gateways.dart',
  'fake_workspace_admin_repository.dart',
].any(path.endsWith);

void main() {
  final vi = lookupAppLocalizations(_vi),
      en = lookupAppLocalizations(_en),
      ja = lookupAppLocalizations(_ja);

  test('mọi thông báo đã biết: vi trả nguyên văn, en/ja có bản dịch khác', () {
    final known = ErrorL10n.knownMessages.toList();
    expect(known.length, greaterThan(70));
    for (final m in known) {
      expect(vi.errMsg(m), m);
      final e = en.errMsg(m), j = ja.errMsg(m);
      expect(e, isNot(m), reason: m);
      expect(e, isNot(contains(_viet)), reason: m);
      expect(j, isNot(m), reason: m);
      expect(j, isNot(e), reason: m);
      expect(j, isNot(contains(_viet)), reason: m);
    }
  });

  test('thông báo có tham số và thông báo lạ', () {
    const m = 'Vai trò của Hà vừa được đổi thành Người xem';
    expect(
      (vi.errMsg(m), en.errMsg(m), ja.errMsg(m)),
      (
        m,
        "Hà's role was just changed to Người xem",
        'HàのロールがNgười xemに変更されました',
      ),
    );
    expect(en.errMsg('lỗi không biết'), 'lỗi không biết');
  });

  test(
    'mọi thông báo Việt ném ra ở tầng dữ liệu (trừ kỹ thuật) đều có bản dịch',
    () {
      final known = ErrorL10n.knownMessages.toSet();
      final ctor = RegExp(
        r"\w*Exception(?:\.\w+)?\(\s*(?:const\s+)?(?:\w+,\s*)?'((?:[^'\\]|\\.)*)'",
      );
      final missing = <String>[];
      for (final f in Directory('lib').listSync(recursive: true)) {
        if (f is! File ||
            !f.path.endsWith('.dart') ||
            f.path.startsWith('lib/l10n/') ||
            _technical(f.path)) {
          continue;
        }
        for (final m in ctor.allMatches(f.readAsStringSync())) {
          final t = m.group(1)!;
          if (_viet.hasMatch(t) && !t.contains(r'$') && !known.contains(t)) {
            missing.add('${f.path}: $t');
          }
        }
      }
      expect(
        missing,
        isEmpty,
        reason: 'thêm vào bảng lỗi (error_l10n.dart) và ARB err*',
      );
    },
  );

  test('giao diện không hiện e.message nguyên văn', () {
    final bad = RegExp(r'(?<!errMsg\()\be\.message\b');
    final hits = <String>[];
    for (final dir in ['lib/features', 'lib/core']) {
      for (final f in Directory(dir).listSync(recursive: true)) {
        if (f is File &&
            f.path.endsWith('.dart') &&
            bad.hasMatch(f.readAsStringSync())) {
          hits.add(f.path);
        }
      }
    }
    expect(hits, isEmpty, reason: 'dùng context.l10n.errMsg(e.message)');
  });
}

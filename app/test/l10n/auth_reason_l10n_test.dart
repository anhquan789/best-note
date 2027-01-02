import 'dart:io';
import 'dart:ui' show Locale;

import 'package:best_note/data/fake/fake_app_lock_service.dart';
import 'package:best_note/data/security/app_lock.dart';
import 'package:best_note/data/security/note_lock.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/l10n/note_text_l10n.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q61 lát 8: lý do xác thực (hộp thoại của hệ điều hành) là giá trị có kiểu, chữ lấy từ ARB theo ngôn ngữ.
void main() {
  final vi = lookupAppLocalizations(const Locale('vi')), en = lookupAppLocalizations(const Locale('en')), ja = lookupAppLocalizations(const Locale('ja'));

  test('khóa ứng dụng gửi đúng lý do có kiểu cho dịch vụ xác thực', () async {
    final svc = FakeAppLockService();
    final c = AppLockController(service: svc, now: DateTime.now, enabled: true, timeout: LockTimeout.immediately);
    await c.unlock();
    expect(await c.disable(), isTrue);
    expect(await c.enable(), isTrue);
    expect(svc.reasons, [AuthReason.unlockApp, AuthReason.disableLock, AuthReason.enableLock]);
  });

  test('khóa ghi chú gửi lý do mở ghi chú', () async {
    final svc = FakeAppLockService();
    final s = NoteLockSession(service: svc, now: DateTime.now);
    await s.unlock('n1', const NoteLockSettings(enabled: true), reason: AuthReason.openNote);
    expect(svc.reasons, [AuthReason.openNote]);
  });

  test('chữ lý do theo ngôn ngữ: vi giữ nguyên, en/ja khác', () {
    expect([for (final r in AuthReason.values) vi.authReasonText(r, app: 'Best Note')], ['Mở khóa Best Note', 'Bật khóa ứng dụng', 'Tắt khóa ứng dụng', 'Mở ghi chú đã khóa']);
    for (final r in AuthReason.values) {
      expect(en.authReasonText(r, app: 'Best Note'), isNot(vi.authReasonText(r, app: 'Best Note')));
      expect(ja.authReasonText(r, app: 'Best Note'), isNot(vi.authReasonText(r, app: 'Best Note')));
    }
  });

  test('các tệp không còn chuỗi có dấu ngoài chú thích', () {
    final diacritic = RegExp(r'[\x27\x22][^\x27\x22\n]*[àáảãạăắằẳẵặâấầẩẫậèéẻẽẹêếềểễệìíỉĩịòóỏõọôốồổỗộơớờởỡợùúủũụưứừửữựỳýỷỹỵđ][^\x27\x22\n]*[\x27\x22]', caseSensitive: false);
    for (final p in ['lib/data/security/app_lock.dart', 'lib/data/providers/note_lock_providers.dart', 'lib/data/workspace/workspace_policy.dart']) {
      final code = [for (final l in File(p).readAsLinesSync()) if (!l.trimLeft().startsWith('//')) l.replaceAll(RegExp(r'//.*'), '')].join('\n');
      expect(diacritic.hasMatch(code), isFalse, reason: p);
    }
  });
}

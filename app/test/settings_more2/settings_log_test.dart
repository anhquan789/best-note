import 'package:best_note/data/settings/gesture_prefs.dart';
import 'package:best_note/data/settings/notes_prefs.dart';
import 'package:best_note/data/settings/setting_scopes.dart';
import 'package:best_note/data/settings/settings_log.dart';
import 'package:best_note/features/settings/settings_l10n.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';

final t0 = DateTime.utc(2026, 12, 7, 3);

/// SCR-SET-LOG: nhật ký chỉ ghi tên cài đặt, giá trị an toàn và giờ — không ghi nội dung.
void main() {
  test('đổi một cài đặt ghi một dòng: tên, phạm vi, giờ, giá trị cũ và mới', () {
    const a = ScopedValues();
    final b = a.set(defHaptics, false);
    final e = diffScoped(a, b, t0).single;
    expect((e.settingId, e.scope, e.at, e.from, e.to, e.redacted), ('fb_haptics', SettingScope.device, t0, true, false, false));
  });

  test('không đổi thì không ghi; đổi nhiều cài đặt thì ghi từng dòng', () {
    const a = ScopedValues();
    expect(diffScoped(a, a, t0), isEmpty);
    final b = a.set(defHaptics, false).set(defSounds, true).set(defGestFab, 'quick');
    expect(diffScoped(a, b, t0).map((e) => e.settingId).toSet(), {'fb_haptics', 'fb_sounds', 'gest_fab'});
  });

  test('đặt về mặc định cũng được ghi (giá trị mới là mặc định)', () {
    final a = const ScopedValues().set(defGestFab, 'quick');
    final e = diffScoped(a, a.reset(defGestFab), t0).single;
    expect((e.from, e.to), ('quick', 'note'));
  });

  test('cài đặt nhạy cảm (mã thư mục, danh sách không gian) KHÔNG ghi giá trị, chỉ ghi tên và giờ', () {
    final a = const ScopedValues();
    final b = a.set(defNotesFolder, 'f-bí-mật').set(defOfflineWorkspaces, ['ws-1', 'ws-2']);
    final es = diffScoped(a, b, t0);
    expect(es.length, 2);
    for (final e in es) {
      expect(e.redacted, isTrue, reason: e.settingId);
      expect((e.from, e.to), (null, null));
    }
    expect(encodeLog(es).contains('f-bí-mật'), isFalse);
    expect(encodeLog(es).contains('ws-1'), isFalse);
  });

  test('cài đặt của không gian ghi kèm mã không gian, tách theo không gian', () {
    final a = const ScopedValues();
    final b = a.set(defTrashDays, 7, workspaceId: 'w1');
    final e = diffScoped(a, b, t0).single;
    expect((e.settingId, e.workspaceId, e.from, e.to), ('trash_days', 'w1', 30, 7));
    expect(diffScoped(b, b.set(defTrashDays, 14, workspaceId: 'w2'), t0).single.workspaceId, 'w2');
  });

  group('appendLog', () {
    test('mới nhất ở trên và giới hạn số dòng', () {
      var log = <SettingsLogEntry>[];
      for (var i = 0; i < 5; i++) {
        log = appendLog(log, [SettingsLogEntry(settingId: 'fb_sounds', scope: SettingScope.device, at: t0.add(Duration(minutes: i)), from: false, to: true)], max: 3);
      }
      expect(log.length, 3);
      expect(log.first.at, t0.add(const Duration(minutes: 4)));
    });
  });

  group('lưu và đọc lại', () {
    test('đi một vòng giữ nguyên', () {
      final es = diffScoped(const ScopedValues(), const ScopedValues().set(defHaptics, false).set(defNotesFolder, 'x'), t0);
      final back = decodeLog(encodeLog(es));
      expect(back.map((e) => (e.settingId, e.redacted, e.from, e.to)).toList(), es.map((e) => (e.settingId, e.redacted, e.from, e.to)).toList());
      expect(back.first.at, es.first.at);
    });
    test('dữ liệu hỏng hoặc dòng sai bị bỏ, không sập', () {
      expect(decodeLog(null), isEmpty);
      expect(decodeLog('{không phải json'), isEmpty);
      expect(decodeLog('[1,"x",{"id":"fb_haptics"},{"id":"fb_haptics","scope":"device","at":"2026-12-07T03:00:00.000Z","from":true,"to":false}]').length, 1);
    });
  });

  group('hoàn tác', () {
    test('quay về giá trị cũ của dòng đó', () {
      final a = const ScopedValues();
      final b = a.set(defGestFab, 'quick');
      final e = diffScoped(a, b, t0).single;
      expect(canRevert(e), isTrue);
      expect(revertEntry(b, e).valueOf(defGestFab), 'note');
    });
    test('dòng đã che giá trị thì không hoàn tác được', () {
      final b = const ScopedValues().set(defNotesFolder, 'f1');
      final e = diffScoped(const ScopedValues(), b, t0).single;
      expect(canRevert(e), isFalse);
      expect(revertEntry(b, e).valueOf(defNotesFolder), 'f1');
    });
    test('cài đặt không gian hoàn tác đúng không gian', () {
      final b = const ScopedValues().set(defTrashDays, 7, workspaceId: 'w1').set(defTrashDays, 14, workspaceId: 'w2');
      final e = SettingsLogEntry(settingId: 'trash_days', scope: SettingScope.workspace, workspaceId: 'w1', at: t0, from: 30, to: 7);
      final r = revertEntry(b, e);
      expect((r.valueOf(defTrashDays, workspaceId: 'w1'), r.valueOf(defTrashDays, workspaceId: 'w2')), (30, 14));
    });
    test('cài đặt không còn tồn tại thì bỏ qua', () {
      const b = ScopedValues();
      expect(revertEntry(b, SettingsLogEntry(settingId: 'khong_co', scope: SettingScope.device, at: t0, from: 1, to: 2)).raw, isEmpty);
    });
  });

  // Q61: chữ nằm ở ARB (`settingsMoreLabel`, `settingsLogValue`), không còn ở tầng dữ liệu; kỳ vọng tiếng Việt giữ nguyên.
  final vi = lookupAppLocalizations(const Locale('vi')), en = lookupAppLocalizations(const Locale('en')), ja = lookupAppLocalizations(const Locale('ja'));

  test('tên cài đặt hiển thị theo ngôn ngữ cho mọi cài đặt đã biết (không rơi về mã)', () {
    for (final d in settingDefs) {
      for (final l in [vi, en, ja]) {
        expect(l.settingsMoreLabel(d.id), isNot(d.id), reason: 'thiếu nhãn ${l.localeName} cho ${d.id}');
      }
      expect(en.settingsMoreLabel(d.id), isNot(vi.settingsMoreLabel(d.id)), reason: 'nhãn en của ${d.id} chưa dịch');
    }
    expect(vi.settingsMoreLabel('khong_co'), 'khong_co', reason: 'mã lạ hiện chính mã');
  });

  test('giá trị hiển thị dễ đọc: Bật/Tắt, tên mức, màu nhấn; lạ thì nguyên văn', () {
    expect(vi.settingsLogValue('fb_haptics', true), 'Bật');
    expect(vi.settingsLogValue('look_accent', -1), 'Mặc định');
    expect(vi.settingsLogValue('look_accent', 2), 'Màu 3');
    expect(vi.settingsLogValue('look_density', 'spacious'), 'Thoáng');
    expect(vi.settingsLogValue('look_touch', 56), '56dp');
    expect(vi.settingsLogValue('gest_fab', 'quick'), 'Ghi nhanh');
    expect(vi.settingsLogValue('khong_co', 'x'), 'x');
  });

  test('giá trị hiển thị đổi theo ngôn ngữ: en/ja khác vi, số ngày/tháng theo ngôn ngữ', () {
    expect((en.settingsLogValue('fb_haptics', true), ja.settingsLogValue('fb_haptics', true)), ('On', 'オン'));
    expect((vi.settingsLogValue('trash_days', 30), en.settingsLogValue('trash_days', 30), ja.settingsLogValue('trash_days', 30)), ('30 ngày', '30 days', '30日'));
    expect(en.settingsLogValue('trash_days', 1), '1 day');
    expect((vi.settingsLogValue('offline_months', 3), en.settingsLogValue('offline_months', 3)), ('3 tháng', '3 months'));
    expect(en.settingsLogValue('look_density', 'compact'), isNot('Gọn'));
    expect(ja.settingsLogValue('language', 'vi'), 'Tiếng Việt', reason: 'tên ngôn ngữ viết bằng chính ngôn ngữ đó');
    expect(ja.settingsLogValue('trash_days', 'x'), 'x', reason: 'giá trị không phải số hiện nguyên văn');
  });
}

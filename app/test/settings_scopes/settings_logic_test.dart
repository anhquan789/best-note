import 'dart:convert';

import 'package:best_note/data/settings/layout_class.dart';
import 'package:best_note/data/settings/setting_scopes.dart';
import 'package:flutter_test/flutter_test.dart';

/// SCR-SET-SCOPES, SCR-SET-LAYOUT, SCR-SET-OFFLINE: logic thuần.
void main() {
  group('phạm vi cài đặt', () {
    test('chưa chỉnh: mọi cài đặt có giá trị mặc định, không có gì khác mặc định', () {
      const v = ScopedValues();
      expect(v.valueOf(defDarkTheme), false);
      expect(v.valueOf(defLanguage), 'vi');
      expect(v.valueOf(defTrashDays, workspaceId: 'w1'), 30);
      expect(v.changed(workspaceId: 'w1'), isEmpty);
    });
    test('cài đặt MÁY và TÀI KHOẢN dùng chung mọi không gian', () {
      final v = const ScopedValues().set(defDarkTheme, true).set(defLanguage, 'en');
      for (final w in ['w1', 'w2', null]) {
        expect(v.valueOf(defDarkTheme, workspaceId: w), true, reason: '$w');
        expect(v.valueOf(defLanguage, workspaceId: w), 'en', reason: '$w');
      }
    });
    test('cài đặt KHÔNG GIAN không rò sang không gian khác', () {
      final v = const ScopedValues().set(defTrashDays, 7, workspaceId: 'w1');
      expect(v.valueOf(defTrashDays, workspaceId: 'w1'), 7);
      expect(v.valueOf(defTrashDays, workspaceId: 'w2'), 30);
      expect(v.changed(workspaceId: 'w2'), isEmpty);
      expect(v.changed(workspaceId: 'w1'), [defTrashDays]);
    });
    test('cài đặt không gian thiếu mã không gian: lỗi rõ ràng, không ghi nhầm', () {
      expect(() => const ScopedValues().set(defTrashDays, 7), throwsArgumentError);
      expect(() => const ScopedValues().valueOf(defTrashDays), throwsArgumentError);
    });
    test('sai kiểu bị từ chối; đối tượng gốc không bị sửa', () {
      const v = ScopedValues();
      expect(() => v.set(defDarkTheme, 'tối'), throwsArgumentError);
      expect(() => v.set(defTrashDays, true, workspaceId: 'w1'), throwsArgumentError);
      v.set(defDarkTheme, true);
      expect(v.valueOf(defDarkTheme), false);
    });
    test('đặt lại một cài đặt, hoặc cả phạm vi (phạm vi không gian chỉ cho không gian đó)', () {
      var v = const ScopedValues().set(defDarkTheme, true).set(defNavItems, 4).set(defTrashDays, 7, workspaceId: 'w1').set(defTrashDays, 14, workspaceId: 'w2');
      expect(v.reset(defDarkTheme).valueOf(defDarkTheme), false);
      v = v.resetScope(SettingScope.device);
      expect(v.valueOf(defNavItems), 3);
      expect(v.valueOf(defTrashDays, workspaceId: 'w1'), 7, reason: 'không đụng phạm vi khác');
      v = v.resetScope(SettingScope.workspace, workspaceId: 'w1');
      expect(v.valueOf(defTrashDays, workspaceId: 'w1'), 30);
      expect(v.valueOf(defTrashDays, workspaceId: 'w2'), 14, reason: 'không gian khác giữ nguyên');
    });
    test('đặt về đúng mặc định thì không còn tính là đã đổi', () {
      final v = const ScopedValues().set(defDarkTheme, true).set(defDarkTheme, false);
      expect(v.changed(), isEmpty);
    });
    test('lưu và đọc lại đủ ba phạm vi; khóa lạ, sai kiểu, JSON hỏng bị bỏ', () {
      final v = const ScopedValues().set(defDarkTheme, true).set(defLanguage, 'ja').set(defTrashDays, 7, workspaceId: 'w1').set(defOfflineWorkspaces, ['w1', 'w2']);
      final back = ScopedValues.tryParse(jsonEncode(v.toJson()));
      expect(back.valueOf(defDarkTheme), true);
      expect(back.valueOf(defLanguage), 'ja');
      expect(back.valueOf(defTrashDays, workspaceId: 'w1'), 7);
      expect(back.valueOf(defOfflineWorkspaces), ['w1', 'w2']);
      final dirty = ScopedValues.tryParse(jsonEncode({'device:dark_theme': 'sai kiểu', 'device:la': 1, 'account:language': 'en'}));
      expect(dirty.valueOf(defDarkTheme), false);
      expect(dirty.valueOf(defLanguage), 'en');
      expect(ScopedValues.tryParse('{hỏng').changed(), isEmpty);
      expect(ScopedValues.tryParse(null).changed(), isEmpty);
    });
    test('quy tắc của không gian thắng cài đặt cá nhân và có đánh dấu', () {
      final v = const ScopedValues().set(defTrashDays, 7, workspaceId: 'w1');
      final r = resolve(defTrashDays, v, workspaceId: 'w1', workspaceRule: 90);
      expect((r.value, r.byWorkspace), (90, true));
      final n = resolve(defTrashDays, v, workspaceId: 'w1');
      expect((n.value, n.byWorkspace), (7, false));
    });
  });

  group('bố cục theo bề rộng', () {
    test('ranh giới compact/medium/expanded', () {
      expect(layoutClassFor(0), LayoutClass.compact);
      expect(layoutClassFor(599.9), LayoutClass.compact);
      expect(layoutClassFor(600), LayoutClass.medium);
      expect(layoutClassFor(839.9), LayoutClass.medium);
      expect(layoutClassFor(840), LayoutClass.expanded);
      expect(layoutClassFor(1280), LayoutClass.expanded);
    });
    test('xoay: cùng một máy có thể đổi lớp theo bề rộng mới', () {
      expect(layoutClassFor(393), LayoutClass.compact);
      expect(layoutClassFor(852), LayoutClass.expanded);
    });
    test('số mục điều hướng chỉ 3 hoặc 4; giá trị lạ về 3', () {
      expect(normalizeNavItems(4), 4);
      expect(normalizeNavItems(3), 3);
      for (final bad in [0, 2, 5, -1, 'x', null, 3.5]) {
        expect(normalizeNavItems(bad), 3, reason: '$bad');
      }
    });
    test('mục điều hướng: 4 mục thêm Thông báo trước Cài đặt', () {
      expect(navItemIds(3), ['notes', 'calendar', 'settings']);
      expect(navItemIds(4), ['notes', 'calendar', 'notifications', 'settings']);
      expect(navItemIds(9), ['notes', 'calendar', 'settings']);
    });
    test('thanh điều hướng nằm bên khi không còn compact', () {
      expect(navAtSide(LayoutClass.compact), isFalse);
      expect(navAtSide(LayoutClass.medium), isTrue);
      expect(navAtSide(LayoutClass.expanded), isTrue);
    });
  });


}

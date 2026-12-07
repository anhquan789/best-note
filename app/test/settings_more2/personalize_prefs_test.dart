import 'package:best_note/core/theme/tokens.dart';
import 'package:best_note/data/settings/personalize_prefs.dart';
import 'package:best_note/data/settings/setting_scopes.dart';
import 'package:flutter_test/flutter_test.dart';

/// SCR-SET-PERSONALIZE: studio giao diện, chỉ chọn trong những gì token có sẵn.
void main() {
  test('mặc định khớp prototype', () {
    final p = readPersonalize(const ScopedValues());
    expect((p.accent, p.density, p.radius, p.touch, p.leftHand), (null, Density.comfortable, Corners.soft, 48, false));
  });

  test('chỉ nhận màu nhấn là một trong 8 màu token; số lạ về mặc định', () {
    for (var i = 0; i < AppTokens.light.eventColors.length; i++) {
      expect(readPersonalize(const ScopedValues().set(defLookAccent, i)).accent, i);
    }
    for (final bad in [99, -5, AppTokens.light.eventColors.length]) {
      expect(readPersonalize(ScopedValues({'account:look_accent': bad})).accent, isNull, reason: '$bad');
    }
  });

  test('mật độ, bo góc, vùng chạm: giá trị ngoài danh sách về mặc định', () {
    final p = readPersonalize(const ScopedValues({'device:look_density': 'khổng lồ', 'device:look_radius': '#ff00ff', 'device:look_touch': 51}));
    expect((p.density, p.radius, p.touch), (Density.comfortable, Corners.soft, 48));
  });

  test('vùng chạm chỉ 48/56/64 và không bao giờ nhỏ hơn mức tối thiểu của app', () {
    expect(touchChoices, [48, 56, 64]);
    expect(touchChoices.every((v) => v >= AppTokens.touch), isTrue);
  });

  test('hệ số xem trước tăng dần theo mức chọn', () {
    expect(Density.values.map(densityFactor).toList(), [0.85, 1.0, 1.2]);
    expect(Corners.values.map(radiusFactor).toList(), [0.5, 1.0, 1.5]);
  });

  test('đặt từng phần rồi đọc lại', () {
    var v = const ScopedValues().set(defLookAccent, 2).set(defLookDensity, 'compact').set(defLookRadius, 'round').set(defLookTouch, 64).set(defLookHand, 'L');
    final p = readPersonalize(v);
    expect((p.accent, p.density, p.radius, p.touch, p.leftHand), (2, Density.compact, Corners.round, 64, true));
    v = resetPersonalize(v);
    expect(readPersonalize(v).accent, isNull);
    expect(v.raw, isEmpty);
  });

  group('bộ chủ đề đặt sẵn', () {
    test('mỗi bộ chỉ dùng giá trị hợp lệ và áp dụng đúng cả bộ', () {
      for (final pr in themePresets) {
        final v = applyPreset(const ScopedValues(), pr);
        final p = readPersonalize(v);
        expect((p.accent, p.density, p.radius), (pr.accent, pr.density, pr.radius), reason: pr.id);
        expect(currentPreset(v)?.id, pr.id);
      }
    });
    test('đổi một mục lẻ thì không còn khớp bộ nào', () {
      final v = applyPreset(const ScopedValues(), themePresets[1]).set(defLookTouch, 64);
      expect(readPersonalize(v).touch, 64);
      final w = applyPreset(const ScopedValues(), themePresets[1]).set(defLookRadius, 'round');
      expect(currentPreset(w), isNull);
    });
    test('mặc định khớp bộ "mặc định" và id không trùng', () {
      expect(currentPreset(const ScopedValues())?.id, 'ink');
      expect({for (final p in themePresets) p.id}.length, themePresets.length);
    });
    test('áp dụng bộ không đụng tay thuận và vùng chạm', () {
      final base = const ScopedValues().set(defLookHand, 'L').set(defLookTouch, 56);
      final r = readPersonalize(applyPreset(base, themePresets[1]));
      expect((r.leftHand, r.touch), (true, 56));
    });
  });

  test('thuộc phạm vi: màu nhấn theo tài khoản, còn lại theo máy này', () {
    expect(defLookAccent.scope, SettingScope.account);
    for (final d in [defLookDensity, defLookRadius, defLookTouch, defLookHand]) {
      expect(d.scope, SettingScope.device, reason: d.id);
    }
    expect(settingDefs, containsAll([defLookAccent, defLookDensity, defLookRadius, defLookTouch, defLookHand]));
  });

  test('số màu nhấn khớp số màu sự kiện trong token', () => expect(accentCount, AppTokens.light.eventColors.length));
}

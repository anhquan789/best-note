import '../../core/theme/tokens.dart';
import 'setting_scopes.dart';

/// SCR-SET-PERSONALIZE: studio giao diện. Chỉ chọn trong những gì token có sẵn: màu nhấn là một trong 8 màu sự kiện,
/// mật độ/bo góc/vùng chạm là các mức cố định. KHÔNG nhận màu tùy ý.
enum Density { compact, comfortable, spacious }

enum Corners { sharp, soft, round }

const touchChoices = [48, 56, 64];

/// Số màu nhấn chọn được = số màu sự kiện trong token.
const accentCount = 8;

/// Màu nhấn theo tài khoản: -1 = mặc định, 0–7 = chỉ số trong `AppTokens.eventColors`.
const defLookAccent = SettingDef('look_accent', SettingScope.account, -1);
const defLookDensity = SettingDef('look_density', SettingScope.device, 'comfortable');
const defLookRadius = SettingDef('look_radius', SettingScope.device, 'soft');
const defLookTouch = SettingDef('look_touch', SettingScope.device, 48);
const defLookHand = SettingDef('look_hand', SettingScope.device, 'R');

const personalizeDefs = [defLookAccent, defLookDensity, defLookRadius, defLookTouch, defLookHand];

double densityFactor(Density d) => switch (d) { Density.compact => 0.85, Density.comfortable => 1.0, Density.spacious => 1.2 };
double radiusFactor(Corners c) => switch (c) { Corners.sharp => 0.5, Corners.soft => 1.0, Corners.round => 1.5 };

class Personalize {
  const Personalize({this.accent, this.density = Density.comfortable, this.radius = Corners.soft, this.touch = 48, this.leftHand = false});

  /// Chỉ số màu nhấn trong `eventColors`; null = màu chính mặc định.
  final int? accent;
  final Density density;
  final Corners radius;
  final int touch;
  final bool leftHand;
}

T _byName<T extends Enum>(List<T> all, Object? v, T fallback) => all.where((e) => e.name == v).firstOrNull ?? fallback;

Personalize readPersonalize(ScopedValues v) {
  final a = v.valueOf(defLookAccent);
  final t = v.valueOf(defLookTouch);
  return Personalize(
    accent: a is int && a >= 0 && a < accentCount ? a : null,
    density: _byName(Density.values, v.valueOf(defLookDensity), Density.comfortable),
    radius: _byName(Corners.values, v.valueOf(defLookRadius), Corners.soft),
    touch: t is int && touchChoices.contains(t) ? t : 48,
    leftHand: v.valueOf(defLookHand) == 'L',
  );
}

ScopedValues resetPersonalize(ScopedValues v) => personalizeDefs.fold(v, (acc, d) => acc.reset(d));

/// Một bộ chủ đề: màu nhấn + mật độ + bo góc (không đụng vùng chạm và tay thuận).
class ThemePreset {
  const ThemePreset(this.id, this.accent, this.density, this.radius);
  final String id;
  final int? accent;
  final Density density;
  final Corners radius;
}

const themePresets = [
  ThemePreset('ink', null, Density.comfortable, Corners.soft),
  ThemePreset('focus', 1, Density.compact, Corners.sharp),
  ThemePreset('airy', 2, Density.spacious, Corners.round),
];

ScopedValues applyPreset(ScopedValues v, ThemePreset p) => v.set(defLookAccent, p.accent ?? -1).set(defLookDensity, p.density.name).set(defLookRadius, p.radius.name);

/// Bộ đang khớp hoàn toàn với cài đặt hiện tại, hoặc null nếu đã chỉnh lẻ.
ThemePreset? currentPreset(ScopedValues v) {
  final p = readPersonalize(v);
  return themePresets.where((s) => s.accent == p.accent && s.density == p.density && s.radius == p.radius).firstOrNull;
}

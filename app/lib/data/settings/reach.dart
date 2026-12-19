import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'personalize_prefs.dart';
import 'setting_scopes.dart';

/// SCR-SET-REACH: hiệu chỉnh vùng với tới của ngón cái. Toàn bộ chỉ ở MÁY NÀY (không gửi đi, không đồng bộ).
/// Toạ độ theo khung điện thoại tham chiếu [refW]×[refH] dp (đo xong quy về khung này nên không phụ thuộc kích thước màn hình thật).
const refW = 393.0, refH = 852.0;
const minTaps = 3, maxTaps = 5;

/// Tầm với (dp) hợp lệ: ngoài biên bị chặn.
const minThumb = 200, maxThumb = 700;

/// 0 = chưa đo. Kết quả là khoảng cách trung bình từ mỏ neo (góc dưới phía tay cầm) tới các điểm chạm xa nhất.
const defLookReach = SettingDef('look_reach', SettingScope.device, 0);
const defLookOneHand = SettingDef('look_onehand', SettingScope.device, false);
const reachDefs = [defLookReach, defLookOneHand];

int clampThumb(int dp) => dp.clamp(minThumb, maxThumb);

/// Mỏ neo của ngón cái: sát góc dưới phía tay cầm, hơi ngoài mép dưới.
Offset reachAnchor(String hand) => Offset(hand == 'R' ? refW * 0.92 : refW * 0.08, refH + 24);

double _dist(Offset a, Offset b) => math.sqrt(math.pow(a.dx - b.dx, 2) + math.pow(a.dy - b.dy, 2));

/// Thêm một điểm chạm; đủ [maxTaps] thì bỏ điểm mới.
List<Offset> addTap(List<Offset> taps, Offset p) => taps.length >= maxTaps ? taps : [...taps, p];

/// Tầm với (dp) từ các điểm chạm; null khi chưa đủ [minTaps] điểm. Luôn nằm trong [minThumb]..[maxThumb].
int? measureThumb(String hand, List<Offset> taps) {
  if (taps.length < minTaps) return null;
  final a = reachAnchor(hand);
  final mean = taps.map((p) => _dist(p, a)).reduce((x, y) => x + y) / taps.length;
  return clampThumb(mean.round());
}

/// "Cỡ tay trung bình" (≈ 7,7 cm): năm điểm mẫu quanh vòng cung, đối xứng theo tay.
List<Offset> averageHandTaps(String hand) {
  final a = reachAnchor(hand);
  const angles = [-4.0, -14.0, -26.0, -38.0, -46.0], radii = [510.0, 505.0, 495.0, 470.0, 440.0];
  return [
    for (var i = 0; i < angles.length; i++)
      () {
        final th = angles[i] * math.pi / 180 * (hand == 'R' ? 1 : -1);
        return Offset(a.dx + radii[i] * math.sin(th), a.dy - radii[i] * math.cos(th));
      }(),
  ];
}

enum ReachZone { green, yellow, red }

/// Xanh ≤ 0,8 tầm với; vàng ≤ 1,12; còn lại đỏ.
ReachZone zoneOf(double distance, num thumb) {
  final r = distance / thumb;
  return r <= 0.8 ? ReachZone.green : (r <= 1.12 ? ReachZone.yellow : ReachZone.red);
}

/// Vị trí các điều khiển chính trên khung tham chiếu: thanh công cụ (trên hoặc, ở chế độ một tay, dưới), nút +, thanh điều hướng.
class ReachLayout {
  const ReachLayout({required this.toolbar, required this.toolbarY, required this.fab, required this.fabSize, required this.nav});
  final List<Offset> toolbar;
  final double toolbarY, fabSize;
  final Offset fab;
  final List<Offset> nav;
}

ReachLayout reachLayout({required String hand, required int touch, required bool oneHand}) {
  final y = oneHand ? 722.0 : 75.0;
  final size = math.max(56, touch).toDouble();
  final cx = hand == 'R' ? refW - 16 - size / 2 : 16 + size / 2;
  final cy = (oneHand ? 694.0 : 750.0) - 16 - size / 2;
  return ReachLayout(
    toolbar: [Offset(313, y), Offset(361, y)],
    toolbarY: y,
    fab: Offset(cx, cy),
    fabSize: size,
    nav: [Offset(refW / 6, 784), Offset(refW / 2, 784), Offset(refW * 5 / 6, 784)],
  );
}

double _avgDist(List<Offset> pts, Offset a) => pts.map((p) => _dist(p, a)).reduce((x, y) => x + y) / pts.length;

enum ReachSuggestion { oneHand }

/// Gợi ý từ kết quả đo: thanh công cụ còn ngoài vùng xanh thì đề nghị đưa xuống dưới (chế độ một tay).
List<ReachSuggestion> reachSuggestions({required int thumbDp, required String hand, required int touch, required bool oneHand}) {
  final lo = reachLayout(hand: hand, touch: touch, oneHand: oneHand);
  final a = reachAnchor(hand);
  return [if (!oneHand && zoneOf(_avgDist(lo.toolbar, a), thumbDp) != ReachZone.green) ReachSuggestion.oneHand];
}

class ReachPrefs {
  const ReachPrefs({this.thumbDp = 0, this.oneHand = false});

  /// 0 = chưa đo.
  final int thumbDp;
  final bool oneHand;
  bool get measured => thumbDp > 0;
}

ReachPrefs readReach(ScopedValues v) {
  final t = v.valueOf(defLookReach);
  return ReachPrefs(thumbDp: t is int && t > 0 ? clampThumb(t) : 0, oneHand: v.valueOf(defLookOneHand) == true);
}

ScopedValues saveReach(ScopedValues v, {required String hand, required int thumbDp}) => v.set(defLookHand, hand == 'L' ? 'L' : 'R').set(defLookReach, clampThumb(thumbDp));

/// Đổi tay thì đo lại từ đầu: xóa kết quả đã lưu (chọn lại cùng tay thì giữ).
ScopedValues changeHand(ScopedValues v, String hand) {
  final h = hand == 'L' ? 'L' : 'R';
  final cur = v.valueOf(defLookHand) == 'L' ? 'L' : 'R';
  return cur == h ? v : v.set(defLookHand, h).reset(defLookReach);
}

ScopedValues applySuggestions(ScopedValues v, List<ReachSuggestion> s, {required String hand}) {
  var out = v.set(defLookHand, hand == 'L' ? 'L' : 'R');
  if (s.contains(ReachSuggestion.oneHand)) out = out.set(defLookOneHand, true);
  return out;
}

/// Đường thoát về mặc định: xóa kết quả đo, chế độ một tay và tay thuận.
ScopedValues resetReach(ScopedValues v) => [...reachDefs, defLookHand].fold(v, (acc, d) => acc.reset(d));

import 'dart:math' as math;

import 'package:best_note/data/settings/personalize_prefs.dart';
import 'package:best_note/data/settings/reach.dart';
import 'package:best_note/data/settings/setting_scopes.dart';
import 'package:flutter_test/flutter_test.dart';

/// SCR-SET-REACH: hiệu chỉnh vùng với tới của ngón cái (đo bằng 3–5 điểm chạm, chỉ lưu trên máy).
void main() {
  group('đo', () {
    test('mỏ neo ở góc dưới phía tay cầm, ngoài mép dưới một chút', () {
      final r = reachAnchor('R'), l = reachAnchor('L');
      expect(r.dx, closeTo(refW * 0.92, 0.01));
      expect(l.dx, closeTo(refW * 0.08, 0.01));
      expect(r.dy, refH + 24);
    });

    test('cần ít nhất 3 điểm; dưới 3 chưa có kết quả', () {
      expect(measureThumb('R', const []), isNull);
      expect(measureThumb('R', const [Offset(200, 400), Offset(100, 300)]), isNull);
      expect(measureThumb('R', const [Offset(200, 400), Offset(100, 300), Offset(300, 500)]), isNotNull);
    });

    test('tối đa 5 điểm: điểm thứ 6 bị bỏ', () {
      var taps = <Offset>[];
      for (var i = 0; i < 8; i++) {
        taps = addTap(taps, Offset(10.0 * i, 100));
      }
      expect(taps.length, maxTaps);
    });

    test('kết quả là khoảng cách trung bình từ mỏ neo và luôn nằm trong biên', () {
      final a = reachAnchor('R');
      final taps = [for (final p in const [Offset(300, 300), Offset(200, 200), Offset(100, 400)]) p];
      final mean = taps.map((p) => math.sqrt(math.pow(p.dx - a.dx, 2) + math.pow(p.dy - a.dy, 2))).reduce((x, y) => x + y) / 3;
      expect(measureThumb('R', taps), clampThumb(mean.round()));
      // điểm ở rất gần mỏ neo → bị chặn ở biên dưới; rất xa → biên trên
      expect(measureThumb('R', const [Offset(362, 870), Offset(360, 868), Offset(361, 866)]), minThumb);
      expect(measureThumb('R', const [Offset(-3000, -3000), Offset(-3100, -3000), Offset(-3000, -3100)]), maxThumb);
    });

    test('giá trị ngoài biên bị chặn; 0 hoặc lạ coi là chưa đo', () {
      expect(clampThumb(5), minThumb);
      expect(clampThumb(99999), maxThumb);
      expect(clampThumb(400), 400);
      final v = const ScopedValues({'device:look_reach': 99999});
      expect(readReach(v).thumbDp, maxThumb);
      expect(readReach(const ScopedValues()).measured, isFalse);
      expect(readReach(const ScopedValues({'device:look_reach': -7})).measured, isFalse);
    });

    test('cỡ tay trung bình cho kết quả như nhau ở hai tay và nằm trong biên', () {
      final r = measureThumb('R', averageHandTaps('R'))!, l = measureThumb('L', averageHandTaps('L'))!;
      expect((r - l).abs(), lessThanOrEqualTo(1));
      expect(r, inInclusiveRange(minThumb, maxThumb));
      expect(averageHandTaps('R').length, maxTaps);
    });
  });

  group('vùng xanh/vàng/đỏ', () {
    test('ngưỡng 0,8 và 1,12 của tầm với', () {
      expect(zoneOf(80, 100), ReachZone.green);
      expect(zoneOf(81, 100), ReachZone.yellow);
      expect(zoneOf(112, 100), ReachZone.yellow);
      expect(zoneOf(113, 100), ReachZone.red);
    });
  });

  group('bố cục và gợi ý', () {
    test('nút + nằm cùng bên tay cầm; vùng chạm không nhỏ hơn 56', () {
      final r = reachLayout(hand: 'R', touch: 48, oneHand: false), l = reachLayout(hand: 'L', touch: 64, oneHand: false);
      expect(r.fab.dx, greaterThan(refW / 2));
      expect(l.fab.dx, lessThan(refW / 2));
      expect(r.fabSize, 56);
      expect(l.fabSize, 64);
    });

    test('chế độ một tay đưa thanh công cụ xuống dưới', () {
      expect(reachLayout(hand: 'R', touch: 48, oneHand: true).toolbarY, greaterThan(reachLayout(hand: 'R', touch: 48, oneHand: false).toolbarY));
    });

    test('thanh công cụ ở trên xa tầm với: gợi ý đưa xuống, kể cả tầm với dài nhất', () {
      expect(reachSuggestions(thumbDp: 300, hand: 'R', touch: 48, oneHand: false), contains(ReachSuggestion.oneHand));
      expect(reachSuggestions(thumbDp: maxThumb, hand: 'R', touch: 48, oneHand: false), contains(ReachSuggestion.oneHand));
    });

    test('đã đưa thanh công cụ xuống và tầm với đủ dài: không còn gợi ý', () {
      expect(reachSuggestions(thumbDp: maxThumb, hand: 'R', touch: 48, oneHand: true), isEmpty);
    });

    test('đã bật chế độ một tay thì không gợi ý lại', () {
      expect(reachSuggestions(thumbDp: 300, hand: 'R', touch: 48, oneHand: true), isNot(contains(ReachSuggestion.oneHand)));
    });

    test('áp dụng tất cả gợi ý: bật một tay, giữ nguyên tay đã đo', () {
      final v = applySuggestions(const ScopedValues(), const [ReachSuggestion.oneHand], hand: 'L');
      expect(readReach(v).oneHand, isTrue);
      expect(readPersonalize(v).leftHand, isTrue);
    });
  });

  group('lưu và thoát về mặc định', () {
    test('lưu kết quả và tay, đọc lại đúng', () {
      final v = saveReach(const ScopedValues(), hand: 'L', thumbDp: 450);
      final r = readReach(v);
      expect((r.measured, r.thumbDp), (true, 450));
      expect(readPersonalize(v).leftHand, isTrue);
    });

    test('đổi tay thì xóa kết quả đo (đo lại từ đầu)', () {
      var v = saveReach(const ScopedValues(), hand: 'R', thumbDp: 450);
      v = changeHand(v, 'L');
      expect(readReach(v).measured, isFalse);
      expect(readPersonalize(v).leftHand, isTrue);
      final same = saveReach(const ScopedValues(), hand: 'R', thumbDp: 450);
      expect(readReach(changeHand(same, 'R')).measured, isTrue, reason: 'chọn lại cùng tay không xóa');
    });

    test('đặt lại: xóa kết quả, chế độ một tay và tay thuận về mặc định', () {
      var v = saveReach(const ScopedValues(), hand: 'L', thumbDp: 450);
      v = applySuggestions(v, const [ReachSuggestion.oneHand], hand: 'L');
      v = resetReach(v);
      expect(v.raw, isEmpty);
    });

    test('thuộc phạm vi máy này và có trong danh sách cài đặt', () {
      for (final d in reachDefs) {
        expect(d.scope, SettingScope.device, reason: d.id);
        expect(settingDefs, contains(d));
      }
    });
  });
}

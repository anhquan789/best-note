import 'package:best_note/data/analytics/analytics_sink.dart';
import 'package:best_note/data/privacy/privacy_state.dart';
import 'package:best_note/data/privacy/remote_flags.dart';
import 'package:best_note/data/providers/analytics_providers.dart';
import 'package:best_note/data/providers/privacy_providers.dart';
import 'package:best_note/data/providers/privacy_center_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q92: cổng đo lường `AnalyticsSink`: mọi sự kiện đi qua `canSendAnalytics`; chỉ tên và thuộc tính trong danh sách cho phép.
final _t = DateTime.utc(2026, 12, 12);
const _flagsOn = RemoteFlags.none;
const _flagsKilled = RemoteFlags(analyticsKilled: true);

PrivacyState _chose({bool share = true, int version = 1}) => choose(PrivacyState.initial, shareUsage: share, crashReports: false, version: version, now: _t);

LocalAnalyticsSink _sink({required PrivacyState state, int version = 1, RemoteFlags flags = _flagsOn, bool osRestricted = false}) => LocalAnalyticsSink(
      canSend: () => canSendAnalytics(state, currentVersion: version, flags: flags, osTrackingRestricted: osRestricted),
      now: () => _t,
    );

void main() {
  group('bảng chân trị: chỉ ghi khi đủ mọi điều kiện', () {
    final cases = <String, LocalAnalyticsSink>{
      'chưa chọn': _sink(state: PrivacyState.initial),
      'không đồng ý': _sink(state: _chose(share: false)),
      'đồng ý ở phiên bản chính sách cũ': _sink(state: _chose(version: 1), version: 2),
      'cờ từ xa tắt đo lường': _sink(state: _chose(), flags: _flagsKilled),
      'hệ điều hành hạn chế theo dõi': _sink(state: _chose(), osRestricted: true),
    };
    for (final e in cases.entries) {
      test('${e.key}: không ghi gì', () {
        e.value.log('app_open');
        e.value.log('screen_view', {'screen': 'notes'});
        expect(e.value.records, isEmpty);
      });
    }
    test('đủ điều kiện: ghi đúng tên, thuộc tính và giờ', () {
      final s = _sink(state: _chose());
      s.log('screen_view', {'screen': 'notes'});
      final r = s.records.single;
      expect(r.name, 'screen_view');
      expect(r.props, {'screen': 'notes'});
      expect(r.atUtc, _t);
    });
    test('điều kiện được kiểm tại thời điểm ghi: rút đồng ý giữa chừng thì sự kiện sau không ghi', () {
      var allowed = true;
      final s = LocalAnalyticsSink(canSend: () => allowed, now: () => _t);
      s.log('app_open');
      allowed = false;
      s.log('app_open');
      expect(s.records, hasLength(1));
    });
  });

  group('danh sách cho phép: không có nội dung ghi chú, tên người, email', () {
    LocalAnalyticsSink ok() => _sink(state: _chose());
    test('tên sự kiện lạ bị bỏ', () {
      final s = ok()..log('note_opened_with_title', {'screen': 'notes'});
      expect(s.records, isEmpty);
    });
    test('thuộc tính lạ làm bỏ cả sự kiện (không ghi một phần)', () {
      final s = ok()..log('screen_view', {'screen': 'notes', 'title': 'Họp kế hoạch'});
      expect(s.records, isEmpty);
    });
    test('giá trị chuỗi chỉ gồm chữ thường, số, gạch: có khoảng trắng, hoa, dấu tiếng Việt hay @ đều bị bỏ', () {
      for (final bad in ['Họp kế hoạch', 'Quân Phạm', 'quan@example.com', 'Notes', 'a b', '', 'x' * 41]) {
        final s = ok()..log('screen_view', {'screen': bad});
        expect(s.records, isEmpty, reason: bad);
      }
      final s = ok()..log('screen_view', {'screen': 'notes_edit-1.2:3'});
      expect(s.records, hasLength(1));
    });
    test('giá trị phải là chuỗi ngắn, số hữu hạn hoặc đúng/sai; danh sách, bản đồ, ngày giờ, vô cực thì bỏ', () {
      for (final bad in <Object>[[1], {'a': 1}, DateTime(2026), double.infinity, double.nan]) {
        final s = ok()..log('screen_view', {'screen': bad});
        expect(s.records, isEmpty, reason: '$bad');
      }
      for (final good in <Object>[3, 2.5, true, 'ok']) {
        final s = ok()..log('screen_view', {'screen': good});
        expect(s.records, hasLength(1), reason: '$good');
      }
    });
    test('mọi sự kiện trong danh sách cho phép có thể ghi với thuộc tính hợp lệ', () {
      for (final e in analyticsAllowlist.entries) {
        final s = ok()..log(e.key, {for (final k in e.value) k: 'ok'});
        expect(s.records, hasLength(1), reason: e.key);
      }
      expect(analyticsAllowlist.keys, containsAll(['app_open', 'screen_view']));
    });
    test('danh sách cho phép không có khóa gợi ý nội dung cá nhân', () {
      const banned = ['title', 'text', 'body', 'content', 'name', 'email', 'note', 'comment', 'query', 'location'];
      for (final props in analyticsAllowlist.values) {
        for (final k in props) {
          expect(banned.any((b) => k == b), isFalse, reason: k);
        }
      }
    });
  });

  group('bộ nhớ vòng', () {
    test('giữ tối đa $analyticsBufferCap sự kiện gần nhất', () {
      final s = _sink(state: _chose());
      for (var i = 0; i < analyticsBufferCap + 25; i++) {
        s.log('screen_view', {'screen': 's$i'});
      }
      expect(s.records, hasLength(analyticsBufferCap));
      expect(s.records.first.props['screen'], 's25');
      expect(s.records.last.props['screen'], 's${analyticsBufferCap + 24}');
    });
    test('không bao giờ ném, kể cả khi điều kiện gửi ném lỗi', () {
      final s = LocalAnalyticsSink(canSend: () => throw StateError('x'), now: () => _t);
      expect(() => s.log('app_open'), returnsNormally);
      expect(s.records, isEmpty);
    });
  });

  group('nối vào trạng thái riêng tư của ứng dụng', () {
    test('analyticsSinkProvider: chưa chọn thì không ghi; đồng ý thì ghi; rút đồng ý thì dừng', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final sink = c.read(analyticsSinkProvider) as LocalAnalyticsSink;
      sink.log('app_open');
      expect(sink.records, isEmpty);
      c.read(privacyProvider.notifier).choose(shareUsage: true, crashReports: false);
      sink.log('app_open');
      expect(sink.records, hasLength(1));
      c.read(privacyProvider.notifier).choose(shareUsage: false, crashReports: false);
      sink.log('app_open');
      expect(sink.records, hasLength(1));
    });
    test('cờ từ xa tắt đo lường thì dừng ghi dù đã đồng ý', () {
      final c = ProviderContainer(overrides: [remoteFlagsProvider.overrideWith(() => _KilledFlags())]);
      addTearDown(c.dispose);
      c.read(privacyProvider.notifier).choose(shareUsage: true, crashReports: false);
      final sink = c.read(analyticsSinkProvider) as LocalAnalyticsSink..log('app_open');
      expect(sink.records, isEmpty);
    });
    test('hệ điều hành hạn chế theo dõi thì dừng ghi dù đã đồng ý', () {
      final c = ProviderContainer(overrides: [osTrackingRestrictedProvider.overrideWithValue(true)]);
      addTearDown(c.dispose);
      c.read(privacyProvider.notifier).choose(shareUsage: true, crashReports: false);
      final sink = c.read(analyticsSinkProvider) as LocalAnalyticsSink..log('app_open');
      expect(sink.records, isEmpty);
    });
    test('analyticsBootProvider ghi sự kiện app_open đúng một lần khi đã đồng ý', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      c.read(privacyProvider.notifier).choose(shareUsage: true, crashReports: false);
      c.read(analyticsBootProvider);
      c.read(analyticsBootProvider);
      expect((c.read(analyticsSinkProvider) as LocalAnalyticsSink).records.map((r) => r.name), ['app_open']);
    });
  });
}

class _KilledFlags extends RemoteFlagsNotifier {
  @override
  RemoteFlags build() => _flagsKilled;
}

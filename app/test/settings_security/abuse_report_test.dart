import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/fake/fake_report_gateway.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/providers/report_providers.dart';
import 'package:best_note/data/security/abuse_report.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class TestOffline extends OfflineNotifier {
  TestOffline(this.v);
  final bool v;
  @override
  bool build() => v;
}

AbuseReport report({ReportReason? reason = ReportReason.spam, String note = '', String id = 'n2', ReportKind kind = ReportKind.note}) => AbuseReport(kind: kind, contentId: id, workspaceId: 'w1', reason: reason, note: note);

(ProviderContainer, FakeReportGateway) boot({bool offline = false, bool release = false}) {
  final gw = FakeReportGateway();
  final c = ProviderContainer(overrides: [
    offlineProvider.overrideWith(() => TestOffline(offline)),
    releaseModeProvider.overrideWithValue(release),
    if (!release) reportGatewayProvider.overrideWithValue(gw),
  ]);
  addTearDown(c.dispose);
  return (c, gw);
}

Future<void> expectErr(Future<Object?> f, ReportError e) => expectLater(f, throwsA(isA<ReportActionException>().having((x) => x.error, 'error', e)));

/// SCR-SET-REPORT: báo cáo chỉ mang mã, lý do, ghi chú của người báo; không mang tiêu đề hay nội dung.
void main() {
  group('logic thuần', () {
    test('gói gửi đi chỉ có các khóa cho phép; không có tiêu đề hay nội dung', () {
      final p = report(note: ' hay gửi liên kết lạ ').toPayload();
      expect(p.keys.toSet(), {'kind', 'contentId', 'workspaceId', 'reason', 'note'});
      expect(p['note'], 'hay gửi liên kết lạ');
      expect(p['kind'], 'note');
      expect(p['reason'], 'spam');
      for (final k in ['title', 'body', 'content', 'text', 'name']) {
        expect(p.containsKey(k), isFalse, reason: k);
      }
    });
    test('không có ghi chú thì không có khóa note', () => expect(report().toPayload().containsKey('note'), isFalse));
    test('ghi chú dài hơn 500 ký tự bị cắt', () => expect(report(note: 'a' * 900).toPayload()['note'], hasLength(reportNoteMax)));
    test('cần chọn lý do và có mã nội dung mới gửi được', () {
      expect(canSubmitReport(report()), isTrue);
      expect(canSubmitReport(report(reason: null)), isFalse);
      expect(canSubmitReport(report(id: '  ')), isFalse);
    });
    test('lý do "khác" bắt buộc có ghi chú', () {
      expect(canSubmitReport(report(reason: ReportReason.other)), isFalse);
      expect(canSubmitReport(report(reason: ReportReason.other, note: '   ')), isFalse);
      expect(canSubmitReport(report(reason: ReportReason.other, note: 'lạ quá')), isTrue);
    });
  });

  group('gửi báo cáo', () {
    test('thành công trả mã báo cáo; cổng nhận đúng gói chỉ có mã', () async {
      final (c, gw) = boot();
      final code = await c.read(reportSenderProvider)(report(note: 'x'));
      expect(code, isNotEmpty);
      expect(gw.sent, hasLength(1));
      expect(gw.sent.single.containsKey('title'), isFalse);
    });
    test('ngoại tuyến: cần mạng, không gửi', () async {
      final (c, gw) = boot(offline: true);
      await expectErr(c.read(reportSenderProvider)(report()), ReportError.needsNetwork);
      expect(gw.sent, isEmpty);
    });
    test('chưa đủ điều kiện (thiếu lý do): từ chối, không gửi', () async {
      final (c, gw) = boot();
      await expectErr(c.read(reportSenderProvider)(report(reason: null)), ReportError.invalid);
      expect(gw.sent, isEmpty);
    });
    test('máy chủ lỗi: báo lỗi để người dùng thử lại', () async {
      final (c, gw) = boot();
      gw.fail = true;
      await expectErr(c.read(reportSenderProvider)(report()), ReportError.failed);
    });
    test('release chưa có cổng: chưa khả dụng, không rơi về bản giả', () async {
      final (c, _) = boot(release: true);
      await expectErr(c.read(reportSenderProvider)(report()), ReportError.unavailable);
    });
  });
}

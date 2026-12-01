import 'package:best_note/data/fake/fake_reminder_permission_service.dart';
import 'package:best_note/data/reminders/reminder_permission.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('check: trạng thái hiện tại → bước tiếp theo', () {
    final cases = <(ReminderPermission, GateOutcome)>[
      (ReminderPermission.granted, GateOutcome.granted),
      (ReminderPermission.notDetermined, GateOutcome.showPrimer),
      (ReminderPermission.denied, GateOutcome.showPrimer),
      (ReminderPermission.permanentlyDenied, GateOutcome.openSettings),
    ];
    for (final (status, outcome) in cases) {
      test('${status.name} → ${outcome.name}', () async {
        final svc = FakeReminderPermissionService(status);
        expect(await ReminderPermissionGate(svc).check(), outcome);
        expect(svc.requestCalls, 0, reason: 'kiểm tra không bao giờ tự bật hộp thoại hệ điều hành');
      });
    }
  });

  group('requestAfterPrimer: sau khi người dùng đọc giải thích và đồng ý', () {
    final cases = <(ReminderPermission, GateOutcome)>[
      (ReminderPermission.granted, GateOutcome.granted),
      (ReminderPermission.denied, GateOutcome.declined),
      (ReminderPermission.permanentlyDenied, GateOutcome.openSettings),
      (ReminderPermission.notDetermined, GateOutcome.declined),
    ];
    for (final (result, outcome) in cases) {
      test('hộp thoại hệ điều hành trả ${result.name} → ${outcome.name}', () async {
        final svc = FakeReminderPermissionService(ReminderPermission.notDetermined, onRequest: result);
        expect(await ReminderPermissionGate(svc).requestAfterPrimer(), outcome);
        expect(svc.requestCalls, 1);
      });
    }

    test('đã bị từ chối vĩnh viễn thì KHÔNG gọi hộp thoại hệ điều hành (sẽ không hiện), chỉ chỉ đường vào Cài đặt', () async {
      final svc = FakeReminderPermissionService(ReminderPermission.permanentlyDenied);
      expect(await ReminderPermissionGate(svc).requestAfterPrimer(), GateOutcome.openSettings);
      expect(svc.requestCalls, 0);
    });

    test('đã cấp rồi thì không hỏi lại', () async {
      final svc = FakeReminderPermissionService(ReminderPermission.granted);
      expect(await ReminderPermissionGate(svc).requestAfterPrimer(), GateOutcome.granted);
      expect(svc.requestCalls, 0);
    });

    test('plugin lỗi khi hỏi: coi như bị từ chối, không sập', () async {
      final svc = FakeReminderPermissionService(ReminderPermission.notDetermined, requestThrows: true);
      expect(await ReminderPermissionGate(svc).requestAfterPrimer(), GateOutcome.declined);
    });
  });

  group('openSettingsAndRecheck: người dùng quay lại từ Cài đặt', () {
    test('mở Cài đặt rồi kiểm tra lại: đã bật thì granted, chưa bật thì vẫn openSettings', () async {
      final svc = FakeReminderPermissionService(ReminderPermission.permanentlyDenied, afterSettings: ReminderPermission.granted);
      final gate = ReminderPermissionGate(svc);
      expect(await gate.openSettingsAndRecheck(), GateOutcome.granted);
      expect(svc.openSettingsCalls, 1);
      final still = FakeReminderPermissionService(ReminderPermission.permanentlyDenied);
      expect(await ReminderPermissionGate(still).openSettingsAndRecheck(), GateOutcome.openSettings);
    });
  });

  test('plugin lỗi khi đọc trạng thái: coi như chưa hỏi (cho người dùng thử), không sập', () async {
    final svc = FakeReminderPermissionService(ReminderPermission.granted, statusThrows: true);
    expect(await ReminderPermissionGate(svc).check(), GateOutcome.showPrimer);
  });
}

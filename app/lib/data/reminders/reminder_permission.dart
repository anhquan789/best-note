enum ReminderPermission { notDetermined, granted, denied, permanentlyDenied }

abstract class ReminderPermissionService {
  Future<ReminderPermission> status();
  Future<ReminderPermission> request();
  Future<void> openSettings();
}

enum GateOutcome { granted, showPrimer, openSettings, declined }

class ReminderPermissionGate {
  ReminderPermissionGate(this.service);
  final ReminderPermissionService service;
  Future<GateOutcome> check() => throw UnimplementedError();
  Future<GateOutcome> requestAfterPrimer() => throw UnimplementedError();
  Future<GateOutcome> openSettingsAndRecheck() => throw UnimplementedError();
}

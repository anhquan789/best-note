import 'remote_flags.dart';

class ConsentEvent {
  const ConsentEvent({required this.at, required this.shareUsage, required this.crashReports, required this.version});
  final DateTime at;
  final bool shareUsage, crashReports;
  final int version;
}

class PrivacyState {
  const PrivacyState({this.version, this.shareUsage = false, this.crashReports = false, this.history = const []});
  static const initial = PrivacyState();
  final int? version;
  final bool shareUsage, crashReports;
  final List<ConsentEvent> history;
  factory PrivacyState.fromJson(Map<String, Object?> m) => throw UnimplementedError();
  factory PrivacyState.tryParse(String? s) => throw UnimplementedError();
  Map<String, Object?> toJson() => throw UnimplementedError();
}

PrivacyState choose(PrivacyState s, {required bool shareUsage, required bool crashReports, required int version, required DateTime now}) => throw UnimplementedError();
bool needsChoice(PrivacyState s, {required int currentVersion}) => throw UnimplementedError();
bool canSendAnalytics(PrivacyState s, {required int currentVersion, required RemoteFlags flags, bool osTrackingRestricted = false}) => throw UnimplementedError();
bool canSendCrashReports(PrivacyState s, {required int currentVersion, required RemoteFlags flags, bool osTrackingRestricted = false}) => throw UnimplementedError();

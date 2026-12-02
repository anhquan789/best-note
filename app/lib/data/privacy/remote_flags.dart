class RemoteFlags {
  const RemoteFlags({this.analyticsKilled = false, this.crashReportsKilled = false, this.disabledFeatures = const {}});
  static const none = RemoteFlags();
  final bool analyticsKilled, crashReportsKilled;
  final Set<String> disabledFeatures;
  factory RemoteFlags.fromMap(Map<String, Object?> m) => throw UnimplementedError();
  factory RemoteFlags.tryParse(String? s) => throw UnimplementedError();
  Map<String, Object?> toJson() => throw UnimplementedError();
  bool featureAvailable(String f) => throw UnimplementedError();
}

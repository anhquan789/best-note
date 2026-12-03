import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../sync/sync_policy.dart';

class SyncSettingsNotifier extends Notifier<SyncSettings> {
  @override
  SyncSettings build() => throw UnimplementedError();

  void setWifiOnly(bool v) => throw UnimplementedError();
  void setLowData(bool v) => throw UnimplementedError();
  void pauseForOneHour() => throw UnimplementedError();
  void resume() => throw UnimplementedError();
}

final syncSettingsProvider = NotifierProvider<SyncSettingsNotifier, SyncSettings>(SyncSettingsNotifier.new);

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../settings/layout_class.dart';
import '../settings/offline_prefs.dart';
import '../settings/setting_scopes.dart';

/// Cài đặt theo phạm vi (máy / tài khoản / không gian), lưu cục bộ. Ngoại tuyến vẫn đổi được.
class ScopedSettingsNotifier extends Notifier<ScopedValues> {
  @override
  ScopedValues build() => throw UnimplementedError();

  void set(SettingDef d, Object value, {String? workspaceId}) => throw UnimplementedError();
  void reset(SettingDef d, {String? workspaceId}) => throw UnimplementedError();
  void resetScope(SettingScope s, {String? workspaceId}) => throw UnimplementedError();
  void resetAll() => throw UnimplementedError();

  /// Bật/tắt giữ sẵn một không gian cho ngoại tuyến ([known] = các mã không gian hiện có).
  void toggleOfflineWorkspace(String id, {required Set<String> known}) => throw UnimplementedError();
  void setOfflineMonths(int months) => throw UnimplementedError();
  void setNavItems(int count) => throw UnimplementedError();
}

final scopedSettingsProvider = NotifierProvider<ScopedSettingsNotifier, ScopedValues>(ScopedSettingsNotifier.new);

final offlinePrefsProvider = Provider<OfflinePrefs>((ref) => throw UnimplementedError());

/// Số mục thanh điều hướng (3 hoặc 4).
final navItemCountProvider = Provider<int>((ref) => throw UnimplementedError());

/// Lớp bố cục suy ra từ bề rộng cửa sổ.
LayoutClass layoutClassOf(double widthDp) => layoutClassFor(widthDp);

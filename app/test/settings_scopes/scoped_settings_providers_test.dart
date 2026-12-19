import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/providers/scoped_settings_providers.dart';
import 'package:best_note/data/settings/setting_scopes.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<(ProviderContainer, SharedPreferences)> boot([Map<String, Object> saved = const {}]) async {
  SharedPreferences.setMockInitialValues(saved);
  final prefs = await SharedPreferences.getInstance();
  return (_make(prefs), prefs);
}

ProviderContainer _make(SharedPreferences prefs) {
  final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
  addTearDown(c.dispose);
  c.listen(scopedSettingsProvider, (_, _) {});
  return c;
}

Future<void> flush() => Future<void>.delayed(Duration.zero);

/// Lưu cài đặt theo phạm vi (cục bộ).
void main() {
  test('chưa lưu gì: mọi thứ mặc định (3 mục, 3 tháng, chưa chọn không gian)', () async {
    final (c, _) = await boot();
    expect(c.read(navItemCountProvider), 3);
    final p = c.read(offlinePrefsProvider);
    expect(p.months, 3);
    expect(p.workspaceIds, isEmpty);
    expect(c.read(scopedSettingsProvider).changed(), isEmpty);
  });

  test('đổi cài đặt thì lưu bền: container mới đọc lại đúng', () async {
    final (c, prefs) = await boot();
    final n = c.read(scopedSettingsProvider.notifier);
    n.setNavItems(4);
    n.setOfflineMonths(6);
    n.toggleOfflineWorkspace('w1', known: {'w1', 'w2'});
    await flush();
    final c2 = _make(prefs);
    expect(c2.read(navItemCountProvider), 4);
    expect(c2.read(offlinePrefsProvider).months, 6);
    expect(c2.read(offlinePrefsProvider).workspaceIds, ['w1']);
  });

  test('số mục lạ và số tháng lạ được chuẩn hóa', () async {
    final (c, _) = await boot();
    final n = c.read(scopedSettingsProvider.notifier);
    n.setNavItems(7);
    expect(c.read(navItemCountProvider), 3);
    n.setOfflineMonths(5);
    expect(c.read(offlinePrefsProvider).months, 6);
  });

  test('cài đặt không gian không rò giữa các không gian, cả sau khi lưu và đọc lại', () async {
    final (c, prefs) = await boot();
    c.read(scopedSettingsProvider.notifier).set(defTrashDays, 7, workspaceId: 'w1');
    await flush();
    final c2 = _make(prefs);
    expect(c2.read(scopedSettingsProvider).valueOf(defTrashDays, workspaceId: 'w1'), 7);
    expect(c2.read(scopedSettingsProvider).valueOf(defTrashDays, workspaceId: 'w2'), 30);
  });

  test('dữ liệu lưu hỏng: về mặc định, không sập', () async {
    final (c, _) = await boot({'pref.scoped': '{hỏng'});
    expect(c.read(navItemCountProvider), 3);
    expect(c.read(scopedSettingsProvider).changed(), isEmpty);
  });

  test('đặt lại phạm vi Máy: nav và ngoại tuyến về mặc định, phạm vi khác giữ nguyên', () async {
    final (c, prefs) = await boot();
    final n = c.read(scopedSettingsProvider.notifier);
    n.setNavItems(4);
    n.set(defTrashDays, 7, workspaceId: 'w1');
    n.resetScope(SettingScope.device);
    await flush();
    expect(c.read(navItemCountProvider), 3);
    expect(c.read(scopedSettingsProvider).valueOf(defTrashDays, workspaceId: 'w1'), 7);
    expect(_make(prefs).read(navItemCountProvider), 3);
  });

  test('đặt lại tất cả', () async {
    final (c, _) = await boot();
    final n = c.read(scopedSettingsProvider.notifier);
    n.setNavItems(4);
    n.set(defTrashDays, 7, workspaceId: 'w1');
    n.resetAll();
    expect(c.read(scopedSettingsProvider).changed(workspaceId: 'w1'), isEmpty);
  });

  test('không có kho lưu (null): vẫn đổi được trong phiên, không sập', () async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    c.listen(scopedSettingsProvider, (_, _) {});
    c.read(scopedSettingsProvider.notifier).setNavItems(4);
    expect(c.read(navItemCountProvider), 4);
  });

  test('bỏ chọn không gian rồi chọn lại: giữ thứ tự thêm, không trùng', () async {
    final (c, _) = await boot();
    final n = c.read(scopedSettingsProvider.notifier);
    const known = {'w1', 'w2', 'w3'};
    n.toggleOfflineWorkspace('w3', known: known);
    n.toggleOfflineWorkspace('w1', known: known);
    n.toggleOfflineWorkspace('w3', known: known);
    n.toggleOfflineWorkspace('w3', known: known);
    expect(c.read(offlinePrefsProvider).workspaceIds, ['w1', 'w3']);
  });
}

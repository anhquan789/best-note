import 'package:best_note/data/settings/setting_scopes.dart';
import 'package:best_note/data/settings/setup_flow.dart';
import 'package:flutter_test/flutter_test.dart';

/// SCR-SET-SETUP: tùy chỉnh lần đầu — bỏ qua được và đặt lại được.
void main() {
  test('các bước theo thứ tự: ngôn ngữ, giao diện, cỡ chữ', () => expect(SetupStep.values, [SetupStep.language, SetupStep.theme, SetupStep.textSize]));

  test('tiến lùi trong khoảng hợp lệ; qua bước cuối thì sang tóm tắt', () {
    expect(nextStep(SetupStep.language), SetupStep.theme);
    expect(nextStep(SetupStep.theme), SetupStep.textSize);
    expect(nextStep(SetupStep.textSize), isNull, reason: 'hết bước → tóm tắt');
    expect(prevStep(SetupStep.theme), SetupStep.language);
    expect(prevStep(SetupStep.language), isNull);
  });

  test('chưa làm: chưa xong; hoàn tất hoặc bỏ qua tất cả đều đánh dấu xong', () {
    expect(setupDone(const ScopedValues()), isFalse);
    expect(setupDone(markSetupDone(const ScopedValues())), isTrue);
  });

  test('đặt lại tùy chỉnh lần đầu: lại chưa xong, không đụng cài đặt khác', () {
    final v = markSetupDone(const ScopedValues().set(defNavItems, 4));
    final r = resetSetup(v);
    expect(setupDone(r), isFalse);
    expect(r.valueOf(defNavItems), 4);
  });

  test('chỉ gợi ý màn này khi lần đầu và chưa xong', () {
    expect(shouldOfferSetup(const ScopedValues()), isTrue);
    expect(shouldOfferSetup(markSetupDone(const ScopedValues())), isFalse);
  });

  test('thuộc phạm vi máy này', () {
    expect(defSetupDone.scope, SettingScope.device);
    expect(settingDefs, contains(defSetupDone));
  });
}
